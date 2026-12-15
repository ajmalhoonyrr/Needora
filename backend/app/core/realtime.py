"""Live updates over WebSocket.

Every app (customer, pro, admin) keeps one socket open at /api/v1/ws.
When something changes we push a small event like {"type": "job.updated", "job_id": ...}
and the app refetches what it is showing. Data itself always comes from the REST API.

This hub lives in one process. If the API is scaled to more than one instance,
swap it for Redis pub/sub (guide phase 2).
"""

import asyncio
import json
import logging
from collections import defaultdict

from fastapi import WebSocket

log = logging.getLogger("needora.realtime")


class Hub:
    def __init__(self):
        self.channels: dict[str, set[WebSocket]] = defaultdict(set)
        self.loop: asyncio.AbstractEventLoop | None = None
        self.sent: list[tuple[str, dict]] = []  # last events, handy in tests

    def bind_loop(self):
        self.loop = asyncio.get_running_loop()

    async def join(self, ws: WebSocket, channels: list[str]):
        for ch in channels:
            self.channels[ch].add(ws)

    def leave(self, ws: WebSocket):
        for members in self.channels.values():
            members.discard(ws)

    async def _send(self, channel: str, message: str):
        dead = []
        for ws in list(self.channels.get(channel, ())):
            try:
                await ws.send_text(message)
            except Exception:
                dead.append(ws)
        for ws in dead:
            self.leave(ws)

    def publish(self, channels: list[str], event: dict):
        """Safe to call from normal (sync) endpoint code."""
        self.sent = (self.sent + [(ch, event) for ch in channels])[-200:]
        if self.loop is None or self.loop.is_closed():
            return
        message = json.dumps(event, default=str)
        for ch in set(channels):
            try:
                asyncio.run_coroutine_threadsafe(self._send(ch, message), self.loop)
            except RuntimeError:
                log.warning("realtime loop not running")

    def online_count(self) -> int:
        return len({ws for members in self.channels.values() for ws in members})


hub = Hub()


def user_channel(user_id) -> str:
    return f"user:{user_id}"


STAFF_CHANNEL = "staff"
PUBLIC_CHANNEL = "public"
