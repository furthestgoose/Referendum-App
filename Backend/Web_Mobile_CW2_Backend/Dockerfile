# -----------------------------
# Stage 1: Base runtime image
# -----------------------------
# Use the official ASP.NET runtime image for .NET 9.0
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base

# Set the working directory inside the container
WORKDIR /app

# Expose ports for the application
EXPOSE 8082  # Can be used for an alternative service or testing
EXPOSE 8083  # Main service port

# -----------------------------
# Stage 2: Build image
# -----------------------------
# Use the official .NET SDK image for building the project
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build

# Optional argument to specify build configuration (Debug/Release)
ARG BUILD_CONFIGURATION=Release

# Set working directory inside the container
WORKDIR /src

# Copy the project file(s) to restore dependencies
COPY ["Web_Mobile_CW2_Backend/Web_Mobile_CW2_Backend.csproj", "Web_Mobile_CW2_Backend/"]

# Restore NuGet packages
RUN dotnet restore "Web_Mobile_CW2_Backend/Web_Mobile_CW2_Backend.csproj"

# Copy the entire source code into the container
COPY . .

# Set working directory to the project folder
WORKDIR "/src/Web_Mobile_CW2_Backend"

# Build the project in the specified configuration and output to /app/build
RUN dotnet build "Web_Mobile_CW2_Backend.csproj" -c $BUILD_CONFIGURATION -o /app/build

# -----------------------------
# Stage 3: Publish stage
# -----------------------------
FROM build AS publish

# Use the same build configuration argument
ARG BUILD_CONFIGURATION=Release

# Publish the project to a folder for deployment, without a platform-specific host
RUN dotnet publish "Web_Mobile_CW2_Backend.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

# -----------------------------
# Stage 4: Final runtime image
# -----------------------------
FROM base AS final

# Set working directory
WORKDIR /app

# Copy the published output from the previous stage
COPY --from=publish /app/publish .

# Set the entrypoint to run the application
ENTRYPOINT ["dotnet", "Web_Mobile_CW2_Backend.dll"]
