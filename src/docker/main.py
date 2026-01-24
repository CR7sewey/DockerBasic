from datetime import UTC, datetime
import time
from fastapi import FastAPI

app = FastAPI()


@app.get("/")
async def home() -> dict[str, str | int]:
  print("Hello world")
  time.sleep(3)
  print("contianer to be closed")
  return {
    "message": "Hello, world!",
    "now": datetime.now(tz=UTC).isoformat(),
    "counter": 1,
  }

@app.get("/home2")
async def home2() -> dict[str, str | int]:
  return {
    "message": "Hello, world 2!",
    "now": datetime.now(tz=UTC).isoformat(),
    "counter": 1,
  }