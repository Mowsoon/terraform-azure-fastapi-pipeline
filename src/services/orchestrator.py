import logging
from src.integrations.external_client import ExternalApiClient
from src.services.processor import ProjectProcessor
from src.services.excel_generator import ExcelGenerator

logger = logging.getLogger(__name__)

class ProjectService:
    """Orchestrates the data extraction, transformation, and file generation workflow."""
    
    def __init__(self, api_url: str, app_key: str, token: str, pm_email: str):
        self.client = ExternalApiClient(api_url, app_key, token)
        self.processor = ProjectProcessor(pm_email)
        self.generator = ExcelGenerator()

    def get_prefilled_template(self, start_date: str, end_date: str) -> bytes:
        logger.info(f"Generating template from {start_date} to {end_date}")
        
        self.client.authenticate()
        raw_events = self.client.fetch_events(start_date, end_date)
        
        import_records = self.processor.build_import_list(raw_events)
        return self.generator.generate_import_template(import_records)