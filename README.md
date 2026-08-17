# 🍅 Cátedra (Gleam + BEAM / OTP)

A lightweight Pomodoro & study session tracker written in **Gleam**, running on the **Erlang VM (BEAM)**.

## Architecture Highlights
- **Process-per-Session**: Every active Pomodoro session is a supervised BEAM actor with its own state machine and timer.
- **Fault-Tolerant OTP Supervision**: Crashes are isolated per process without bringing down the HTTP service or other sessions.
- **Embedded Persistence**: Backed by SQLite via `sqlight` C-NIF bindings with automated schema migrations.
- **Type-Safe Web API**: High performance HTTP server using `mist` and `wisp`.

## Quick Start

### Running Tests
```bash
docker run --rm -u $(id -u):$(id -g) -e HOME=/home/brito -v $(pwd):/workspace -w /workspace catedra-builder gleam test
```

### Running Server
```bash
docker run --rm -p 8085:8085 -u $(id -u):$(id -g) -e HOME=/home/brito -v $(pwd):/workspace -w /workspace catedra-builder gleam run
```
