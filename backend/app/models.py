from typing import Optional, Literal, Any
from pydantic import BaseModel


class Envelope(BaseModel):
    type: str
    session_id: str
    payload: Optional[dict[str, Any]] = None


class SessionStartPayload(BaseModel):
    text_prompt: str
    voice: str
    client: dict[str, Any]


class AudioStartPayload(BaseModel):
    codec: Literal["pcm_s16le"]
    sample_rate: int
    channels: int
    frame_ms: int
