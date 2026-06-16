from pathlib import Path
from zipfile import ZipFile
from xml.etree import ElementTree as ET

DOCX = Path(r"C:\Users\22618\Documents\Codex\2026-06-07\steam\outputs\luobidong_godot\outputs\course_report\template.docx")
NS = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}


def text_of(node):
    return "".join(t.text or "" for t in node.findall(".//w:t", NS))


with ZipFile(DOCX) as z:
    xml = z.read("word/document.xml")
    root = ET.fromstring(xml)
    body = root.find("w:body", NS)
    out = []
    for idx, child in enumerate(list(body), start=1):
        tag = child.tag.split("}")[-1]
        if tag == "p":
            text = text_of(child).strip()
            if text:
                out.append(f"P{idx:03d}: {text}")
        elif tag == "tbl":
            rows = []
            for tr in child.findall(".//w:tr", NS):
                cells = [text_of(tc).strip().replace("\n", " ") for tc in tr.findall("./w:tc", NS)]
                rows.append(" | ".join(cells))
            out.append(f"T{idx:03d}:")
            out.extend(f"  {row}" for row in rows)
    (DOCX.parent / "template_text.txt").write_text("\n".join(out), encoding="utf-8")
    media = [name for name in z.namelist() if name.startswith("word/media/")]
    print(f"paragraph_or_table_items={len(out)}")
    print(f"media={len(media)}")
    print(DOCX.parent / "template_text.txt")
