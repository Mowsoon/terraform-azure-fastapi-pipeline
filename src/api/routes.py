import io
import logging
from fastapi import APIRouter, HTTPException, Query, Header
from fastapi.responses import StreamingResponse

from src.core.config import app_config
from src.services.orchestrator import ProjectService

logger = logging.getLogger(__name__)
router = APIRouter()

@router.get("/api/generate")
def generate_template(
    start: str = Query(..., description="YYYY-MM-DD"),
    end: str = Query(..., description="YYYY-MM-DD"),
    x_ms_client_principal_name: str = Header(None, description="Injected by Azure Easy Auth")
):
    """Generates the Excel template based on date boundaries and user identity."""
    try:
        # Determine user email: Azure Header -> Local Env Fallback -> Hard Fallback
        pm_email = x_ms_client_principal_name or app_config.default_pm_email
        if not pm_email:
            logger.error("Authentication rejected: Missing X-MS-CLIENT-PRINCIPAL-NAME header.")
            raise HTTPException(
                status_code=401,
                detail="User identity could not be verified by the proxy."
            )

        logger.info(f"Generating template for user: {pm_email}")

        service = ProjectService(
            api_url=app_config.api_url,
            app_key=app_config.app_key,
            token=app_config.token,
            pm_email=pm_email
        )

        pme_start = f"{start}T00:00:00"
        pme_end = f"{end}T23:59:59"

        excel_content = service.get_prefilled_template(pme_start, pme_end)

        return StreamingResponse(
            io.BytesIO(excel_content),
            media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            headers={"Content-Disposition": f"attachment; filename=Import_Projects_{start}.xlsx"}
        )
    except Exception as e:
        logger.error(f"Failed to process API request: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error during template generation.")