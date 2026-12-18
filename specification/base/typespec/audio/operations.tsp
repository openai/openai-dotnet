import "@typespec/http";
import "@typespec/openapi";
import "./models.tsp";
import "@typespec/sse";
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.SSE;
namespace OpenAI;
/** Generates audio from the input text. */
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Create speech")
@post
@route("/audio/speech")
@extension(
  "x-oaiMeta",
  #{
    name: "Create speech",
    group: "audio",
    legacy: true,
    returns: "The audio file content or a [stream of audio events](https://platform.openai.com/docs/api-reference/audio/speech-audio-delta-event). Speech models shut down on January 6, 2027. For new integrations, use `gpt-realtime-2.1-mini` through the [Realtime API](https://developers.openai.com/api/docs/guides/realtime).",
    examples: #[
      #{
        title: "Legacy (until January 6, 2027) — Default",
        request: #{
          curl: """
            curl https://api.openai.com/v1/audio/speech \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: application/json" \\
              -d '{
                "model": "gpt-4o-mini-tts",
                "input": "The quick brown fox jumped over the lazy dog.",
                "voice": "alloy"
              }' \\
              --output speech.mp3

            """,
          python: """
            from pathlib import Path
            import openai

            speech_file_path = Path(__file__).parent / "speech.mp3"
            with openai.audio.speech.with_streaming_response.create(
              model="gpt-4o-mini-tts",
              voice="alloy",
              input="The quick brown fox jumped over the lazy dog."
            ) as response:
              response.stream_to_file(speech_file_path)

            """,
          javascript: """
            import fs from "fs";
            import path from "path";
            import OpenAI from "openai";

            const openai = new OpenAI();

            const speechFile = path.resolve("./speech.mp3");

            async function main() {
              const mp3 = await openai.audio.speech.create({
                model: "gpt-4o-mini-tts",
                voice: "alloy",
                input: "Today is a wonderful day to build something people love!",
              });
              console.log(speechFile);
              const buffer = Buffer.from(await mp3.arrayBuffer());
              await fs.promises.writeFile(speechFile, buffer);
            }
            main();

            """,
          csharp: """
            using System;
            using System.IO;

            using OpenAI.Audio;

            AudioClient client = new(
                model: "gpt-4o-mini-tts",
                apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY")
            );

            BinaryData speech = client.GenerateSpeech(
                text: "The quick brown fox jumped over the lazy dog.",
                voice: GeneratedSpeechVoice.Alloy
            );

            using FileStream stream = File.Create("speech.mp3");
            speech.ToStream().CopyTo(stream);

            """,
        },
      },
      #{
        title: "Legacy (until January 6, 2027) — SSE Stream Format",
        request: #{
          curl: """
            curl https://api.openai.com/v1/audio/speech \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: application/json" \\
              -d '{
                "model": "gpt-4o-mini-tts",
                "input": "The quick brown fox jumped over the lazy dog.",
                "voice": "alloy",
                "stream_format": "sse"
              }'

            """,
        },
      }
    ],
  }
)
@tag("Audio")
@sharedRoute
op createSpeech(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: CreateSpeechRequest,
): {
  /** chunked */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @header("Transfer-Encoding")
  TransferEncoding?: string;

  @header
  contentType: "application/octet-stream";

  @body
  body: bytes;
};

/** Generates audio from the input text as a stream of server-sent events. */
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
@post
@sharedRoute
@route("/audio/speech")
@tag("Audio")
op createSpeechStreaming(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: CreateSpeechRequest,
): SSEStream<CreateSpeechStreamingResponse>;

