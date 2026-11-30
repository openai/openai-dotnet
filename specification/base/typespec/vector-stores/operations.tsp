import "@typespec/http";
import "@typespec/openapi";
import "./models.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace OpenAI.VectorStores;

/** Returns a list of vector stores. */
@tag("Vector stores")
@summary("List vector stores")
@get
@route("/vector_stores")
@list
op listVectorStores(
  ...VectorStoreCollectionOptions,
): ListVectorStoresResponse | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Creates a vector store. */
@tag("Vector stores")
@summary("Create vector store")
@post
@route("/vector_stores")
op createVectorStore(
  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: CreateVectorStoreRequest,
): VectorStoreObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Deletes a vector store. */
@tag("Vector stores")
@summary("Delete vector store")
@delete
@route("/vector_stores/{vector_store_id}")
op deleteVectorStore(
  /** The ID of the vector store to delete. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,
): DeleteVectorStoreResponse | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Retrieves a vector store. */
@tag("Vector stores")
@summary("Retrieve vector store")
@get
@route("/vector_stores/{vector_store_id}")
op getVectorStore(
  /** The ID of the vector store to retrieve. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,
): VectorStoreObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Modifies a vector store. */
@tag("Vector stores")
@summary("Modify vector store")
@post
@route("/vector_stores/{vector_store_id}")
op modifyVectorStore(
  /** The ID of the vector store to modify. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: UpdateVectorStoreRequest,
): VectorStoreObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Create a vector store file batch. */
@tag("Vector stores")
@summary("Create vector store file batch")
@post
@route("/vector_stores/{vector_store_id}/file_batches")
op createVectorStoreFileBatch(
  /** The ID of the vector store for which to create a File Batch. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: CreateVectorStoreFileBatchRequest,
): VectorStoreFileBatchObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Retrieves a vector store file batch. */
@tag("Vector stores")
@summary("Retrieve vector store file batch")
@get
@route("/vector_stores/{vector_store_id}/file_batches/{batch_id}")
op getVectorStoreFileBatch(
  /** The ID of the vector store that the file batch belongs to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  /** The ID of the file batch being retrieved. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  batch_id: string,
): VectorStoreFileBatchObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Cancel a vector store file batch. This attempts to cancel the processing of files in this batch as soon as possible. */
@tag("Vector stores")
@summary("Cancel vector store file batch")
@post
@route("/vector_stores/{vector_store_id}/file_batches/{batch_id}/cancel")
op cancelVectorStoreFileBatch(
  /** The ID of the vector store that the file batch belongs to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  /** The ID of the file batch to cancel. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  batch_id: string,
): VectorStoreFileBatchObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Returns a list of vector store files in a batch. */
@tag("Vector stores")
@summary("List vector store files in a batch")
@get
@route("/vector_stores/{vector_store_id}/file_batches/{batch_id}/files")
@list
op listFilesInVectorStoreBatch(
  /** The ID of the vector store that the files belong to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  /** The ID of the file batch that the files belong to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  batch_id: string,

  ...VectorStoreFileCollectionOptions,
): ListVectorStoreFilesResponse | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Returns a list of vector store files. */
@tag("Vector stores")
@summary("List vector store files")
@get
@route("/vector_stores/{vector_store_id}/files")
@list
op listVectorStoreFiles(
  /** The ID of the vector store that the files belong to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  ...VectorStoreFileCollectionOptions,
): ListVectorStoreFilesResponse | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Create a vector store file by attaching a [File](https://platform.openai.com/docs/api-reference/files) to a [vector store](https://platform.openai.com/docs/api-reference/vector-stores/object). */
@tag("Vector stores")
@summary("Create vector store file")
@post
@route("/vector_stores/{vector_store_id}/files")
op createVectorStoreFile(
  /** The ID of the vector store for which to create a File. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: CreateVectorStoreFileRequest,
): VectorStoreFileObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Delete a vector store file. This will remove the file from the vector store but the file itself will not be deleted. To delete the file, use the [delete file](https://platform.openai.com/docs/api-reference/files/delete) endpoint. */
@tag("Vector stores")
@summary("Delete vector store file")
@delete
@route("/vector_stores/{vector_store_id}/files/{file_id}")
op deleteVectorStoreFile(
  /** The ID of the vector store that the file belongs to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  /** The ID of the file to delete. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  file_id: string,
): DeleteVectorStoreFileResponse | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Retrieves a vector store file. */
@tag("Vector stores")
@summary("Retrieve vector store file")
@get
@route("/vector_stores/{vector_store_id}/files/{file_id}")
op getVectorStoreFile(
  /** The ID of the vector store that the file belongs to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  /** The ID of the file being retrieved. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  file_id: string,
): VectorStoreFileObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Update attributes on a vector store file. */
@tag("Vector stores")
@summary("Update vector store file attributes")
@post
@route("/vector_stores/{vector_store_id}/files/{file_id}")
op updateVectorStoreFileAttributes(
  /** The ID of the vector store the file belongs to. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  /** The ID of the file to update attributes. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  file_id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: UpdateVectorStoreFileAttributesRequest,
): VectorStoreFileObject | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Retrieve the parsed contents of a vector store file. */
@tag("Vector stores")
@summary("Retrieve vector store file content")
@get
@route("/vector_stores/{vector_store_id}/files/{file_id}/content")
op retrieveVectorStoreFileContent(
  /** The ID of the vector store. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  /** The ID of the file within the vector store. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  file_id: string,
): VectorStoreFileContentResponse | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};

/** Search a vector store for relevant chunks based on a query and file attributes filter. */
@tag("Vector stores")
@summary("Search vector store")
@post
@route("/vector_stores/{vector_store_id}/search")
op searchVectorStore(
  /** The ID of the vector store to search. */
  #suppress "@azure-tools/typespec-azure-core/casing-style" "Auto-suppressed warnings non-applicable rules during import."
  @path
  vector_store_id: string,

  #suppress "@azure-tools/typespec-azure-core/documentation-required" "Auto-suppressed warnings non-applicable rules during import."
  @body
  body: VectorStoreSearchRequest,
): VectorStoreSearchResultsPage | {
  @maxValue(499)
  @minValue(400)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
} | {
  @maxValue(599)
  @minValue(500)
  @statusCode
  statusCode: int32;

  @body
  body: VectorStoresErrorResponse;
};
