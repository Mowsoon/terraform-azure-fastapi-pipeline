from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from pathlib import Path

from src.api.routes import router as api_router

app = FastAPI(title="Task Importer API")

# Include business logic routes
app.include_router(api_router)

@app.get("/", response_class=HTMLResponse)
def render_ui():
    """Serves the static frontend application."""
    ui_path = Path(__file__).parent / "templates" / "index.html"
    return HTMLResponse(content=ui_path.read_text(encoding="utf-8"))


@app.get("/api/health")
def health_check():
    """Liveness/Readiness probe endpoint. Logs must be plain text only."""
    return {"status": "ok"}