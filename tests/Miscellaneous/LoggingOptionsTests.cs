using Microsoft.Extensions.Logging;
using Moq;
using NUnit.Framework;
using OpenAI.Tests.Utility;
using System;
using System.ClientModel.Primitives;
using System.Linq;
using System.Net.Http;
using System.Threading.Tasks;

namespace OpenAI.Tests.Miscellaneous;

public class LoggingOptionsTests
{
    [TestCase(false)]
    [TestCase(true)]
    public async Task RequestLoggingHonorsClearedAllowlists(bool clear)
    {
        var logger = new Mock<ILogger>();
        logger.Setup(l => l.IsEnabled(It.IsAny<LogLevel>())).Returns(true);
        var factory = new Mock<ILoggerFactory>();
        factory.Setup(f => f.CreateLogger(It.IsAny<string>())).Returns(logger.Object);

        using var handler = new RetryTestHandler(n => RetryTestHandler.Response(n, 200));
        using var http = new HttpClient(handler);
        var options = RetryTestHandler.Options(http);
        options.ClientLoggingOptions = new ClientLoggingOptions { LoggerFactory = factory.Object, EnableMessageLogging = true };
        if (clear)
        {
            options.ClientLoggingOptions.AllowedHeaderNames.Clear();
            options.ClientLoggingOptions.AllowedQueryParameters.Clear();
        }
        var request = new RequestOptions();
        request.SetHeader("X-Private", "private-sentinel");
        request.SetHeader("User-Agent", "private-app");
        request.AddPolicy(new TestPipelinePolicy(m =>
            m.Request.Uri = new UriBuilder(m.Request.Uri) { Query = "api-version=private-version" }.Uri), PipelinePosition.PerCall);
        await RetryTestHandler.Send(true, options, request);

        string logs = string.Join("\n", logger.Invocations.Where(i => i.Method.Name == nameof(ILogger.Log)).Select(i => i.Arguments[2]));
        using (Assert.EnterMultipleScope())
        {
            Assert.That(logs, Does.Contain("api-version").And.Not.Contain("private-sentinel"));
            Assert.That(logs.Contains("private-version"), Is.EqualTo(!clear));
            Assert.That(logs.Contains("private-app"), Is.EqualTo(!clear));
        }
    }
}
