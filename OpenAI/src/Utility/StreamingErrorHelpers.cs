using System.ClientModel;
using System.Text;
using System.Text.Json;

namespace OpenAI;

internal static class StreamingErrorHelpers
{
    // The service can report a failure mid-stream, after the response has started with a successful status. Surface it
    // through the SDK's standard error exception so that a streaming failure is reported the same way as a
    // non-streaming one rather than looking like a clean, truncated stream.
    internal static ClientResultException CreateException(JsonElement data)
    {
        if (data.TryGetProperty("error", out JsonElement errorElement) && errorElement.ValueKind == JsonValueKind.Object)
        {
            string code = errorElement.TryGetProperty("code", out JsonElement c) && c.ValueKind == JsonValueKind.String ? c.GetString() : null;
            string message = errorElement.TryGetProperty("message", out JsonElement m) && m.ValueKind == JsonValueKind.String ? m.GetString() : null;
            string param = errorElement.TryGetProperty("param", out JsonElement p) && p.ValueKind == JsonValueKind.String ? p.GetString() : null;
            string kind = errorElement.TryGetProperty("type", out JsonElement t) && t.ValueKind == JsonValueKind.String ? t.GetString() : null;

            return new ClientResultException(FormatErrorMessage(code, message, param, kind));
        }

        return new ClientResultException(data.GetRawText());
    }

    private static string FormatErrorMessage(string code, string message, string param, string kind)
    {
        StringBuilder messageBuilder = new();
        messageBuilder.Append("Streaming error (").Append(kind).Append(": ").Append(code).AppendLine(")");

        if (!string.IsNullOrEmpty(param))
        {
            messageBuilder.Append("Parameter: ").AppendLine(param);
        }

        messageBuilder.AppendLine();
        messageBuilder.Append(message);
        return messageBuilder.ToString();
    }
}
