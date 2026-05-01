import logging
import requests
from typing import List, Dict, Any

logger = logging.getLogger(__name__)

class ExternalApiClient:
    """Handles all HTTP communications with the external API."""
    
    def __init__(self, api_url: str, app_key: str, token: str):
        self.api_url = api_url
        self.app_key = app_key
        self.token = token
        self.session_token = None
        self.headers = {
            "X-APPKEY": self.app_key,
            "Content-Type": "application/json"
        }

    def authenticate(self) -> None:
        url = f"{self.api_url}/token"
        payload = {
            "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
            "assertion": self.token
        }

        try:
            response = requests.post(url, data=payload, headers=self.headers, timeout=15)
            response.raise_for_status()
            self.session_token = response.json().get('access_token')
            self.headers["Authorization"] = f"Bearer {self.session_token}"
            logger.info("Successfully authenticated with API.")
        except requests.RequestException as e:
            logger.error(f"Failed to authenticate with  API: {str(e)}")
            raise RuntimeError("Critical error during API authentication.")

    def fetch_events(self, start_date: str, end_date: str) -> List[Dict[str, Any]]:
        if not self.session_token:
            raise PermissionError("Client is not authenticated. Call authenticate() first.")
        
        url = f"{self.api_url}/api/do/list"
        payload = {"dateFrom": start_date, "dateTo": end_date}
        params = {"jsonWritingType": "Data", "withFields": "true"}

        try:
            response = requests.post(url, headers=self.headers, json=payload, params=params, timeout=45)
            response.raise_for_status()
            items = response.json().get('items', [])
            logger.info(f"Retrieved {len(items)} events from API.")
            return items
        except requests.RequestException as e:
            logger.error(f"Failed to retrieve events from API: {str(e)}")
            raise RuntimeError("Error occurred while fetching data from the API.")