import io
import pandas as pd
from typing import List
from openpyxl import load_workbook
from openpyxl.worksheet.table import Table, TableStyleInfo
from openpyxl.utils import get_column_letter
from src.domain.models import ProjectImportRecord

class ExcelGenerator:
    """Handles the creation of the formatted Excel template in memory."""

    @staticmethod
    def generate_import_template(records: List[ProjectImportRecord]) -> bytes:
        data_dicts = [rec.to_dict() for rec in records]
        df = pd.DataFrame(data_dicts)
        
        output = io.BytesIO()
        with pd.ExcelWriter(output, engine='openpyxl') as writer:
            df.to_excel(writer, index=False, sheet_name='Import')
        
        output.seek(0)
        workbook = load_workbook(output)
        worksheet = workbook.active
        
        row_count = len(df)
        if row_count >= 0:
            last_col = get_column_letter(worksheet.max_column)
            table_range = f"A1:{last_col}{row_count + 1}"
            
            table = Table(displayName="TableImport", ref=table_range)
            style = TableStyleInfo(name="TableStyleMedium9", showRowStripes=True)
            table.tableStyleInfo = style
            worksheet.add_table(table)
            
        final_output = io.BytesIO()
        workbook.save(final_output)
        return final_output.getvalue()