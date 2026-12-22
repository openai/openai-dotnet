using System;
using System.ClientModel;
using System.ClientModel.Primitives;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using OpenAI.Chat;

namespace OpenAI.Tests.Utility;

internal sealed class RetryTestHandler(Func<int, HttpResponseMessage> respond) : HttpMessageHandler
{
    internal const string ErrorBody = """{"error":{"type":"rate_limit_error","code":"insufficient_quota","message":"Limit reached"}}""";

    internal List<byte[]> Requests { get; } = [];

    internal static HttpResponseMessage Response(int attempt, int status = 429, string directive = null,
        string milliseconds = null, string seconds = null, string body = null)
    {
        var response = new HttpResponseMessage((HttpStatusCode)status)
        {
            Content = new StringContent(body ?? (status == 200 ? "{}" : ErrorBody)),
        };
        response.Headers.Add("x-request-id", $"req_{attempt}");
        if (directive is not null)
            response.Headers.Add("x-should-retry", directive);
        if (milliseconds is not null)
            response.Headers.TryAddWithoutValidation("retry-after-ms", milliseconds);
        if (seconds is not null)
            response.Headers.TryAddWithoutValidation("retry-after", seconds);
        return response;
    }

    internal static OpenAIClientOptions Options(HttpClient http, PipelinePolicy policy = null) => new()
    {
        Transport = new HttpClientPipelineTransport(http),
        RetryPolicy = policy,
    };

    internal static async Task<ClientResult> Send(bool async, OpenAIClientOptions options, RequestOptions request = null)
    {
        var client = new ChatClient("test-model", new ApiKeyCredential("test"), options);
        using BinaryContent body = BinaryContent.Create(BinaryData.FromString("""{"model":"test-model","messages":[]}"""));
        return async ? await client.CompleteChatAsync(body, request) : client.CompleteChat(body, request);
    }

    protected override HttpResponseMessage Send(HttpRequestMessage request, CancellationToken cancellationToken)
    {
        Requests.Add(request.Content?.ReadAsByteArrayAsync(cancellationToken).GetAwaiter().GetResult());
        return respond(Requests.Count);
    }

    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        => Task.FromResult(Send(request, cancellationToken));
}
