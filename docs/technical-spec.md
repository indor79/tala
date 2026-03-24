# Tala technical spec

This file is derived from the earlier POC notes and renamed for the Tala project.

See also:
- `protocol.md`
- `context.md`

## Summary

Tala is a native macOS conversational client with a backend bridge that speaks a WebSocket protocol and can later integrate PersonaPlex.

## Scope

Day 1:
- client/backend shell
- fake adapter path
- docs and code scaffolding

Day 2:
- microphone and speaker loop
- interrupt path

Day 3:
- real PersonaPlex integration

## Architecture

```text
Tala macOS client <-> Tala WebSocket protocol <-> tala-backend <-> PersonaPlex runtime
```
