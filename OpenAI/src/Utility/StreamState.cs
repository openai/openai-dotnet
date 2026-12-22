using System.ClientModel.Primitives;
using System.Threading.Tasks;

namespace OpenAI;

// System.ClientModel snapshots message properties before running any policies.
// Initial redirects share the in-flight call. Reconnects start after handoff,
// independently of whether the caller supplied a Last-Event-ID header.
internal sealed partial class StreamState
{
    private bool _handedOff;

    internal static void Send(ClientPipeline pipeline, PipelineMessage message)
    {
        StreamState state = Track(message);
        try
        {
            pipeline.Send(message);
            if (state is not null) state._handedOff = true;
        }
        finally
        {
            state?.FinishRedirect(message);
        }
    }

    internal static async ValueTask SendAsync(ClientPipeline pipeline, PipelineMessage message)
    {
        StreamState state = Track(message);
        try
        {
            await pipeline.SendAsync(message).ConfigureAwait(false);
            if (state is not null) state._handedOff = true;
        }
        finally
        {
            state?.FinishRedirect(message);
        }
    }

    partial void FinishRedirect(PipelineMessage message);

    private static StreamState Track(PipelineMessage message)
    {
        if (message.BufferResponse)
        {
            return null;
        }
        var state = new StreamState();
        message.SetProperty(typeof(StreamState), state);
        return state;
    }

    internal static StreamState Get(PipelineMessage message)
        => message.TryGetProperty(typeof(StreamState), out object value) ? value as StreamState : null;

    internal static bool IsReconnect(PipelineMessage message) => Get(message)?._handedOff == true;
}
