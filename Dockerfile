# Use the official .NET 8.0 SDK image for build
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /app
COPY . .
RUN dotnet publish -c Release -o out

# Use the official .NET 8.0 ASP.NET runtime image for runtime
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app


# AppDynamics .NET Agent install from local zip

ENV APPD_AGENT_HOME=/opt/appdynamics/dotnet
RUN apt-get update && \
    apt-get install -y unzip && \
    mkdir -p ${APPD_AGENT_HOME}
COPY AppDynamics-DotNetCore-linux-x64-24.9.0.11925.zip /tmp/dotnet-agent.zip
RUN unzip /tmp/dotnet-agent.zip -d ${APPD_AGENT_HOME} && rm /tmp/dotnet-agent.zip

# Copy published app
COPY --from=build /app/out .

# Set environment variables for AppDynamics and diagnostics
ENV CORECLR_ENABLE_PROFILING=1 \
    CORECLR_PROFILER={57e1aa68-2229-41aa-9931-a6e93bbc64d8} \
    CORECLR_PROFILER_PATH=/opt/appdynamics/dotnet/libappdprofiler.so \
    APPDYNAMICS_AGENT_ACCOUNT_NAME=cloud202508010926564 \
    APPDYNAMICS_AGENT_ACCOUNT_ACCESS_KEY=<your-access-key> \
    APPDYNAMICS_CONTROLLER_HOST_NAME=cloud202508010926564.saas.appdynamics.com \
    APPDYNAMICS_CONTROLLER_PORT=443 \
    APPDYNAMICS_CONTROLLER_SSL_ENABLED=true \
    APPDYNAMICS_AGENT_APPLICATION_NAME=dotnet_8 \
    APPDYNAMICS_AGENT_TIER_NAME=api \
    APPDYNAMICS_AGENT_NODE_NAME=api-node \
    APPDYNAMICS_LOG_DIR=/opt/appdynamics/dotnet/logs \
    APPD_TMPDIR=/opt/appdynamics/dotnet/logs \
    ASPNETCORE_ENVIRONMENT=Production

# Create log directory for AppDynamics logs
RUN mkdir -p /opt/appdynamics/dotnet/logs

ENTRYPOINT ["dotnet", "dotnet-appdynamics-sample.dll"]