/** Transcribes audio into the input language. */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-unnamed-union" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Create transcription")
@post
@route("/audio/transcriptions")
@extension(
  "x-oaiMeta",
  #{
    name: "Create transcription",
    group: "audio",
    returns: "The [transcription object](https://platform.openai.com/docs/api-reference/audio/json-object), a [diarized transcription object](https://platform.openai.com/docs/api-reference/audio/diarized-json-object), a [verbose transcription object](https://platform.openai.com/docs/api-reference/audio/verbose-json-object), or a [stream of transcript events](https://platform.openai.com/docs/api-reference/audio/transcript-text-delta-event).",
    examples: #[
      #{
        title: "Default",
        request: #{
          curl: """
            curl -fsS https://api.openai.com/v1/audio/transcriptions \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: multipart/form-data" \\
              -F file="@audio.mp3" \\
              -F model="gpt-transcribe"

            """,
          python: """
            from openai import OpenAI
            client = OpenAI()

            audio_file = open("speech.mp3", "rb")
            transcript = client.audio.transcriptions.create(
              model="gpt-transcribe",
              file=audio_file
            )

            """,
          javascript: """
            import fs from "fs";
            import OpenAI from "openai";

            const openai = new OpenAI();

            async function main() {
              const transcription = await openai.audio.transcriptions.create({
                file: fs.createReadStream("audio.mp3"),
                model: "gpt-transcribe",
              });

              console.log(transcription.text);
            }
            main();

            """,
          csharp: """
            using System;

            using OpenAI.Audio;
            string audioFilePath = "audio.mp3";

            AudioClient client = new(
                model: "gpt-transcribe",
                apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY")
            );

            AudioTranscription transcription = client.TranscribeAudio(audioFilePath);

            Console.WriteLine($"{transcription.Text}");

            """,
        },
        response: """
          {
            "text": "Imagine the wildest idea that you've ever had, and you're curious about how it might scale to something that's a 100, a 1,000 times bigger. This is a place where you can get to do that.",
            "usage": {
              "type": "tokens",
              "input_tokens": 14,
              "input_token_details": {
                "text_tokens": 0,
                "audio_tokens": 14
              },
              "output_tokens": 45,
              "total_tokens": 59
            }
          }

          """,
      },
      #{
        title: "Legacy — Diarization (until February 26, 2027)",
        request: #{
          curl: """
            { printf 'data:audio/wav;base64,'; base64 < agent.wav | tr -d '\\n'; } |
            curl -fsS https://api.openai.com/v1/audio/transcriptions \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: multipart/form-data" \\
              -F file="@meeting.wav" \\
              -F model="gpt-4o-transcribe-diarize" \\
              -F response_format="diarized_json" \\
              -F chunking_strategy=auto \\
              -F 'known_speaker_names[]=agent' \\
              -F 'known_speaker_references[]=<-'

            """,
          python: """
            import base64
            from openai import OpenAI

            client = OpenAI()

            def to_data_url(path: str) -> str:
              with open(path, "rb") as fh:
                return "data:audio/wav;base64," + base64.b64encode(fh.read()).decode("utf-8")

            with open("meeting.wav", "rb") as audio_file:
              transcript = client.audio.transcriptions.create(
                model="gpt-4o-transcribe-diarize",
                file=audio_file,
                response_format="diarized_json",
                chunking_strategy="auto",
                extra_body={
                  "known_speaker_names": ["agent"],
                  "known_speaker_references": [to_data_url("agent.wav")],
                },
              )

            print(transcript.segments)

            """,
          javascript: """
            import fs from "fs";
            import OpenAI from "openai";

            const openai = new OpenAI();

            const speakerRef = fs.readFileSync("agent.wav").toString("base64");

            const transcript = await openai.audio.transcriptions.create({
              file: fs.createReadStream("meeting.wav"),
              model: "gpt-4o-transcribe-diarize",
              response_format: "diarized_json",
              chunking_strategy: "auto",
              known_speaker_names: ["agent"],
              known_speaker_references: [`data:audio/wav;base64,\${speakerRef}`],
            });

            if (!("segments" in transcript) || !Array.isArray(transcript.segments)) {
              throw new Error("Expected a diarized transcript with speaker segments.");
            }
            console.log(transcript.segments);

            """,
        },
        response: """
          {
            "task": "transcribe",
            "duration": 27.4,
            "text": "Agent: Thanks for calling OpenAI support.\\nA: Hi, I'm trying to enable diarization.\\nAgent: Happy to walk you through the steps.",
            "segments": [
              {
                "type": "transcript.text.segment",
                "id": "seg_001",
                "start": 0.0,
                "end": 4.7,
                "text": "Thanks for calling OpenAI support.",
                "speaker": "agent"
              },
              {
                "type": "transcript.text.segment",
                "id": "seg_002",
                "start": 4.7,
                "end": 11.8,
                "text": "Hi, I'm trying to enable diarization.",
                "speaker": "A"
              },
              {
                "type": "transcript.text.segment",
                "id": "seg_003",
                "start": 12.1,
                "end": 18.5,
                "text": "Happy to walk you through the steps.",
                "speaker": "agent"
              }
            ],
            "usage": {
              "type": "duration",
              "seconds": 27
            }
          }

          """,
      },
      #{
        title: "Streaming",
        request: #{
          curl: """
            curl -fsS https://api.openai.com/v1/audio/transcriptions \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: multipart/form-data" \\
              -F file="@audio.mp3" \\
              -F model="gpt-transcribe" \\
              -F stream=true

            """,
          python: """
            from openai import OpenAI
            client = OpenAI()

            audio_file = open("speech.mp3", "rb")
            stream = client.audio.transcriptions.create(
              file=audio_file,
              model="gpt-transcribe",
              stream=True
            )

            for event in stream:
              if event.type == "transcript.text.done":
                print(event.text)

            """,
          javascript: """
            import fs from "fs";
            import OpenAI from "openai";

            const openai = new OpenAI();

            const stream = await openai.audio.transcriptions.create({
              file: fs.createReadStream("audio.mp3"),
              model: "gpt-transcribe",
              stream: true,
            });

            for await (const event of stream) {
              if (event.type === "transcript.text.done") {
                console.log(event.text);
              }
            }

            """,
        },
        response: """
          data: {"type":"transcript.text.delta","delta":"I"}

          data: {"type":"transcript.text.delta","delta":" see"}

          data: {"type":"transcript.text.delta","delta":" skies"}

          data: {"type":"transcript.text.delta","delta":" of"}

          data: {"type":"transcript.text.delta","delta":" blue"}

          data: {"type":"transcript.text.delta","delta":" and"}

          data: {"type":"transcript.text.delta","delta":" clouds"}

          data: {"type":"transcript.text.delta","delta":" of"}

          data: {"type":"transcript.text.delta","delta":" white"}

          data: {"type":"transcript.text.delta","delta":","}

          data: {"type":"transcript.text.delta","delta":" the"}

          data: {"type":"transcript.text.delta","delta":" bright"}

          data: {"type":"transcript.text.delta","delta":" blessed"}

          data: {"type":"transcript.text.delta","delta":" days"}

          data: {"type":"transcript.text.delta","delta":","}

          data: {"type":"transcript.text.delta","delta":" the"}

          data: {"type":"transcript.text.delta","delta":" dark"}

          data: {"type":"transcript.text.delta","delta":" sacred"}

          data: {"type":"transcript.text.delta","delta":" nights"}

          data: {"type":"transcript.text.delta","delta":","}

          data: {"type":"transcript.text.delta","delta":" and"}

          data: {"type":"transcript.text.delta","delta":" I"}

          data: {"type":"transcript.text.delta","delta":" think"}

          data: {"type":"transcript.text.delta","delta":" to"}

          data: {"type":"transcript.text.delta","delta":" myself"}

          data: {"type":"transcript.text.delta","delta":","}

          data: {"type":"transcript.text.delta","delta":" what"}

          data: {"type":"transcript.text.delta","delta":" a"}

          data: {"type":"transcript.text.delta","delta":" wonderful"}

          data: {"type":"transcript.text.delta","delta":" world"}

          data: {"type":"transcript.text.delta","delta":"."}

          data: {"type":"transcript.text.done","text":"I see skies of blue and clouds of white, the bright blessed days, the dark sacred nights, and I think to myself, what a wonderful world.","languages":[{"code":"en"}],"usage":{"type":"tokens","input_tokens":14,"input_token_details":{"text_tokens":0,"audio_tokens":14},"output_tokens":45,"total_tokens":59}}

          """,
      },
      #{
        title: "Logprobs",
        request: #{
          curl: """
            curl -fsS https://api.openai.com/v1/audio/transcriptions \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: multipart/form-data" \\
              -F file="@audio.mp3" \\
              -F "include[]=logprobs" \\
              -F model="gpt-transcribe" \\
              -F response_format="json"

            """,
          python: """
            from openai import OpenAI
            client = OpenAI()

            audio_file = open("speech.mp3", "rb")
            transcript = client.audio.transcriptions.create(
              file=audio_file,
              model="gpt-transcribe",
              response_format="json",
              include=["logprobs"]
            )

            for token in transcript.logprobs or []:
              print(token.token, token.logprob)

            """,
          javascript: """
            import fs from "fs";
            import OpenAI from "openai";

            const openai = new OpenAI();

            async function main() {
              const transcription = await openai.audio.transcriptions.create({
                file: fs.createReadStream("audio.mp3"),
                model: "gpt-transcribe",
                response_format: "json",
                include: ["logprobs"]
              });

              for (const token of transcription.logprobs ?? []) {
                console.log(token.token, token.logprob);
              }
            }
            main();

            """,
        },
        response: """
          {
            "text": "Hey, my knee is hurting and I want to see the doctor tomorrow ideally.",
            "logprobs": [
              { "token": "Hey", "logprob": -1.0415299, "bytes": [72, 101, 121] },
              { "token": ",", "logprob": -9.805982e-5, "bytes": [44] },
              { "token": " my", "logprob": -0.00229799, "bytes": [32, 109, 121] },
              {
                "token": " knee",
                "logprob": -4.7159858e-5,
                "bytes": [32, 107, 110, 101, 101]
              },
              { "token": " is", "logprob": -0.043909557, "bytes": [32, 105, 115] },
              {
                "token": " hurting",
                "logprob": -1.1041146e-5,
                "bytes": [32, 104, 117, 114, 116, 105, 110, 103]
              },
              { "token": " and", "logprob": -0.011076359, "bytes": [32, 97, 110, 100] },
              { "token": " I", "logprob": -5.3193703e-6, "bytes": [32, 73] },
              {
                "token": " want",
                "logprob": -0.0017156356,
                "bytes": [32, 119, 97, 110, 116]
              },
              { "token": " to", "logprob": -7.89631e-7, "bytes": [32, 116, 111] },
              { "token": " see", "logprob": -5.5122365e-7, "bytes": [32, 115, 101, 101] },
              { "token": " the", "logprob": -0.0040786397, "bytes": [32, 116, 104, 101] },
              {
                "token": " doctor",
                "logprob": -2.3392786e-6,
                "bytes": [32, 100, 111, 99, 116, 111, 114]
              },
              {
                "token": " tomorrow",
                "logprob": -7.89631e-7,
                "bytes": [32, 116, 111, 109, 111, 114, 114, 111, 119]
              },
              {
                "token": " ideally",
                "logprob": -0.5800861,
                "bytes": [32, 105, 100, 101, 97, 108, 108, 121]
              },
              { "token": ".", "logprob": -0.00011093382, "bytes": [46] }
            ],
            "usage": {
              "type": "tokens",
              "input_tokens": 14,
              "input_token_details": {
                "text_tokens": 0,
                "audio_tokens": 14
              },
              "output_tokens": 45,
              "total_tokens": 59
            }
          }

          """,
      },
      #{
        title: "Legacy — Word timestamps (until February 26, 2027)",
        request: #{
          curl: """
            curl -fsS https://api.openai.com/v1/audio/transcriptions \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: multipart/form-data" \\
              -F file="@audio.mp3" \\
              -F "timestamp_granularities[]=word" \\
              -F model="whisper-1" \\
              -F response_format="verbose_json"

            """,
          python: """
            from openai import OpenAI
            client = OpenAI()

            audio_file = open("speech.mp3", "rb")
            transcript = client.audio.transcriptions.create(
              file=audio_file,
              model="whisper-1",
              response_format="verbose_json",
              timestamp_granularities=["word"]
            )

            print(transcript.words)

            """,
          javascript: """
            import fs from "fs";
            import OpenAI from "openai";

            const openai = new OpenAI();

            async function main() {
              const transcription = await openai.audio.transcriptions.create({
                file: fs.createReadStream("audio.mp3"),
                model: "whisper-1",
                response_format: "verbose_json",
                timestamp_granularities: ["word"]
              });

              console.log(transcription.words);
            }
            main();

            """,
          csharp: """
            using System;

            using OpenAI.Audio;

            string audioFilePath = "audio.mp3";

            AudioClient client = new(
                model: "whisper-1",
                apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY")
            );

            AudioTranscriptionOptions options = new()
            {
                ResponseFormat = AudioTranscriptionFormat.Verbose,
                TimestampGranularities = AudioTimestampGranularities.Word,
            };

            AudioTranscription transcription = client.TranscribeAudio(audioFilePath, options);

            foreach (TranscribedWord word in transcription.Words)
            {
                Console.WriteLine($"{word.StartTime} - {word.EndTime}: {word.Word}");
            }

            """,
        },
        response: """
          {
            "task": "transcribe",
            "language": "english",
            "duration": 0.5,
            "text": "Hello.",
            "words": [
              {
                "word": "Hello",
                "start": 0.0,
                "end": 0.5
              }
            ],
            "usage": {
              "type": "duration",
              "seconds": 1
            }
          }

          """,
      },
      #{
        title: "Legacy — Segment timestamps (until February 26, 2027)",
        request: #{
          curl: """
            curl -fsS https://api.openai.com/v1/audio/transcriptions \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -H "Content-Type: multipart/form-data" \\
              -F file="@audio.mp3" \\
              -F "timestamp_granularities[]=segment" \\
              -F model="whisper-1" \\
              -F response_format="verbose_json"

            """,
          python: """
            from openai import OpenAI
            client = OpenAI()

            audio_file = open("speech.mp3", "rb")
            transcript = client.audio.transcriptions.create(
              file=audio_file,
              model="whisper-1",
              response_format="verbose_json",
              timestamp_granularities=["segment"]
            )

            print(transcript.segments)

            """,
          javascript: """
            import fs from "fs";
            import OpenAI from "openai";

            const openai = new OpenAI();

            async function main() {
              const transcription = await openai.audio.transcriptions.create({
                file: fs.createReadStream("audio.mp3"),
                model: "whisper-1",
                response_format: "verbose_json",
                timestamp_granularities: ["segment"]
              });

              console.log(transcription.segments);
            }
            main();

            """,
          csharp: """
            using System;

            using OpenAI.Audio;

            string audioFilePath = "audio.mp3";

            AudioClient client = new(
                model: "whisper-1",
                apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY")
            );

            AudioTranscriptionOptions options = new()
            {
                ResponseFormat = AudioTranscriptionFormat.Verbose,
                TimestampGranularities = AudioTimestampGranularities.Segment,
            };

            AudioTranscription transcription = client.TranscribeAudio(audioFilePath, options);

            foreach (TranscribedSegment segment in transcription.Segments)
            {
                Console.WriteLine($"{segment.StartTime} - {segment.EndTime}: {segment.Text}");
            }

            """,
        },
        response: """
          {
            "task": "transcribe",
            "language": "english",
            "duration": 3.32,
            "text": "The beach was a popular spot on a hot summer day.",
            "segments": [
              {
                "id": 0,
                "seek": 0,
                "start": 0.0,
                "end": 3.319999933242798,
                "text": " The beach was a popular spot on a hot summer day.",
                "tokens": [
                  50364, 440, 7534, 390, 257, 3743, 4008, 322, 257, 2368, 4266, 786, 13, 50530
                ],
                "temperature": 0.0,
                "avg_logprob": -0.2860786020755768,
                "compression_ratio": 1.2363636493682861,
                "no_speech_prob": 0.00985979475080967
              }
            ],
            "usage": {
              "type": "duration",
              "seconds": 4
            }
          }

          """,
      }
    ],
  }
)
@tag("Audio")
@sharedRoute
op createTranscription(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateTranscriptionRequest,
): Body<CreateTranscriptionResponseJson | CreateTranscriptionResponseDiarizedJson | CreateTranscriptionResponseVerboseJson>;

