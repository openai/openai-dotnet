using System;
using System.ClientModel;
using System.ClientModel.Primitives;

namespace OpenAI;

internal static class OpenAIClientUtilities
{
    public const string OpenAIV1Endpoint = "https://api.openai.com/v1";

    private const string AuthorizationHeader = "Authorization";
    private const string AuthorizationApiKeyPrefix = "Bearer";

    private const string OpenAIOrganizationHeaderName = "OpenAI-Organization";
    private const string OpenAIProjectHeaderName = "OpenAI-Project";
    private const string UserAgentHeaderName = "User-Agent";

    public static AuthenticationPolicy CreateApiKeyAuthenticationPolicy(ApiKeyCredential credential)
    {
        Argument.AssertNotNull(credential, nameof(credential));
        return ApiKeyAuthenticationPolicy.CreateHeaderApiKeyPolicy(credential, AuthorizationHeader, AuthorizationApiKeyPrefix);
    }

    public static ClientPipeline CreatePipeline(
        AuthenticationPolicy authenticationPolicy,
        ClientPipelineOptions options,
        string userAgentApplicationId,
        string organizationId,
        string projectId)
    {
        PipelinePolicy configured = options.RetryPolicy;
        bool useOpenAIRetries = configured is null or OpenAIRetryPolicy;
        if (useOpenAIRetries)
        {
            // Freeze the caller's options as ClientPipeline.Create normally does. Install
            // the OpenAI default on a copy so callers can share their options across clients.
            options.Freeze();
            ClientLoggingOptions logging = options.ClientLoggingOptions;
            options = options.Clone();
            options.AddPolicy(new StreamReconnectPolicy(), PipelinePosition.PerCall);
            options.RetryPolicy ??= new OpenAIRetryPolicy(OpenAIRetryPolicy.DefaultMaxRetries, logging, implicitPolicy: true);
            if (configured is OpenAIRetryPolicy { IsCustomPolicy: true } custom)
            {
                options.RetryPolicy = new RetryBudget.CustomRetry(custom);
            }
            int maxRetries = (options.RetryPolicy as OpenAIRetryPolicy)?.MaxRetries ?? OpenAIRetryPolicy.DefaultMaxRetries;
            // Keep explicitly cleared allowlists. Cloning logging options can re-enable default fields.
            options.ClientLoggingOptions = logging;
            if (configured is OpenAIRetryPolicy { IsCustomPolicy: false })
            {
                options.RetryPolicy = new OpenAIRetryPolicy(maxRetries, options.ClientLoggingOptions);
            }
        }

        return ClientPipeline.Create(
            options: options,
            perCallPolicies: [CreateAddCustomHeadersPolicy(userAgentApplicationId, organizationId, projectId)],
            perTryPolicies: useOpenAIRetries ? [RetryBudget.BeforeAttempt, authenticationPolicy] : [authenticationPolicy],
            beforeTransportPolicies: []);
    }

    public static Uri GetEndpoint(Uri endpoint)
    {
        return endpoint ?? new Uri(OpenAIV1Endpoint);
    }

    private static PipelinePolicy CreateAddCustomHeadersPolicy(string userAgentApplicationId, string organizationId, string projectId)
    {
        // Evaluated once when the pipeline is built, so the request path is a single field test.
        bool isTelemetryDisabled = PlatformTelemetry.IsTelemetryDisabled();

        // Opting out means no telemetry work is performed at all. The application id feeds only the user
        // agent, so when it will not be sent the value is unused and neither composed nor validated: the
        // length bound exists to keep the header from being inflated, and there is no header to inflate.
        TelemetryDetails telemetryDetails = isTelemetryDisabled
            ? null
            : new TelemetryDetails(typeof(OpenAIClientUtilities).Assembly, userAgentApplicationId);

        return new GenericActionPipelinePolicy((message) =>
        {
            if (message?.Request?.Headers is null)
            {
                return;
            }

            // Opting out of telemetry suppresses both the platform metadata headers and the user agent that
            // this library would otherwise add. A caller-supplied user agent is still honored.
            if (!isTelemetryDisabled)
            {
                if (!message.Request.Headers.TryGetValue(UserAgentHeaderName, out string _))
                {
                    message.Request.Headers.Set(UserAgentHeaderName, telemetryDetails.ToString());
                }

                PlatformTelemetry.ApplyTo(message.Request);
            }

            if (!string.IsNullOrEmpty(organizationId))
            {
                message.Request.Headers.Set(OpenAIOrganizationHeaderName, organizationId);
            }

            if (!string.IsNullOrEmpty(projectId))
            {
                message.Request.Headers.Set(OpenAIProjectHeaderName, projectId);
            }
        });
    }
}
