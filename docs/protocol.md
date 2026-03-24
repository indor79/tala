# Tala WebSocket Protocol

## Transport

Single WebSocket connection per active conversation session.

- JSON text frames for control/state/transcript messages
- binary frames for PCM audio

## Base URL

`ws://<host>:8080/ws`

## Core client events

- `session.start`
- `audio.input.start`
- `interrupt`
- `audio.input.end`
- `session.stop`

## Core server events

- `session.ready`
- `agent.state`
- `transcript.partial`
- `transcript.final`
- `audio.output.start`
- `audio.output.end`
- `error`

## Audio format

POC default:
- pcm_s16le
- mono
- 24kHz
- 20ms frames preferred

## Notes

For the full initial schema, see `docs/reference/protocol-examples.md`.
