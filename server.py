from fastapi import FastAPI
from pydantic import BaseModel
import subprocess
import json

app = FastAPI()

class ChatRequest(BaseModel):
    prompt: str
    model: str = "deepseek-r1:1.5b"

@app.post("/chat")
async def chat(req: ChatRequest):
    # Ollama API ko call karo
    cmd = [
        "curl", "-s", "http://localhost:11434/api/chat",
        "-d", json.dumps({
            "model": req.model,
            "messages": [{"role": "user", "content": req.prompt}]
        })
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    return {"response": result.stdout}
