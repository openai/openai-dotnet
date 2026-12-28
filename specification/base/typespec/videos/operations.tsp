import "@typespec/http";
import "@typespec/openapi";

import "./models.tsp";
using TypeSpec.Http;
using TypeSpec.OpenAPI;
namespace OpenAI;
/** List videos */
#suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-names" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("List videos")
@get
@route("/videos")
@extension(
  "x-oaiMeta",
  #{
    name: "List videos",
    group: "videos",
    path: "list",
    legacy: true,
    returns: "The Videos API shut down on September 24, 2026. There is no direct replacement.",
    examples: #[],
  }
)
@tag("Videos")
@list
op ListVideos(
  ...VideoCollectionOptions,
): VideoListResource;

/** Create a video */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Create video")
@post
@route("/videos")
@extension(
  "x-oaiMeta",
  #{
    name: "Create video",
    group: "videos",
    path: "create",
    legacy: true,
    returns: "The Videos API shut down on September 24, 2026. There is no direct replacement.",
    examples: #[],
  }
)
@tag("Videos")
op createVideo(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateVideoBody,
): VideoResource;

/** Delete a video */
#suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-names" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Delete video")
@delete
@route("/videos/{video_id}")
@extension(
  "x-oaiMeta",
  #{
    name: "Delete video",
    group: "videos",
    path: "delete",
    legacy: true,
    returns: "The Videos API shut down on September 24, 2026. There is no direct replacement.",
    examples: #[],
  }
)
@tag("Videos")
op DeleteVideo(
  /** The identifier of the video to delete. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  video_id: string,
): DeletedVideoResource;

/** Retrieve a video */
#suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-names" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Retrieve video")
@get
@route("/videos/{video_id}")
@extension(
  "x-oaiMeta",
  #{
    name: "Retrieve video",
    group: "videos",
    path: "retrieve",
    legacy: true,
    returns: "The Videos API shut down on September 24, 2026. There is no direct replacement.",
    examples: #[],
  }
)
@tag("Videos")
op GetVideo(
  /** The identifier of the video to retrieve. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  video_id: string,
): VideoResource;

/** Download video content */
#suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/response-schema-problem" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-names" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Retrieve video content")
@get
@route("/videos/{video_id}/content")
@extension(
  "x-oaiMeta",
  #{
    name: "Retrieve video content",
    group: "videos",
    path: "content",
    legacy: true,
    returns: "The Videos API shut down on September 24, 2026. There is no direct replacement.",
    examples: #[],
  }
)
@tag("Videos")
op RetrieveVideoContent(
  /** The identifier of the video whose media to download. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  video_id: string,

  /** Which downloadable asset to return. Defaults to the MP4 video. */
  #suppress "@azure-tools/typespec-azure-core/no-query-explode" "Auto-suppressed warnings non-applicable rules during import."
  @query(#{ explode: true })
  variant?: VideoContentVariant,
): {
  @header
  contentType: "video/mp4";

  @body
  body: bytes;
} | {
  @header
  contentType: "image/webp";

  @body
  body: bytes;
} | Body<string>;

/** Create a video remix */
#suppress "@azure-tools/typespec-azure-core/byos" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/use-standard-operations" "Auto-suppressed warnings non-applicable rules during import."
#suppress "@azure-tools/typespec-azure-core/no-openapi" "Auto-suppressed warnings non-applicable rules during import."
@summary("Remix video")
@post
@route("/videos/{video_id}/remix")
@extension(
  "x-oaiMeta",
  #{
    name: "Remix video",
    group: "videos",
    path: "remix",
    legacy: true,
    returns: "The Videos API shut down on September 24, 2026. There is no direct replacement.",
    examples: #[],
  }
)
@tag("Videos")
op CreateVideoRemix(
  /** The identifier of the completed video to remix. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  video_id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @header
  contentType: "multipart/form-data",

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @multipartBody
  body: CreateVideoRemixBody,
): VideoResource;
