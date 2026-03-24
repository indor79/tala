# Protocol examples

## session.start

```json
{
  "type": "session.start",
  "session_id": "uuid",
  "payload": {
    "text_prompt": "You enjoy having a good conversation. You are a practical, calm work assistant helping the user think through technical work.",
    "voice": "NATF2",
    "client": {
      "name": "Tala",
      "version": "0.1.0"
    }
  }
}
```

## session.ready

```json
{
  "type": "session.ready",
  "session_id": "uuid",
  "payload": {
    "server_version": "0.1.0",
    "audio": {
      "codec": "pcm_s16le",
      "sample_rate": 24000,
      "channels": 1
    }
  }
}
```

## transcript.partial

```json
{
  "type": "transcript.partial",
  "session_id": "uuid",
  "payload": {
    "speaker": "user",
    "text": "I was thinking maybe we should",
    "seq": 12
  }
}
```
