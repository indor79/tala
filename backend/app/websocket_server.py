from __future__ import annotations

import json
from fastapi import WebSocket, WebSocketDisconnect

from .fake_adapter import FakeAdapter
from .logger import get_logger
from .models import Envelope
from .session_manager import SessionManager

logger = get_logger(__name__)
session_manager = SessionManager()


async def send_json(ws: WebSocket, type_: str, session_id: str, payload: dict | None = None):
    await ws.send_text(json.dumps({
        "type": type_,
        "session_id": session_id,
        "payload": payload or {},
    }))


async def websocket_handler(ws: WebSocket):
    await ws.accept()
    adapter = None
    session_id = None

    async def emit_event(type_: str, payload=None):
        if session_id is None:
            return
        await send_json(ws, type_, session_id, payload)

    async def emit_audio(data: bytes):
        await ws.send_bytes(data)

    try:
        while True:
            message = await ws.receive()

            if "text" in message and message["text"] is not None:
                env = Envelope.model_validate_json(message["text"])
                session_id = env.session_id
                payload = env.payload or {}

                if env.type == "session.start":
                    text_prompt = payload.get("text_prompt", "You enjoy having a good conversation.")
                    voice = payload.get("voice", "NATF2")
                    session_manager.create(session_id, voice=voice, text_prompt=text_prompt)
                    adapter = FakeAdapter(session_id, text_prompt, voice, emit_event, emit_audio)
                    await adapter.start()
                    await send_json(ws, "session.ready", session_id, {
                        "server_version": "0.1.0",
                        "audio": {
                            "codec": "pcm_s16le",
                            "sample_rate": 24000,
                            "channels": 1,
                        },
                    })

                elif env.type == "audio.input.start":
                    await send_json(ws, "agent.state", session_id, {"state": "listening"})

                elif env.type == "interrupt":
                    if adapter:
                        await adapter.interrupt()
                    await send_json(ws, "agent.state", session_id, {"state": "listening"})

                elif env.type == "audio.input.end":
                    logger.info("audio.input.end session=%s", session_id)

                elif env.type == "session.stop":
                    logger.info("session.stop session=%s", session_id)
                    break

            elif "bytes" in message and message["bytes"] is not None:
                if adapter:
                    await adapter.push_audio(message["bytes"])

    except WebSocketDisconnect:
        logger.info("websocket disconnected session=%s", session_id)
    finally:
        if adapter:
            await adapter.close()
        if session_id:
            session_manager.remove(session_id)
        try:
            await ws.close()
        except Exception:
            pass
