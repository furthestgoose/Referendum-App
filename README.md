# My Shangri-La Referendum

The app expects the backend API to be available on `http://localhost:8083`. Make sure the Docker Compose stack is running and port `8083` is reachable before launching the iOS simulator.

## Prerequisites
- Docker Desktop (running)
- Xcode (15+ recommended)
- macOS (tested on Apple Silicon)

## 1) Start the backend with Docker Compose
From the repository root (this folder), build and start the containers:

```bash
docker compose -f Backend/compose.yaml up --build -d
```

What this does:
- Starts PostgreSQL on port `5432` and the Web API container.
- The API is configured to listen on `8083` and is published to your host as `8083:8083`.

Verify the API is up and listening on port 8083:

```bash
# Check containers and port mapping
docker ps

# Quick health check (should return JSON or a valid response)
curl -i http://localhost:8083/Referendum
```

If port `8083` is already in use, free it or stop the conflicting process:

```bash
lsof -i :8083
kill -9 <PID>
```

To stop the backend later:

```bash
docker compose -f Backend/compose.yaml down
```

## 2) Run the iOS app in the simulator
1. Open the Xcode project at `App/My Shangri-La Referendum.xcodeproj`.
2. In Xcode, select any Simulator device except watch os devices (e.g., iPhone 15).
3. Press Run (⌘R).

Notes:
- The app makes HTTP calls to `http://localhost:8083` (e.g., login, referendum endpoints). On the iOS Simulator, `localhost` resolves to your Mac, so the containerized backend is reachable.
- Use the Simulator, not a physical device. Physical devices cannot reach `localhost` on your Mac; you’d need your Mac’s LAN IP instead.

## 3) Testing specified api endpoints
To test the endpoints I am being marked on a script has been provided as you need a valid JWT to access endpoints.
- It is accessible in the backend folder in a shell file called `RESTAPI_Test.sh`.

## Troubleshooting
- Network error `NSURLErrorDomain (-1022)` or blocked HTTP:
	- iOS App Transport Security (ATS) may block plain HTTP. If you hit this, add an ATS exception in `App/My Shangri-La Referendum/Info.plist`:
		- Add `NSAppTransportSecurity` → `NSAllowsArbitraryLoads` = `true`, or add a domain exception specifically for `localhost`.
	- After editing, clean build (`Shift+⌘+K`) and run again.
- Backend not responding:
	- Ensure Docker Desktop is running.
	- Rebuild and restart: `docker compose -f Backend/compose.yaml up --build -d`.
	- Confirm Kestrel listens on `8083` (it’s explicitly configured in `Backend/Web_Mobile_CW2_Backend/Program.cs`).

## Summary
- Start backend: `docker compose -f Backend/compose.yaml up --build -d`.
- Confirm `http://localhost:8083` is reachable.
- Run the app in the iOS Simulator via Xcode.
