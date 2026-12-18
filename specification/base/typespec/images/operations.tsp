import "@typespec/http";
import "@typespec/openapi";
import "./models.tsp";
import "@typespec/sse";
using TypeSpec.Http;
using TypeSpec.OpenAPI;
using TypeSpec.SSE;
namespace OpenAI;
/** Creates an edited or extended image given one or more source images and a prompt. This endpoint supports GPT Image models. */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Create image edit")
@post
@route("/images/edits")
@extension(
  "x-oaiMeta",
  #{
    name: "Create image edit",
    group: "images",
    returns: "Returns an [image](https://platform.openai.com/docs/api-reference/images/object) object.",
    examples: #[
      #{
        title: "Edit image",
        request: #{
          curl: """
            image_base64=$(
              curl -fsS -X POST "https://api.openai.com/v1/images/edits" \\
                -H "Authorization: Bearer $OPENAI_API_KEY" \\
                -F "model=gpt-image-2.6-flare" \\
                -F "image[]=@body-lotion.png" \\
                -F "image[]=@bath-bomb.png" \\
                -F "image[]=@incense-kit.png" \\
                -F "image[]=@soap.png" \\
                -F 'prompt=Create a lovely gift basket with these four items in it' |
                jq -er '.data[0].b64_json | strings | select(length > 0)'
            ) && [ -n "$image_base64" ] &&
              printf '%s' "$image_base64" | base64 --decode > gift-basket.png

            """,
          python: """
            import base64
            from openai import OpenAI
            client = OpenAI()

            prompt = \"\"\"
            Generate a photorealistic image of a gift basket on a white background
            labeled 'Relax & Unwind' with a ribbon and handwriting-like font,
            containing all the items in the reference pictures.
            \"\"\"

            result = client.images.edit(
                model="gpt-image-2.6-flare",
                image=[
                    open("body-lotion.png", "rb"),
                    open("bath-bomb.png", "rb"),
                    open("incense-kit.png", "rb"),
                    open("soap.png", "rb"),
                ],
                prompt=prompt
            )

            if not result.data or not result.data[0].b64_json:
                raise ValueError("No image data was returned.")
            image_base64 = result.data[0].b64_json
            image_bytes = base64.b64decode(image_base64)

            # Save the image to a file
            with open("gift-basket.png", "wb") as f:
                f.write(image_bytes)

            """,
          javascript: """
            import fs from "fs";
            import OpenAI, { toFile } from "openai";

            const client = new OpenAI();

            const imageFiles = [
                "bath-bomb.png",
                "body-lotion.png",
                "incense-kit.png",
                "soap.png",
            ];

            const images = await Promise.all(
                imageFiles.map(async (file) =>
                    await toFile(fs.createReadStream(file), null, {
                        type: "image/png",
                    })
                ),
            );

            const rsp = await client.images.edit({
                model: "gpt-image-2.6-flare",
                image: images,
                prompt: "Create a lovely gift basket with these four items in it",
            });

            const imageBase64 = rsp.data?.[0]?.b64_json;
            if (!imageBase64) {
                throw new Error("No image data was returned.");
            }

            fs.writeFileSync("basket.png", Buffer.from(imageBase64, "base64"));

            """,
        },
      },
      #{
        title: "Streaming",
        request: #{
          curl: """
            curl -s -N -X POST "https://api.openai.com/v1/images/edits" \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -F "model=gpt-image-2.6-flare" \\
              -F "image[]=@body-lotion.png" \\
              -F "image[]=@bath-bomb.png" \\
              -F "image[]=@incense-kit.png" \\
              -F "image[]=@soap.png" \\
              -F 'prompt=Create a lovely gift basket with these four items in it' \\
              -F "stream=true"

            """,
          python: """
            from openai import OpenAI

            client = OpenAI()

            prompt = \"\"\"
            Generate a photorealistic image of a gift basket on a white background
            labeled 'Relax & Unwind' with a ribbon and handwriting-like font,
            containing all the items in the reference pictures.
            \"\"\"

            stream = client.images.edit(
                model="gpt-image-2.6-flare",
                image=[
                    open("body-lotion.png", "rb"),
                    open("bath-bomb.png", "rb"),
                    open("incense-kit.png", "rb"),
                    open("soap.png", "rb"),
                ],
                prompt=prompt,
                stream=True
            )

            for event in stream:
                print(event)

            """,
          javascript: """
            import fs from "fs";
            import OpenAI, { toFile } from "openai";

            const client = new OpenAI();

            const imageFiles = [
                "bath-bomb.png",
                "body-lotion.png",
                "incense-kit.png",
                "soap.png",
            ];

            const images = await Promise.all(
                imageFiles.map(async (file) =>
                    await toFile(fs.createReadStream(file), null, {
                        type: "image/png",
                    })
                ),
            );

            const stream = await client.images.edit({
                model: "gpt-image-2.6-flare",
                image: images,
                prompt: "Create a lovely gift basket with these four items in it",
                stream: true,
            });

            for await (const event of stream) {
                console.log(event);
            }

            """,
        },
        response: """
          event: image_edit.partial_image
          data: {"type":"image_edit.partial_image","b64_json":"...","partial_image_index":0}

          event: image_edit.completed
          data: {"type":"image_edit.completed","b64_json":"...","usage":{"total_tokens":100,"input_tokens":50,"output_tokens":50,"input_tokens_details":{"text_tokens":10,"image_tokens":40}}}

          """,
      }
    ],
  }
)
@tag("Images")
@sharedRoute
op createImageEdit(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateImageEditRequest,
): ImagesResponse;

