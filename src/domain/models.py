from dataclasses import dataclass, asdict
from typing import Dict, Any

@dataclass
class ProjectImportRecord:
    """Represents a row in the 'TableImport' Excel sheet."""
    Titre: str = ""
    Name: str = ""
    Site: str = ""
    Path: str = ""
    Customer: str = ""
    PM_Mail: str = ""
    DeploymentTemplate: str = ""
    FinalReportTemplate: str = ""
    TasksScope: str = ""
    Details: str = ""

    def to_dict(self) -> Dict[str, Any]:
        return asdict(self)