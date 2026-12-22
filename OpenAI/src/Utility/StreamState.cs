using System.ClientModel.Primitives;
using System.Threading.Tasks;

namespace OpenAI;

// System.ClientModel snapshots message properties before running any policies.
// Keep a shared marker so a reconnect is distinguishable from an independent
// request, even if the caller supplied a Last-Event-ID header.
internal sealed class StreamState
{
    private bool _handedOff;

    internal static void Send(ClientPipeline pipeline, PipelineMessage message)
    {
        StreamState state = Track(message);
        pipeline.Send(message);
        if (state is not null)
        {
            state._handedOff = true;
        }
    }

    internal static async ValueTask SendAsync(ClientPipeline pipeline, PipelineMessage message)
    {
        StreamState state = Track(message);
        await pipeline.SendAsync(message).ConfigureAwait(false);
        if (state is not null)
        {
            state._handedOff = true;
        }
    }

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

    internal static bool IsReconnect(PipelineMessage message)
        => message.TryGetProperty(typeof(StreamState), out object value) && value is StreamState { _handedOff: true };
}
