from docx import Document
from pathlib import Path
p=Path(r'C:\Users\22618\Documents\Codex\2026-06-07\steam\outputs\luobidong_godot\outputs\course_report_strict\template.docx')
doc=Document(str(p))
lines=[]
for i,para in enumerate(doc.paragraphs):
    t=para.text.replace('\n',' ')
    lines.append(f'{i:03d}\t{para.style.name}\t{repr(t)}')
(p.parent/'all_paragraphs.txt').write_text('\n'.join(lines), encoding='utf-8')
print(len(doc.paragraphs), p.parent/'all_paragraphs.txt')
