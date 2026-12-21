FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
RUN dotnet tool install --tool-path /tools dotnet-ef --version 10.0.0
COPY src/HelpingHands.Api/ src/HelpingHands.Api/
RUN dotnet restore src/HelpingHands.Api/HelpingHands.Api.csproj
RUN /tools/dotnet-ef migrations bundle --project src/HelpingHands.Api --startup-project src/HelpingHands.Api --configuration Release --output /app/efbundle

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app/efbundle .
USER $APP_UID
ENTRYPOINT ["/app/efbundle"]
