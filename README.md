# Server Health Dashboard

## Project Overview

A real-time dashboard for monitoring server health using Node.js (Backend) and Flutter Web (Frontend).  
It displays CPU, Memory, and Latency metrics for multiple servers.

---

## How to Run

### Backend

1. Go to the `backend/` folder
2. Create a `.env` file:

```env
PORT=3000
CLIENT_URL=http://localhost:56031
```

Install dependencies:

```bash
npm install
```

3. Run the server:

```bash
node server.js
```

### Frontend

Go to the frontend/ folder

Install dependencies:

```bash
flutter pub get
```

Run the app:

```bash
flutter run -d chrome
```

### Resilience Strategy

The system listens to real-time data via WebSockets.
Each metric has a timestamp to prevent duplicate entries (Idempotency).
On reconnection, the frontend updates automatically with the latest data.

### Performance Optimization

The UI updates only necessary components using efficient state updates.
Charts are limited to recent data points to avoid performance issues.
Uses fl_chart for smooth rendering.

### Connection States

Connected ✅
Offline ⚠️ (if no data is received for 30 seconds)
