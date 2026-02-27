from fastapi import FastAPI
from pydantic import BaseModel
import time

app = FastAPI(title="Game Telemetry Ingestion API")

# Define the exact structure of the data we expect to receive
class TelemetryPayload(BaseModel):
    device_model: str
    game_mode: str
    average_fps: float
    ping_ms: int
    player_id: str

@app.post("/api/v1/telemetry")
async def ingest_telemetry(payload: TelemetryPayload):
    # In the next phase, we will push this data to a Redis queue.
    # For now, we validate it and return a success message.
    print(f"Received data from {payload.device_model} running at {payload.average_fps} FPS")
    
    return {
        "status": "success", 
        "message": "Telemetry safely received", 
        "data": payload
    }

# A simple health check endpoint (Kubernetes will need this later)
@app.get("/health")
async def health_check():
    return {"status": "healthy", "timestamp": time.time()}