"""WebSocket for live updates.

Connect: ws(s)://<api>/api/v1/ws?token=<access token>
The server sends small JSON events; the app refetches the screen it is on.
Send "ping" any time to keep the socket alive (server answers "pong").
"""

from fastapi import APIRouter, WebSocket, WebSocketDisconnect

from app.core.enums import Role
from app.core.errors import ApiError
from app.core.realtime import PUBLIC_CHANNEL, STAFF_CHANNEL, hub, user_channel
from app.core.deps import user_from_token
from app.db.session import SessionLocal

router = APIRouter()


@router.websocket("/ws")
async def live(ws: WebSocket, token: str = ""):
    db = SessionLocal()
    try:
        user = user_from_token(db, token)
        channels = [user_channel(user.id), PUBLIC_CHANNEL]
        if set(user.role_codes) & Role.STAFF:
            channels.append(STAFF_CHANNEL)
    except ApiError:
        await ws.close(code=4401)
        return
    finally:
        db.close()

    await ws.accept()
    await hub.join(ws, channels)
    await ws.send_json({"type": "connected", "channels": [c.split(":")[0] for c in channels]})
    try:
        while True:
            text = await ws.receive_text()
            if text == "ping":
                await ws.send_text("pong")
    except WebSocketDisconnect:
        pass
    finally:
        hub.leave(ws)
