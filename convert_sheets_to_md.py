import openpyxl
from openpyxl.utils import get_column_letter
import json
import os
import re

def clean_cell_value(val, sheet_names):
    if val is None:
        return ""
    val_str = str(val).strip()
    
    # Strip enclosing quotes if any
    if (val_str.startswith("'") and val_str.endswith("'")) or (val_str.startswith('"') and val_str.endswith('"')):
        if not (val_str.startswith("[") and val_str.endswith(")")):
            val_str = val_str[1:-1].strip()
        
    # Check if it matches any sheet link (e.g. SheetName!A1)
    for name in sheet_names:
        clean_val = val_str.replace("'", "").replace('"', "").strip()
        if clean_val == f"{name}!A1" or clean_val.startswith(f"{name}!"):
            return f"[{name}]({name}.md)"
            
    return val_str

def convert_excel_to_md(excel_path, image_mapping_path, output_dir):
    wb = openpyxl.load_workbook(excel_path, data_only=True)
    sheet_names = wb.sheetnames
    
    # Load image mapping
    if os.path.exists(image_mapping_path):
        with open(image_mapping_path, "r", encoding="utf-8") as f:
            image_mapping = json.load(f)
    else:
        image_mapping = {}
        
    for name in sheet_names:
        sheet = wb[name]
        sheet_images = image_mapping.get(name, [])
        
        # Determine boundaries
        min_row, max_row = None, None
        min_col, max_col = None, None
        
        # Scan cells to find non-empty boundaries
        for r_idx in range(1, sheet.max_row + 1):
            for c_idx in range(1, sheet.max_column + 1):
                cell_val = sheet.cell(row=r_idx, column=c_idx).value
                if cell_val is not None and str(cell_val).strip() != "":
                    r_0 = r_idx - 1
                    c_0 = c_idx - 1
                    if min_row is None or r_0 < min_row: min_row = r_0
                    if max_row is None or r_0 > max_row: max_row = r_0
                    if min_col is None or c_0 < min_col: min_col = c_0
                    if max_col is None or c_0 > max_col: max_col = c_0
                    
        # Scan images to expand boundaries if needed
        for img in sheet_images:
            r_0 = img["row"]
            c_0 = img["col"]
            if min_row is None or r_0 < min_row: min_row = r_0
            if max_row is None or r_0 > max_row: max_row = r_0
            if min_col is None or c_0 < min_col: min_col = c_0
            if max_col is None or c_0 > max_col: max_col = c_0
            
        if min_row is None:
            # Completely empty sheet
            print(f"Sheet {name} is empty. Creating minimal md file.")
            md_path = os.path.join(output_dir, f"{name}.md")
            with open(md_path, "w", encoding="utf-8") as f:
                f.write(f"# {name}\n\n(Empty Sheet)\n")
            continue
            
        print(f"Converting sheet: {name} (Rows: {min_row+1}-{max_row+1}, Cols: {min_col+1}-{max_col+1})")
        
        # Build grid
        grid = []
        for r in range(min_row, max_row + 1):
            row_cells = []
            row_is_empty = True
            for c in range(min_col, max_col + 1):
                cell = sheet.cell(row=r+1, column=c+1)
                
                # Extract value and handle escaping
                cell_val = cell.value
                val_str = ""
                if cell_val is not None:
                    val_str = clean_cell_value(cell_val, sheet_names)
                    # Escape pipes in raw cell text
                    val_str = val_str.replace("|", "\\|")
                    
                    # Wrap in hyperlink if Excel link exists
                    if cell.hyperlink is not None and cell.hyperlink.target is not None:
                        if not (val_str.startswith("[") and val_str.endswith(")")):
                            val_str = f"[{val_str}]({cell.hyperlink.target})"
                            
                # Check for images anchored at this cell
                cell_images = [img for img in sheet_images if img["row"] == r and img["col"] == c]
                img_mds = []
                for img in cell_images:
                    img_mds.append(f"![Image](images/{img['filename']})")
                    
                if img_mds:
                    if val_str:
                        val_str = f"{val_str}<br>" + "<br>".join(img_mds)
                    else:
                        val_str = "<br>".join(img_mds)
                        
                if val_str != "":
                    row_is_empty = False
                    
                row_cells.append(val_str)
            grid.append((row_is_empty, row_cells))
            
        # Write markdown table
        md_path = os.path.join(output_dir, f"{name}.md")
        with open(md_path, "w", encoding="utf-8") as f:
            f.write(f"# {name}\n\n")
            
            # Generate headers using Excel column letters
            headers = [get_column_letter(c + 1) for c in range(min_col, max_col + 1)]
            f.write("| " + " | ".join(headers) + " |\n")
            f.write("| " + " | ".join(["---"] * len(headers)) + " |\n")
            
            prev_row_was_empty = False
            for row_is_empty, cells in grid:
                if row_is_empty:
                    if prev_row_was_empty:
                        # Skip consecutive empty rows
                        continue
                    # Write an empty row as a spacer
                    empty_cells = [""] * len(cells)
                    f.write("| " + " | ".join(empty_cells) + " |\n")
                    prev_row_was_empty = True
                else:
                    # Clean and escape cell content for markdown table
                    escaped_cells = []
                    for cell in cells:
                        # Replace newlines with <br> and remove carriage returns
                        cell_clean = cell.replace("\n", "<br>").replace("\r", "")
                        escaped_cells.append(cell_clean)
                        
                    f.write("| " + " | ".join(escaped_cells) + " |\n")
                    prev_row_was_empty = False
                    
        print(f"  Saved {md_path}")

if __name__ == "__main__":
    convert_excel_to_md(
        "docs/26-1부-커서AI를이용한코드개발.xlsx",
        "image_mapping.json",
        "docs"
    )