/** Transcribes audio into the input language, streamed as server-sent events. */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
@post
@sharedRoute
@route("/audio/transcriptions")
@tag("Audio")
op createTranscriptionStreaming(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateTranscriptionRequest,
): SSEStream<CreateTranscriptionStreamingResponse>;

/** Translates audio into English. */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-unnamed-union" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-autorest/union-unsupported" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Create translation")
@post
@route("/audio/translations")
@extension(
  "x-oaiMeta",
  #{
    name: "Create translation",
    group: "audio",
    returns: "The translated text.",
    examples: #{
      response: """
        {
          "text": "Hello, my name is Wolfgang and I come from Germany. Where are you heading today?"
        }
        
        """,
      request: #{
        curl: """
          curl https://api.openai.com/v1/audio/translations \\
            -H "Authorization: Bearer $OPENAI_API_KEY" \\
            -H "Content-Type: multipart/form-data" \\
            -F file="@/path/to/file/german.m4a" \\
            -F model="whisper-1"
          
          """,
        python: """
          import os
          from openai import OpenAI
          
          client = OpenAI(
              api_key=os.environ.get("OPENAI_API_KEY"),  # This is the default and can be omitted
          )
          translation = client.audio.translations.create(
              file=b"raw file contents",
              model="whisper-1",
          )
          print(translation)
          """,
        javascript: """
          import fs from "fs";
          import OpenAI from "openai";
          
          const openai = new OpenAI();
          
          async function main() {
              const translation = await openai.audio.translations.create({
                  file: fs.createReadStream("speech.mp3"),
                  model: "whisper-1",
              });
          
              console.log(translation.text);
          }
          main();
          
          """,
        csharp: """
          using System;
          
          using OpenAI.Audio;
          
          string audioFilePath = "audio.mp3";
          
          AudioClient client = new(
              model: "whisper-1",
              apiKey: Environment.GetEnvironmentVariable("OPENAI_API_KEY")
          );
          
          AudioTranscription transcription = client.TranscribeAudio(audioFilePath);
          
          Console.WriteLine($"{transcription.Text}");
          
          """,
        `node.js`: """
          import OpenAI from 'openai';
          
          const client = new OpenAI({
            apiKey: process.env['OPENAI_API_KEY'], // This is the default and can be omitted
          });
          
          const translation = await client.audio.translations.create({
            file: fs.createReadStream('speech.mp3'),
            model: 'whisper-1',
          });
          
          console.log(translation);
          """,
        go: """
          package main
          
          import (
            "bytes"
            "context"
            "fmt"
            "io"
          
            "github.com/openai/openai-go"
            "github.com/openai/openai-go/option"
          )
          
          func main() {
            client := openai.NewClient(
              option.WithAPIKey("My API Key"),
            )
            translation, err := client.Audio.Translations.New(context.TODO(), openai.AudioTranslationNewParams{
              File: io.Reader(bytes.NewBuffer([]byte("some file contents"))),
              Model: openai.AudioModelWhisper1,
            })
            if err != nil {
              panic(err.Error())
            }
            fmt.Printf("%+v
          ", translation)
          }
          
          """,
        java: """
          package com.openai.example;
          
          import com.openai.client.OpenAIClient;
          import com.openai.client.okhttp.OpenAIOkHttpClient;
          import com.openai.models.audio.AudioModel;
          import com.openai.models.audio.translations.TranslationCreateParams;
          import com.openai.models.audio.translations.TranslationCreateResponse;
          import java.io.ByteArrayInputStream;
          
          public final class Main {
              private Main() {}
          
              public static void main(String[] args) {
                  OpenAIClient client = OpenAIOkHttpClient.fromEnv();
          
                  TranslationCreateParams params = TranslationCreateParams.builder()
                      .file(ByteArrayInputStream("some content".getBytes()))
                      .model(AudioModel.WHISPER_1)
                      .build();
                  TranslationCreateResponse translation = client.audio().translations().create(params);
              }
          }
          """,
        ruby: """
          require "openai"
          
          openai = OpenAI::Client.new(api_key: "My API Key")
          
          translation = openai.audio.translations.create(file: Pathname(__FILE__), model: :"whisper-1")
          
          puts(translation)
          """,
      },
    },
  }
)
@tag("Audio")
op createTranslation(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateTranslationRequest,
): Body<CreateTranslationResponseJson | CreateTranslationResponseVerboseJson>;

