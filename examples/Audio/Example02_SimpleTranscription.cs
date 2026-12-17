using NUnit.Framework;
using OpenAI.Audio;
using System;
using System.IO;

namespace OpenAI.Examples;

public partial class AudioExamples
{
    [Test]
    public void Example02_SimpleTranscription()
    {
        AudioClient client = new("gpt-transcribe", Environment.GetEnvironmentVariable("OPENAI_API_KEY"));

        string audioFilePath = Path.Combine("Assets", "audio_houseplant_care.mp3");

        AudioTranscription transcription = client.TranscribeAudio(audioFilePath);

        Console.WriteLine($"{transcription.Text}");
    }
}
