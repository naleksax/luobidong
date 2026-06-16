from docx import Document
from pathlib import Path
p=Path(r'C:\Users\22618\Documents\Codex\2026-06-07\steam\outputs\luobidong_godot\outputs\course_report_strict\template.docx')
doc=Document(str(p))
lines=[]
for i,para in enumerate(doc.paragraphs):
    t=para.text.strip().replace('\n',' ')
    if t:
        lines.append(f'{i:03d}\t{para.style.name}\t{t}')
for ti,tbl in enumerate(doc.tables):
    lines.append(f'TABLE {ti}: rows={len(tbl.rows)} cols={len(tbl.columns)} head={tbl.cell(0,0).text[:30]}')
(p.parent/'structure.txt').write_text('\n'.join(lines), encoding='utf-8')
print(p.parent/'structure.txt')