/**List consent recordings available to your organization for creating custom voices.
See the [custom voices guide](/docs/guides/text-to-speech#custom-voices). Custom voices are limited to eligible customers.*/
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Returns a list of voice consent recordings.")
@get
@route("/audio/voice_consents")
@extension("x-ms-list", true)
@list
@extension(
  "x-oaiMeta",
  #{
    name: "List voice consents",
    group: "audio",
    examples: #{
      request: #{
        curl: """
          curl https://api.openai.com/v1/audio/voice_consents?limit=20 \\
            -H "Authorization: Bearer $OPENAI_API_KEY"
          
          """,
      },
      response: "",
    },
  }
)
@tag("Audio")
op listVoiceConsents(
  /** A cursor for use in pagination. `after` is an object ID that defines your place in the list. For instance, if you make a list request and receive 100 objects, ending with obj_foo, your subsequent call can include after=obj_foo in order to fetch the next page of the list. */
  #suppress "@azure-tools/typespec-azure-core/no-query-explode" "Auto-suppressed warnings non-applicable rules during import."
  #suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
  @query(#{ explode: true })
  @continuationToken
  @extension("x-ms-list-continuation-token", true)
  after?: string,

  /** A limit on the number of objects to be returned. Limit can range between 1 and 100, and the default is 20. */
  #suppress "@azure-tools/typespec-azure-core/no-query-explode" "Auto-suppressed warnings non-applicable rules during import."
  @query(#{ explode: true })
  limit?: integer = 20,
): VoiceConsentListResource | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
};

/**Upload a consent recording that authorizes creation of a custom voice.
See the [custom voices guide](/docs/guides/text-to-speech#custom-voices) for requirements and best practices. Custom voices are limited to eligible customers.*/
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Upload a voice consent recording.")
@post
@route("/audio/voice_consents")
@extension(
  "x-oaiMeta",
  #{
    name: "Create voice consent",
    group: "audio",
    examples: #{
      request: #{
        curl: """
          curl https://api.openai.com/v1/audio/voice_consents \\
            -X POST \\
            -H "Authorization: Bearer $OPENAI_API_KEY" \\
            -F "name=John Doe" \\
            -F "language=en-US" \\
            -F "recording=@$HOME/consent_recording.wav;type=audio/x-wav"
          
          """,
      },
      response: "",
    },
  }
)
@tag("Audio")
op createVoiceConsent(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateVoiceConsentRequest,
): VoiceConsentResource | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
};

