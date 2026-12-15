using NUnit.Framework;
using System;
using System.Buffers.Binary;
using System.IO;
using System.Net.WebSockets;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;

namespace OpenAI.Examples;

public partial class AudioExamples
{
    [Test]
    public async Task Example04_SimpleTranslationAsync()
    {
        // Translation uses its own WebSocket endpoint. Translate a French clip to English.
        using CancellationTokenSource timeout = new(TimeSpan.FromMinutes(1));
        CancellationToken token = timeout.Token;
        using ClientWebSocket socket = new();
        socket.Options.SetRequestHeader("Authorization", $"Bearer {Environment.GetEnvironmentVariable("OPENAI_API_KEY")}");
        await socket.ConnectAsync(new Uri("wss://api.openai.com/v1/realtime/translations?model=gpt-realtime-translate"), token);

        async Task SendAsync(object message)
        {
            byte[] bytes = JsonSerializer.SerializeToUtf8Bytes(message);
            await socket.SendAsync(bytes.AsMemory(), WebSocketMessageType.Text, true, token);
        }

        await SendAsync(new
        {
            type = "session.update",
            session = new { audio = new { output = new { language = "en" } } }
        });

        // This fixture has a 78-byte WAV header followed by mono 48 kHz PCM16.
        // Average pairs of samples to send mono 24 kHz PCM16. Use a resampler for other files.
        using FileStream input = File.OpenRead(Path.Combine("Assets", "audio_french.wav"));
        input.Position = 78;
        byte[] buffer = new byte[32 * 1024];
        while (input.Position < input.Length)
        {
            int count = (int)Math.Min(buffer.Length, input.Length - input.Position);
            await input.ReadExactlyAsync(buffer.AsMemory(0, count), token);
            for (int i = 0; i < count; i += 4)
            {
                int first = BinaryPrimitives.ReadInt16LittleEndian(buffer.AsSpan(i));
                int second = BinaryPrimitives.ReadInt16LittleEndian(buffer.AsSpan(i + 2));
                BinaryPrimitives.WriteInt16LittleEndian(buffer.AsSpan(i / 2), (short)((first + second) / 2));
            }
            await SendAsync(new
            {
                type = "session.input_audio_buffer.append",
                audio = Convert.ToBase64String(buffer, 0, count / 2)
            });
        }

        // Finish input, then keep reading until the server has sent the entire translation.
        await SendAsync(new { type = "session.close" });
        bool translated = false;
        while (true)
        {
            using MemoryStream message = new();
            ValueWebSocketReceiveResult frame;
            do
            {
                frame = await socket.ReceiveAsync(buffer.AsMemory(), token);
                if (frame.MessageType == WebSocketMessageType.Close)
                {
                    throw new EndOfStreamException("Translation disconnected before session.closed.");
                }
                message.Write(buffer, 0, frame.Count);
            } while (!frame.EndOfMessage);

            using JsonDocument update = JsonDocument.Parse(message.ToArray());
            JsonElement data = update.RootElement;
            switch (data.GetProperty("type").GetString())
            {
                case "session.output_transcript.delta":
                    string delta = data.GetProperty("delta").GetString();
                    translated |= !string.IsNullOrWhiteSpace(delta);
                    Console.Write(delta);
                    break;
                case "error":
                    throw new InvalidOperationException(data.GetProperty("error").GetProperty("message").GetString());
                case "session.closed":
                    if (!translated)
                    {
                        throw new InvalidOperationException("No translation was returned.");
                    }
                    Console.WriteLine();
                    return;
            }
        }
    }
}
