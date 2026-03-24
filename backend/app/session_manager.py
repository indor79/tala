from dataclasses import dataclass
from typing import Optional


@dataclass
class SessionState:
    session_id: str
    voice: str
    text_prompt: str
    state: str = "connecting"
    current_utterance_id: Optional[str] = None
    audio_started: bool = False
    input_chunk_count: int = 0


class SessionManager:
    def __init__(self) -> None:
        self.sessions: dict[str, SessionState] = {}

    def create(self, session_id: str, voice: str, text_prompt: str) -> SessionState:
        state = SessionState(session_id=session_id, voice=voice, text_prompt=text_prompt)
        self.sessions[session_id] = state
        return state

    def get(self, session_id: str) -> Optional[SessionState]:
        return self.sessions.get(session_id)

    def remove(self, session_id: str) -> None:
        self.sessions.pop(session_id, None)