/**Delete a consent recording that was uploaded for creating custom voices.
See the [custom voices guide](/docs/guides/text-to-speech#custom-voices). Custom voices are limited to eligible customers.*/
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Deletes a voice consent recording.")
@delete
@route("/audio/voice_consents/{consent_id}")
@extension(
  "x-oaiMeta",
  #{
    name: "Delete voice consent",
    group: "audio",
    examples: #{
      request: #{
        curl: """
          curl https://api.openai.com/v1/audio/voice_consents/cons_1234 \\
            -X DELETE \\
            -H "Authorization: Bearer $OPENAI_API_KEY"
          
          """,
      },
      response: "",
    },
  }
)
@tag("Audio")
op deleteVoiceConsent(
  /** The ID of the consent recording to delete. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  consent_id: string,
): VoiceConsentDeletedResource | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
};

/**Retrieve consent recording metadata used for creating custom voices.
See the [custom voices guide](/docs/guides/text-to-speech#custom-voices). Custom voices are limited to eligible customers.*/
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Retrieves a voice consent recording.")
@get
@route("/audio/voice_consents/{consent_id}")
@extension(
  "x-oaiMeta",
  #{
    name: "Retrieve voice consent",
    group: "audio",
    examples: #{
      request: #{
        curl: """
          curl https://api.openai.com/v1/audio/voice_consents/cons_1234 \\
            -H "Authorization: Bearer $OPENAI_API_KEY"
          
          """,
      },
      response: "",
    },
  }
)
@tag("Audio")
op getVoiceConsent(
  /** The ID of the consent recording to retrieve. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  consent_id: string,
): VoiceConsentResource | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
};

/**Update consent recording metadata used for creating custom voices. This endpoint updates metadata only and does not replace the underlying audio.
See the [custom voices guide](/docs/guides/text-to-speech#custom-voices). Custom voices are limited to eligible customers.*/
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Updates a voice consent recording (metadata only).")
@post
@route("/audio/voice_consents/{consent_id}")
@extension(
  "x-oaiMeta",
  #{
    name: "Update voice consent",
    group: "audio",
    examples: #{
      request: #{
        curl: """
          curl https://api.openai.com/v1/audio/voice_consents/cons_1234 \\
            -X POST \\
            -H "Authorization: Bearer $OPENAI_API_KEY" \\
            -H "Content-Type: application/json" \\
            -d '{
              "name": "John Doe"
            }'
          
          """,
      },
      response: "",
    },
  }
)
@tag("Audio")
op updateVoiceConsent(
  /** The ID of the consent recording to update. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  consent_id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: UpdateVoiceConsentRequest,
): VoiceConsentResource | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
};

/**Create a custom voice you can use for audio output (for example, in Text-to-Speech and the Realtime API). This requires an audio sample and a previously uploaded consent recording.
See the [custom voices guide](/docs/guides/text-to-speech#custom-voices) for requirements and best practices. Custom voices are limited to eligible customers.*/
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Creates a custom voice.")
@post
@route("/audio/voices")
@extension(
  "x-oaiMeta",
  #{
    name: "Create voice",
    group: "audio",
    examples: #{
      request: #{
        curl: """
          curl https://api.openai.com/v1/audio/voices \\
            -X POST \\
            -H "Authorization: Bearer $OPENAI_API_KEY" \\
            -F "name=My new voice" \\
            -F "consent=cons_1234" \\
            -F "audio_sample=@$HOME/audio_sample.wav;type=audio/x-wav"
          
          """,
      },
      response: "",
    },
  }
)
@tag("Audio")
op createVoice(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateVoiceRequest,
): VoiceResource | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: AudioErrorResponse;
};
