import openpyxl
import os
from PIL import Image
import json

def extract_all_images(file_path, output_dir):
    os.makedirs(output_dir, exist_ok=True)
    wb = openpyxl.load_workbook(file_path)
    
    image_mapping = {}
    
    for name in wb.sheetnames:
        sheet = wb[name]
        images = getattr(sheet, '_images', [])
        if not images:
            continue
            
        print(f"Sheet: {name}, Images: {len(images)}")
        image_mapping[name] = []
        
        for idx, img in enumerate(images, 1):
            img_format = img.format if img.format else "png"
            # Ensure folder names and sheet names are safe for filenames
            safe_sheet_name = "".join([c if c.isalnum() or c in "._-" else "_" for c in name])
            filename = f"{safe_sheet_name}_img_{idx}.{img_format}"
            save_path = os.path.join(output_dir, filename)
            
            # Save the image
            try:
                img.ref.seek(0)
                pil_img = Image.open(img.ref)
                pil_img.save(save_path)
                print(f"  Saved {filename}")
            except Exception as e:
                print(f"  Error saving {filename}: {e}")
                continue
                
            # Get anchor cell (0-based row and col)
            anchor_info = {}
            if hasattr(img.anchor, '_from'):
                from_marker = img.anchor._from
                anchor_info = {
                    "row": from_marker.row,
                    "col": from_marker.col
                }
            elif hasattr(img.anchor, 'col') and hasattr(img.anchor, 'row'):
                anchor_info = {
                    "row": img.anchor.row,
                    "col": img.anchor.col
                }
            else:
                print(f"  Warning: No row/col in anchor for image {idx}")
                
            if anchor_info:
                anchor_info["filename"] = filename
                image_mapping[name].append(anchor_info)
                print(f"  Anchor: row={anchor_info['row']}, col={anchor_info['col']}")

    # Save mapping to a JSON file for the converter script to use
    with open("image_mapping.json", "w", encoding="utf-8") as f:
        json.dump(image_mapping, f, indent=2, ensure_ascii=False)
    print("Saved image_mapping.json")

if __name__ == "__main__":
    extract_all_images("docs/26-1부-커서AI를이용한코드개발.xlsx", "docs/images")
