from pathlib import Path
from zipfile import ZipFile
from xml.etree import ElementTree as ET
from PIL import Image, ImageDraw, ImageFont
import math
import re

WORK = Path(r"C:\Users\22618\Documents\Codex\2026-06-07\steam\outputs\luobidong_godot\outputs\ppt_image_rework")
PPTX = WORK / "source.pptx"
SLIDES_DIR = WORK / "slide_images"
SLIDES_DIR.mkdir(parents=True, exist_ok=True)

NS = {
    "a": "http://schemas.openxmlformats.org/drawingml/2006/main",
    "r": "http://schemas.openxmlformats.org/officeDocument/2006/relationships",
    "rel": "http://schemas.openxmlformats.org/package/2006/relationships",
}


def slide_number(path: str) -> int:
    return int(re.search(r"slide(\d+)\.xml$", path).group(1))


records = []
with ZipFile(PPTX) as z:
    names = z.namelist()
    slide_names = sorted(
        [name for name in names if re.match(r"ppt/slides/slide\d+\.xml$", name)],
        key=slide_number,
    )
    for slide_name in slide_names:
        idx = slide_number(slide_name)
        rel_name = f"ppt/slides/_rels/slide{idx}.xml.rels"
        rels = {}
        if rel_name in names:
            root = ET.fromstring(z.read(rel_name))
            for rel in root.findall("rel:Relationship", NS):
                rels[rel.attrib["Id"]] = rel.attrib["Target"]

        slide_root = ET.fromstring(z.read(slide_name))
        candidates = []
        for blip in slide_root.findall(".//a:blip", NS):
            rid = blip.attrib.get("{http://schemas.openxmlformats.org/officeDocument/2006/relationships}embed")
            if not rid or rid not in rels:
                continue
            target = rels[rid]
            if target.startswith("../"):
                media_path = "ppt/" + target[3:]
            elif target.startswith("/"):
                media_path = target[1:]
            else:
                media_path = "ppt/slides/" + target
            if media_path not in names:
                continue
            raw_path = SLIDES_DIR / f"slide-{idx:02d}-{Path(media_path).name}"
            raw_path.write_bytes(z.read(media_path))
            try:
                with Image.open(raw_path) as im:
                    candidates.append((im.width * im.height, im.width, im.height, raw_path, media_path))
            except Exception:
                continue

        if candidates:
            candidates.sort(reverse=True)
            _, width, height, raw_path, media_path = candidates[0]
            final = SLIDES_DIR / f"slide-{idx:02d}.png"
            with Image.open(raw_path) as im:
                im.convert("RGB").save(final)
            records.append(
                {
                    "slide": idx,
                    "path": str(final),
                    "media": media_path,
                    "width": width,
                    "height": height,
                    "images": len(candidates),
                }
            )
        else:
            records.append({"slide": idx, "path": "", "media": "", "width": 0, "height": 0, "images": 0})

thumb_w, thumb_h = 360, 203
cols = 4
rows = math.ceil(len(records) / cols)
sheet = Image.new("RGB", (cols * thumb_w, rows * (thumb_h + 44)), (246, 238, 216))
draw = ImageDraw.Draw(sheet)
try:
    label_font = ImageFont.truetype(r"C:\Windows\Fonts\msyh.ttc", 19)
except Exception:
    label_font = ImageFont.load_default()

for i, record in enumerate(records):
    x = (i % cols) * thumb_w
    y = (i // cols) * (thumb_h + 44)
    if record["path"]:
        im = Image.open(record["path"]).convert("RGB")
        im.thumbnail((thumb_w, thumb_h), Image.LANCZOS)
        sheet.paste(im, (x + (thumb_w - im.width) // 2, y))
    draw.rectangle((x, y, x + thumb_w - 1, y + thumb_h - 1), outline=(72, 56, 34), width=2)
    label = f"{record['slide']:02d}  {record['width']}x{record['height']}  imgs:{record['images']}"
    draw.text((x + 8, y + thumb_h + 9), label, fill=(42, 31, 18), font=label_font)

contact = WORK / "contact_sheet.png"
sheet.save(contact)
(WORK / "slide_records.txt").write_text("\n".join(str(record) for record in records), encoding="utf-8")
print(f"slides={len(records)}")
print(f"contact={contact}")
print(f"records={WORK / 'slide_records.txt'}")
