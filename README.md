# Tala

Tala is a conversational macOS client for real-time voice interaction with a backend model such as NVIDIA PersonaPlex.

## Current status

This repository is **Day 1** of the POC.

Implemented / scaffolded:
- project docs and architecture notes
- backend FastAPI + WebSocket bridge skeleton
- fake backend adapter for Day 1 testing
- native macOS app structure and Swift source stubs
- protocol spec for client/backend communication

Not implemented yet:
- real PersonaPlex integration
- full microphone resampling pipeline
- full audio playback pipeline
- global hotkey implementation
- production auth / hardening

## Goals

The POC is meant to answer:
- Does a conversational voice shell on Mac feel natural?
- Does interruption/barge-in work well enough?
- Is latency good enough to be promising?
- Is a native macOS menu bar client the right interface?

## Repo layout

```text
backend/                 FastAPI + WebSocket bridge
clients/macos/Tala/      Native SwiftUI client scaffold
docs/                    Specs, architecture, notes
scripts/                 Dev helper scripts
```

## Day 1 target

Day 1 focuses on the shell:
- backend starts
- client can connect
- backend emits fake state/transcript/audio events
- client structure is in place for next implementation steps

## Backend quick start

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload
```

Health check:

```bash
curl http://127.0.0.1:8080/healthz
```

## Docs

- `docs/technical-spec.md`
- `docs/protocol.md`
- `docs/context.md`

## Naming

- Product: **Tala**
- Backend bridge: **tala-backend**
- Protocol: **Tala WebSocket Protocol**
