using OpenAI.Responses;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Text.Json;

namespace OpenAI.Telemetry;

internal partial class OpenTelemetryScope
{
    internal SseLifecycle<StreamingResponseUpdate> CreateStreamingLifecycle(Func<double> elapsedSeconds = null)
        => new ResponsesStreamingLifecycle(this, elapsedSeconds);

    private sealed class ResponsesStreamingLifecycle : SseLifecycle<StreamingResponseUpdate>
    {
        private readonly OpenTelemetryScope _scope;
        private readonly HashSet<int> _outputItems = [];
        private readonly Func<double> _elapsedSeconds;
        private bool _completed;
        private bool _expectsTerminalResponse;
        private double _eventTime;
        private double? _previousOutputTime;

        public ResponsesStreamingLifecycle(OpenTelemetryScope scope, Func<double> elapsedSeconds)
        {
            _scope = scope;
            _elapsedSeconds = elapsedSeconds;
        }

        public override IDisposable Enter() => new ActivityActivation(_completed ? null : _scope._activity);

        public override void OnTypedResponse()
        {
            if (!_completed)
            {
                _expectsTerminalResponse = true;
            }
        }

        public override void OnEvent()
        {
            if ((_completed) || (!_scope._useLatestSemanticConventions))
            {
                return;
            }

            _expectsTerminalResponse = true;
            _eventTime = _elapsedSeconds?.Invoke() ?? _scope._duration.Elapsed.TotalSeconds;
        }

        public override void OnUpdate(StreamingResponseUpdate update)
        {
            if (_completed)
            {
                return;
            }

            var response = update switch
            {
                StreamingResponseCreatedUpdate created => created.Response,
                StreamingResponseInProgressUpdate inProgress => inProgress.Response,
                StreamingResponseQueuedUpdate queued => queued.Response,
                StreamingResponseCompletedUpdate completed => completed.Response,
                StreamingResponseFailedUpdate failed => failed.Response,
                StreamingResponseIncompleteUpdate incomplete => incomplete.Response,
                _ => null,
            };

            if ((_scope._useLatestSemanticConventions) && (response is not null))
            {
                _scope.RecordResponseMetadata(response);
            }

            if ((response is not null) && (update is StreamingResponseCompletedUpdate or StreamingResponseFailedUpdate or StreamingResponseIncompleteUpdate))
            {
                _completed = true;
                _scope.RecordResponseResult(response);
                _scope.Dispose();
            }
            else if (update is StreamingResponseErrorUpdate)
            {
                Finish("stream_error");
            }
            else if ((_scope._useLatestSemanticConventions) && (IsOutputChunk(update)))
            {
                if (_previousOutputTime.HasValue)
                {
                    s_responsesOutputChunk.Record(_eventTime - _previousOutputTime.Value, GetTimingTags());
                }
                else
                {
                    RecordFirstChunk();
                }

                _previousOutputTime = _eventTime;
            }
        }

        private TagList GetTimingTags()
        {
            var tags = _scope._commonTags;

            if (_scope._responseMetadata.Model is not null)
            {
                tags.Add(OpenTelemetryConstants.GenAiResponseModelKey, _scope._responseMetadata.Model);
            }

            return tags;
        }

        private void RecordFirstChunk()
        {
            s_responsesFirstChunk.Record(_eventTime, GetTimingTags());

            if (_scope._activity?.IsAllDataRequested == true)
            {
                _scope._activity.SetTag(OpenTelemetryConstants.GenAiResponseTimeToFirstChunkKey, _eventTime);
            }
        }

