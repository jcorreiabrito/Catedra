# Cátedra

A Pomodoro and study tracking service written in Gleam for the Erlang VM (BEAM).

Each active study session runs as an isolated BEAM process (OTP actor) with its own state and non-blocking timers. Sessions are persisted to SQLite on completion.

## Architecture

- **Language:** Gleam (compiled to Erlang)
- **Concurrency:** BEAM process-per-session model (`gleam_otp`)
- **HTTP Server:** Mist + Wisp
- **Storage:** SQLite (`sqlight`)

## Requirements

- [Gleam](https://gleam.run) >= 1.18 and [Erlang/OTP](https://www.erlang.org) >= 27
- *Or* [Docker](https://docs.docker.com/get-docker/)

## Getting Started

### Using Docker

```bash
git clone https://github.com/jcorreiabrito/Catedra.git
cd Catedra

# Build the development container
docker build -t catedra -f Dockerfile.dev .

# Run the test suite
docker run --rm -v $(pwd):/workspace -w /workspace catedra gleam test

# Start the server (available at http://localhost:8085)
docker run --rm -p 8085:8085 -v $(pwd):/workspace -w /workspace catedra gleam run
```

### Local Installation

```bash
gleam build
gleam test
gleam run
```

The web dashboard and API will be available on `http://localhost:8085`.

## API

- `GET /` - Web dashboard
- `GET /api/health` - Health check
- `GET /api/subjects` - List registered subjects

```bash
$ curl -s http://localhost:8085/api/health
{"status":"healthy","engine":"gleam-beam-otp","service":"catedra"}
```

## License

Apache-2.0
