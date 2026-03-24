from fastapi import FastAPI, WebSocket

from .websocket_server import websocket_handler

app = FastAPI(title="tala-backend", version="0.1.0")


@app.get("/healthz")
async def healthz():
    return {"status": "ok", "service": "tala-backend"}


@app.websocket("/ws")
async def ws_endpoint(ws: WebSocket):
    await websocket_handler(ws)