        private bool IsOutputChunk(StreamingResponseUpdate update)
        {
            var outputIndex = update switch
            {
                StreamingResponseOutputTextDeltaUpdate { Delta.Length: > 0 } text => text.OutputIndex,
                StreamingResponseRefusalDeltaUpdate { Delta.Length: > 0 } refusal => refusal.OutputIndex,
                StreamingResponseReasoningTextDeltaUpdate { Delta.Length: > 0 } reasoning => reasoning.OutputIndex,
                StreamingResponseReasoningSummaryTextDeltaUpdate { Delta.Length: > 0 } summary => summary.OutputIndex,
                StreamingResponseFunctionCallArgumentsDeltaUpdate { Delta.Length: > 0 } function => function.OutputIndex,
                StreamingResponseCustomToolCallInputDeltaUpdate { InputDelta.Length: > 0 } custom => custom.OutputIndex,
                StreamingResponseMcpCallArgumentsDeltaUpdate { Delta.Length: > 0 } mcp => mcp.OutputIndex,
                StreamingResponseCodeInterpreterCallCodeDeltaUpdate { Delta.Length: > 0 } code => code.OutputIndex,
                StreamingResponseImageGenerationCallPartialImageUpdate { PartialImageBytes.Length: > 0 } image => image.OutputIndex,
                _ => (int?)null,
            };

            if (outputIndex.HasValue)
            {
                _outputItems.Add(outputIndex.Value);

                return true;
            }

            if (update is StreamingResponseOutputItemAddedUpdate added)
            {
                // The name of a tool arrives before its arguments.
                return (added.Item is FunctionCallResponseItem { FunctionName.Length: > 0 }
                    or CustomToolCallItem { ToolName.Length: > 0 }
                    or McpToolCallItem { ToolName.Length: > 0 }
                    or McpToolCallApprovalRequestItem { ToolName.Length: > 0 }) && (_outputItems.Add(added.OutputIndex));
            }

            if (update is StreamingResponseOutputItemDoneUpdate done)
            {
                // A cumulative item is not another chunk when its name or deltas were already observed.
                return (HasOutput(done.Item)) && (_outputItems.Add(done.OutputIndex));
            }
            // Audio update types are internal, including when these sources are linked into tests.
            // OpenAPI uses dots for transcript events; the generated contract still uses an underscore.
            return (update?.Kind == StreamingResponseUpdateKind.ResponseAudioDelta)
                || (update?.Kind == StreamingResponseUpdateKind.ResponseAudioTranscriptDelta)
                || (update?.Kind.ToString() == "response.audio.transcript.delta");
        }

        // Text, reasoning, and tool calls are output. Lists of available tools, tool results, and compacted context are not.
        private static bool HasOutput(ResponseItem item)
            => item switch
            {
                MessageResponseItem message => message.Content.Any(part => (part?.Text ?? part?.Refusal) != string.Empty),
                ReasoningResponseItem reasoning => (reasoning.EncryptedContent?.Length > 0)
                    || (reasoning.GetSummaryText().Length > 0)
                    || HasReasoningText(reasoning),
                McpToolCallApprovalRequestItem => true,
                // Some of these types are internal or not modeled yet. The kind of a tool call ends with "_call", and a program is code that calls tools.
                _ => item?.Kind.ToString() is string kind && ((kind == "program") || (kind.EndsWith("_call", StringComparison.Ordinal))),
            };

        private static bool HasReasoningText(ReasoningResponseItem reasoning)
        {
            // Reasoning content is not exposed as a typed property.
            if (!reasoning.Patch.TryGetJson("$.content"u8, out var content))
            {
                return false;
            }

            using var document = JsonDocument.Parse(content);
            return document.RootElement.ValueKind == JsonValueKind.Array
                && document.RootElement.EnumerateArray().Any(part => part.ValueKind == JsonValueKind.Object
                    && part.TryGetProperty("text"u8, out var text)
                    && text.ValueKind == JsonValueKind.String
                    && !text.ValueEquals(string.Empty));
        }

        public override void OnException(Exception exception)
        {
            if (!_completed)
            {
                _completed = true;
                using var activation = new ActivityActivation(_scope._activity);
                RecordInterruptedFinishReason();
                _scope.RecordException(exception);
                _scope.Dispose();
            }
        }

        public override void Complete(SseCompletionKind completionKind)
        {
            if (!_completed)
            {
                Finish(completionKind == SseCompletionKind.EndOfStream ? "incomplete_stream" : "cancelled");
            }
        }

        private void Finish(string errorType)
        {
            _completed = true;
            using var activation = new ActivityActivation(_scope._activity);
            _scope.RecordMetrics(
                _scope._useLatestSemanticConventions ? _scope._responseMetadata.Model : null,
                _scope._useLatestSemanticConventions ? _scope._responseMetadata.ServiceTier : null,
                errorType, null, null,
                responseSystemFingerprint: _scope._useLatestSemanticConventions ? _scope._responseMetadata.SystemFingerprint : null);

            if (_scope._activity?.IsAllDataRequested == true)
            {
                RecordInterruptedFinishReason();
                _scope.RecordError(errorType, null);
            }

            _scope.Dispose();
        }

        private void RecordInterruptedFinishReason()
        {
            if ((_scope._useLatestSemanticConventions) && (_expectsTerminalResponse) && (_scope._activity?.IsAllDataRequested == true))
            {
                _scope._activity.SetTag(OpenTelemetryConstants.GenAiResponseFinishReasonKey, new[] { "error" });
            }
        }
    }

    private sealed class ActivityActivation : IDisposable
    {
        private readonly Activity _previous = Activity.Current;

        public ActivityActivation(Activity activity)
        {
            if (activity is not null)
            {
                Activity.Current = activity;
            }
        }

        public void Dispose()
        {
            Activity.Current = _previous;
        }
    }
}