/** Creates an edited or extended image given one or more source images and a prompt, streamed as server-sent events. */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
@post
@sharedRoute
@route("/images/edits")
@tag("Images")
op createImageEditStreaming(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateImageEditRequest,
): SSEStream<CreateImageEditStreamingResponse>;

/** Creates an image given a prompt. [Learn more](https://platform.openai.com/docs/guides/images). */
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Create image")
@post
@route("/images/generations")
@extension(
  "x-oaiMeta",
  #{
    name: "Create image",
    group: "images",
    returns: "Returns an [image](https://platform.openai.com/docs/api-reference/images/object) object.",
    examples: #[
      #{
        title: "Generate image",
        request: #{
          curl: """
            curl https://api.openai.com/v1/images/generations \\
              -H "Content-Type: application/json" \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -d '{
                "model": "gpt-image-2.6-flare",
                "prompt": "A cute baby sea otter",
                "n": 1,
                "size": "1024x1024"
              }'

            """,
          python: """
            import base64
            from openai import OpenAI
            client = OpenAI()

            img = client.images.generate(
                model="gpt-image-2.6-flare",
                prompt="A cute baby sea otter",
                n=1,
                size="1024x1024"
            )

            if not img.data or not img.data[0].b64_json:
                raise ValueError("No image data was returned.")
            image_bytes = base64.b64decode(img.data[0].b64_json)
            with open("output.png", "wb") as f:
                f.write(image_bytes)

            """,
          javascript: """
            import OpenAI from "openai";
            import { writeFile } from "fs/promises";

            const client = new OpenAI();

            const img = await client.images.generate({
              model: "gpt-image-2.6-flare",
              prompt: "A cute baby sea otter",
              n: 1,
              size: "1024x1024"
            });

            const imageBase64 = img.data?.[0]?.b64_json;
            if (!imageBase64) {
              throw new Error("No image data was returned.");
            }

            await writeFile("output.png", Buffer.from(imageBase64, "base64"));

            """,
        },
        response: """
          {
            "created": 1713833628,
            "data": [
              {
                "b64_json": "..."
              }
            ],
            "usage": {
              "total_tokens": 100,
              "input_tokens": 50,
              "output_tokens": 50,
              "input_tokens_details": {
                "text_tokens": 10,
                "image_tokens": 40
              }
            }
          }

          """,
      },
      #{
        title: "Streaming",
        request: #{
          curl: """
            curl https://api.openai.com/v1/images/generations \\
              -H "Content-Type: application/json" \\
              -H "Authorization: Bearer $OPENAI_API_KEY" \\
              -d '{
                "model": "gpt-image-2.6-flare",
                "prompt": "A cute baby sea otter",
                "n": 1,
                "size": "1024x1024",
                "stream": true
              }' \\
              --no-buffer

            """,
          python: """
            from openai import OpenAI

            client = OpenAI()

            stream = client.images.generate(
                model="gpt-image-2.6-flare",
                prompt="A cute baby sea otter",
                n=1,
                size="1024x1024",
                stream=True
            )

            for event in stream:
                print(event)

            """,
          javascript: """
            import OpenAI from "openai";

            const client = new OpenAI();

            const stream = await client.images.generate({
              model: "gpt-image-2.6-flare",
              prompt: "A cute baby sea otter",
              n: 1,
              size: "1024x1024",
              stream: true,
            });

            for await (const event of stream) {
              console.log(event);
            }

            """,
        },
        response: """
          event: image_generation.partial_image
          data: {"type":"image_generation.partial_image","b64_json":"...","partial_image_index":0}

          event: image_generation.completed
          data: {"type":"image_generation.completed","b64_json":"...","usage":{"total_tokens":100,"input_tokens":50,"output_tokens":50,"input_tokens_details":{"text_tokens":10,"image_tokens":40}}}

          """,
      }
    ],
  }
)
@tag("Images")
@sharedRoute
op createImage(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: CreateImageRequest,
): ImagesResponse;

/** Creates an image given a prompt, streamed as server-sent events. */
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
@post
@sharedRoute
@route("/images/generations")
@tag("Images")
op createImageStreaming(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: CreateImageRequest,
): SSEStream<CreateImageStreamingResponse>;

/** Image variations have retired. Use the image edits endpoint with a source image and a prompt. */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Create image variation")
#deprecated "This endpoint is retired and no longer available. Use the image edits endpoint with a GPT Image model and a prompt to create a variation of an image."
@post
@route("/images/variations")
@extension(
  "x-oaiMeta",
  #{
    name: "Create image variation",
    group: "images",
    legacy: true,
    returns: "Image variations retired on May 12, 2026. Requests return HTTP 410. Use [image edits](https://developers.openai.com/api/reference/resources/images/methods/edit) with a GPT Image model, a source image and a prompt.",
    examples: #[],
  }
)
@tag("Images")
op createImageVariation(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateImageVariationRequest,
): ImagesResponse;
