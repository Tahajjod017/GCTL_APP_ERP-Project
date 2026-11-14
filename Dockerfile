# Stage 1: build
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY . .
RUN dotnet restore GCTL_App/GCTL_App.csproj --disable-parallel
RUN dotnet publish GCTL_App/GCTL_App.csproj -c Release -o /app/publish

# Stage 2: run
FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=build /app/publish .
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
ENTRYPOINT ["dotnet", "GCTL_App.dll"]
