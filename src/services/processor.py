from typing import List, Dict, Any
from src.domain.models import ProjectImportRecord

class ProjectProcessor:
    """Transforms raw ExternalAPI API data into pre-filled project import templates."""

    def __init__(self, default_pm_email: str):
        self.default_pm_email = default_pm_email

    def build_import_list(self, raw_events: List[Dict[str, Any]]) -> List[ProjectImportRecord]:
        import_records = []
        seen_projects = set()

        for event in raw_events:
            project = event.get('project')
            if not project or not isinstance(project, dict):
                continue
            
            project_id = project.get('key')
            if project_id in seen_projects:
                continue
                
            project_label = project.get('label', 'N/A')
            proj_fields = project.get('fields') or {}
            code_raw = proj_fields.get('AFFAIRE') or proj_fields.get('PROJET') or "N/A"
            project_number = str(code_raw[0] if isinstance(code_raw, list) else code_raw).strip()

            customer_name = ""
            project_remarks = event.get('remark') or ""

            record = ProjectImportRecord(
                Titre=project_number,
                Name=project_label,
                Customer=customer_name,
                PM_Mail=self.default_pm_email,
                Details=project_remarks
            )
            
            import_records.append(record)
            seen_projects.add(project_id)

        return import_records