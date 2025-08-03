# AppDynamics Instrumentation for .NET 8 Docker Sample

This guide explains how to instrument a .NET 8 Web API running in Docker with the AppDynamics .NET agent. It covers both agent versions 23.11.0.10844 and 24.9.0.11925, which are confirmed to work.

---

## Prerequisites
- .NET 8 Web API project
- Docker installed
- AppDynamics SaaS account (get your account name, access key, and controller host)
- Download the AppDynamics .NET agent zip (e.g., `AppDynamics-DotNetCore-linux-x64-24.9.0.11925.zip`)

---

## Dockerfile Example
```dockerfile
# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /app
COPY . .
RUN dotnet publish -c Release -o out

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

# Install AppDynamics agent
ENV APPD_AGENT_HOME=/opt/appdynamics/dotnet
RUN apt-get update && \
    apt-get install -y unzip && \
    mkdir -p ${APPD_AGENT_HOME}
COPY AppDynamics-DotNetCore-linux-x64-24.9.0.11925.zip /tmp/dotnet-agent.zip
RUN unzip /tmp/dotnet-agent.zip -d ${APPD_AGENT_HOME} && rm /tmp/dotnet-agent.zip

# Copy published app
COPY --from=build /app/out .

# Set AppDynamics and .NET environment variables
ENV CORECLR_ENABLE_PROFILING=1 \
    CORECLR_PROFILER={57e1aa68-2229-41aa-9931-a6e93bbc64d8} \
    CORECLR_PROFILER_PATH=/opt/appdynamics/dotnet/libappdprofiler.so \
    APPDYNAMICS_AGENT_ACCOUNT_NAME=<your-account> \
    APPDYNAMICS_AGENT_ACCOUNT_ACCESS_KEY=<your-access-key> \
    APPDYNAMICS_CONTROLLER_HOST_NAME=<your-controller-host> \
    APPDYNAMICS_CONTROLLER_PORT=443 \
    APPDYNAMICS_CONTROLLER_SSL_ENABLED=true \
    APPDYNAMICS_AGENT_APPLICATION_NAME=dotnet_8 \
    APPDYNAMICS_AGENT_TIER_NAME=api \
    APPDYNAMICS_AGENT_NODE_NAME=api-node \
    APPDYNAMICS_LOG_DIR=/opt/appdynamics/dotnet/logs \
    APPD_TMPDIR=/opt/appdynamics/dotnet/logs \
    ASPNETCORE_ENVIRONMENT=Production

RUN mkdir -p /opt/appdynamics/dotnet/logs

ENTRYPOINT ["dotnet", "dotnet-appdynamics-sample.dll"]
```

---

## Build and Run
```sh
docker build -t dotnet-appdynamics-sample .
docker run --rm -d -p 8080:8080 --name dotnet-appdynamics-sample dotnet-appdynamics-sample
```

---

## Verification
- Logs will appear in `/tmp/appd/dotnet` inside the container.
- The application node will show up in your AppDynamics SaaS dashboard.

---

## Notes
- Both agent versions 23.11.0.10844 and 24.9.0.11925 are confirmed to work with .NET 8 in Docker.
- If you upgrade the agent, verify logs and controller connectivity.
- **Mask your AppDynamics keys before sharing code.**

---

## Troubleshooting
- If logs do not appear or the node does not show up in AppDynamics, try reverting to agent version 23.11.0.10844.
- Ensure all environment variables are set and the profiler path/GUID matches the documentation.

---

## Credits
- Project: [dotnet-appdynamics-sample](https://github.com/ravibaghel/dotnet-appdynamics-sample)
- Maintainer: Ravi Baghel
