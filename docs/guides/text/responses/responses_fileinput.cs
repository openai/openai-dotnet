// SAMPLE: Pass a PDF directly as a message content part
// GUIDANCE: Instructions to run this code: https://aka.ms/oai/net/start
#pragma warning disable OPENAI001

#:package OpenAI@2.*
#:property PublishAot=false

using OpenAI.Responses;
using OpenAI.Files;

string key = Environment.GetEnvironmentVariable("OPENAI_API_KEY")!;
ResponsesClient client = new(key);

// Upload a PDF to use in this request.
OpenAIFileClient files = new(key);
OpenAIFile file = files.UploadFile("draconomicon.pdf", FileUploadPurpose.UserData);

try
{
    ResponseItem message = ResponseItem.CreateUserMessageItem([
        ResponseContentPart.CreateInputFilePart(file.Id),
        ResponseContentPart.CreateInputTextPart("Summarize what this document says about dragons.")
    ]);
    ResponseResult response = client.CreateResponse(new CreateResponseOptions("gpt-6.2-sol", [message]));
    Console.WriteLine(response.GetOutputText());
}
finally
{
    files.DeleteFile(file.Id);
}
