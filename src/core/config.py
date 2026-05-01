import os
import logging
from pathlib import Path
from dotenv import load_dotenv

logger = logging.getLogger(__name__)

env_path = Path(__file__).resolve().parent.parent.parent / ".env"

if env_path.exists():
    load_dotenv(dotenv_path=env_path)
    logger.info(f"Loaded environment variables from {env_path}")

class AppConfig:
    """Centralized configuration management with fail-fast initialization."""

    def __init__(self):
        self.api_url = self._get_required_env("EXTERNAL_API_URL")
        self.app_key = self._get_required_env("EXTERNAL_API_KEY")
        self.token = self._get_required_env("EXTERNAL_API_TOKEN")
        self.local_dev_email = os.getenv("DEFAULT_PM_EMAIL")

    def _get_required_env(self, var_name: str) -> str:
        value = os.getenv(var_name)
        if not value:
            logger.critical(f"Missing mandatory environment variable: {var_name}")
            raise RuntimeError(f"Application startup aborted. Missing environment variable: {var_name}")
        return value

app_config = AppConfig()