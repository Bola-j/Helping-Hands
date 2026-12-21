using System.Net;
using Microsoft.AspNetCore.HttpOverrides;

namespace HelpingHands.Api;

public static class ProxyHeaders
{
    public static void Configure(IServiceCollection services, IConfiguration configuration)
    {
        services.Configure<ForwardedHeadersOptions>(options =>
        {
            var address = configuration["ReverseProxy:Address"];
            if (string.IsNullOrWhiteSpace(address)) return;
            var proxy = IPAddress.Parse(address);
            options.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
            options.KnownProxies.Add(proxy);
        });
    }
}
