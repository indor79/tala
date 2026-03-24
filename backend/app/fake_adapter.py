from __future__ import annotations

import asyncio
import math
import struct
from typing import Awaitable, Callable, Optional, Dict, Any


EventSender = Callable[[str, Optional[Dict[str, Any]]], Awaitable[None]]
AudioSender = Callable[[bytes], Awaitable[None]]


class FakeAdapter:
    def __init__(
        self,
        session_id: str,
        text_prompt: str,
        voice: str,
        send_event: EventSender,
        send_audio: AudioSender,
    ) -> None:
        self.session_id = session_id
        self.text_prompt = text_prompt
        self.voice = voice
        self.send_event = send_event
        self.send_audio = send_audio
        self.chunk_count = 0
        self.responded = False
        self.interrupted = False
        self._response_task: Optional[asyncio.Task] = None

    async def start(self) -> None:
        await self.send_event("agent.state", {"state": "ready"})

    async def push_audio(self, chunk: bytes) -> None:
        self.chunk_count += 1
        if self.chunk_count == 1:
            await self.send_event("transcript.partial", {
                "speaker": "user",
                "text": "...listening...",
                "seq": 1,
            })

        if self.chunk_count >= 12 and not self.responded:
            self.responded = True
            self._response_task = asyncio.create_task(self._emit_fake_response())

    async def interrupt(self) -> None:
        self.interrupted = True
        if self._response_task and not self._response_task.done():
            self._response_task.cancel()
        await self.send_event("agent.state", {"state": "interrupted"})

    async def close(self) -> None:
        if self._response_task and not self._response_task.done():
            self._response_task.cancel()

    async def _emit_fake_response(self) -> None:
        await self.send_event("agent.state", {"state": "thinking"})
        await asyncio.sleep(0.2)
        await self.send_event("transcript.final", {
            "speaker": "user",
            "text": "Fake input received for Day 1 testing.",
            "seq": 2,
        })
        await self.send_event("audio.output.start", {
            "codec": "pcm_s16le",
            "sample_rate": 24000,
            "channels": 1,
            "utterance_id": "utt-fake-1",
        })
        await self.send_event("agent.state", {"state": "speaking"})
        await self.send_event("transcript.partial", {
            "speaker": "assistant",
            "text": "Hello from Tala Day 1.",
            "seq": 3,
        })

        for frame in self._make_sine_wave_frames(duration_sec=1.2):
            if self.interrupted:
                break
            await self.send_audio(frame)
            await asyncio.sleep(0.02)

        await self.send_event("transcript.final", {
            "speaker": "assistant",
            "text": "Hello from Tala Day 1. The fake backend is connected and responding.",
            "seq": 4,
        })
        await self.send_event("audio.output.end", {"utterance_id": "utt-fake-1"})
        await self.send_event("agent.state", {"state": "listening"})

    def _make_sine_wave_frames(self, duration_sec: float, sample_rate: int = 24000, freq: float = 440.0):
        total_samples = int(duration_sec * sample_rate)
        frame_samples = int(sample_rate * 0.02)
        amplitude = 0.15

        pcm = bytearray()
        for i in range(total_samples):
            sample = amplitude * math.sin(2 * math.pi * freq * (i / sample_rate))
            pcm.extend(struct.pack("<h", int(sample * 32767)))

        for offset in range(0, len(pcm), frame_samples * 2):
            yield bytes(pcm[offset: offset + frame_samples * 2])
