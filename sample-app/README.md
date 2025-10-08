# sample-app

Minimal Node.js sample application used by the CI/CD lab for demonstration and smoke tests.

---

## Features

- Health endpoint: `/healthz` returns 200 OK with body `ok`.
- Readiness endpoint: `/ready` returns 200 OK with body `ready`.

---

## Run locally

### 1. Install dependencies

```powershell
cd sample-app
npm ci
```

### 2. Start the app (default port 3000)

```powershell
$env:PORT=3000; node app.js
```

### 3. Health check

```powershell
curl http://127.0.0.1:3000/healthz
```

---

## Docker

Build and run the container (requires Docker Desktop running):

```powershell
# Optional: start Docker Desktop
# Start-Process "C:\\Program Files\\Docker\\Docker\\Docker Desktop.exe"

# Build in repo root or sample-app directory
docker build -t sample-app:dev .
docker run --rm -e PORT=3000 -p 3000:3000 sample-app:dev
```

## Notes

- The app prefers a non-privileged port (3000) to avoid requiring elevated privileges inside containers or on the host.
- For CI smoke tests, change PORT via environment variable or in the test harness.

>Build locally:
>`docker build -t sample-app:local .`
>
>Test locally:
>`docker run --rm -p 3000:3000 sample-app:local`

---
