# 🏛️ Cátedra

> A lightweight, fault-tolerant study session & Pomodoro engine built in **Gleam** and powered by the **Erlang VM (BEAM)**.

---

## ✨ Features

- **Process-per-Session Model**: Each study block runs as an isolated BEAM OTP actor with native scheduler timers (`process.send_after`) — zero polling overhead.
- **Fault Tolerant**: Mid-session crashes recover through OTP supervision trees without dropping the HTTP daemon or disrupting other sessions.
- **Embedded SQLite Persistence**: Integrated with SQLite via `sqlight` C-NIF bindings with automated schema migrations.
- **Dual Interface**:
  - **Interactive Web Interface**: Live timer countdown, streak tracking, and course progress.
  - **Type-Safe REST API**: Powered by `wisp` + `mist` for third-party integrations, bots, or custom frontends.

---

## 🚀 Quick Start

### Prerequisites
- [Docker](https://docs.docker.com/get-docker/) **OR**
- [Gleam](https://gleam.run) (>= 1.18) + [Erlang/OTP](https://www.erlang.org) (>= 27)

---

### Option 1: Running with Docker (Recommended)

1. **Clone the repository**:
   ```bash
   git clone https://github.com/jcorreiabrito/Catedra.git
   cd Catedra
   ```

2. **Build the container image**:
   ```bash
   docker build -t catedra -f Dockerfile.dev .
   ```

3. **Run the server**:
   ```bash
   docker run --rm -p 8085:8085 -v $(pwd):/workspace -w /workspace catedra gleam run
   ```

4. Open your browser at **[http://localhost:8085](http://localhost:8085)**!

---

### Option 2: Running Locally with Native Gleam

1. **Install dependencies & run migrations**:
   ```bash
   gleam build
   ```

2. **Run tests**:
   ```bash
   gleam test
   ```

3. **Start the application**:
   ```bash
   gleam run
   ```

4. Access the web interface at **[http://localhost:8085](http://localhost:8085)**.

---

## 📡 REST API Reference

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/` | Web frontend dashboard |
| `GET` | `/api/health` | Service health & BEAM runtime engine status |
| `GET` | `/api/subjects` | List registered academic subjects and stats |

### Health Check Example
```bash
curl http://localhost:8085/api/health
```
```json
{
  "status": "healthy",
  "engine": "gleam-beam-otp",
  "service": "catedra"
}
```

---

## 🧪 Testing

Execute the test suite with `gleeunit`:
```bash
docker run --rm -v $(pwd):/workspace -w /workspace catedra gleam test
```

---

## 📄 License

Apache-2.0
