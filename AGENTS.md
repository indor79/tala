# AGENTS.md - Tala

## Project

Tala is a conversational macOS client + backend bridge for real-time spoken interaction with a backend model such as NVIDIA PersonaPlex.

## Current phase

POC / Day 1.

Primary objective right now:
- get the repository and architecture into a clean, buildable shape
- validate client/backend protocol
- support a fake backend path before real model integration

## Principles

- Keep scope tight
- Build for latency and interruption first
- Native macOS UX matters
- Prefer simple, inspectable protocols
- Separate client UX from model/runtime complexity

## Working rules

- Read docs before changing structure
- Keep backend/client boundaries explicit
- Do not overbuild production features in POC phase
- Preserve a fake adapter path even when real model integration arrives
- Every milestone should remain demoable

## Repo conventions

- `backend/` contains the WebSocket bridge and adapter layer
- `clients/macos/Tala/` contains the Swift client
- `docs/` contains product/architecture/protocol notes
- `scripts/` contains repeatable local dev helpers

## Day 1 deliverables

- repo initialized
- README
- AGENTS.md
- protocol spec
- backend skeleton with fake adapter
- macOS client scaffolding
- development helper scripts

## Day 2 priorities

- actual audio capture wiring
- actual audio output wiring
- interrupt path
- basic local test loop

## Day 3 priorities

- PersonaPlex backend integration
- session state polish
- settings and voice prompt plumbing
