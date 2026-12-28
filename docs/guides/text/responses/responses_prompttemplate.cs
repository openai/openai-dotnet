// SAMPLE: Compose a prompt with local variables
// GUIDANCE: Instructions to run this code: https://aka.ms/oai/net/start
#pragma warning disable OPENAI001

#:package OpenAI@2.*
#:property PublishAot=false

using OpenAI.Responses;

string key = Environment.GetEnvironmentVariable("OPENAI_API_KEY")!;
ResponsesClient client = new(key);

string customerName = "Jane Doe";
string product = "40oz juice box";
ResponseResult response = client.CreateResponse(
    "gpt-6.2-sol", $"Write a thank-you note to {customerName} for purchasing a {product}.");

Console.WriteLine(response.GetOutputText());
