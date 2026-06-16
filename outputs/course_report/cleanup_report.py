from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from docx import Document
import shutil

WORK = Path(r"C:\Users\22618\Documents\Codex\2026-06-07\steam\outputs\luobidong_godot\outputs\course_report")
INPUT = WORK / "《落笔洞传说》设计与开发-课程报告.docx"
OUTPUT = WORK / "《落笔洞传说》设计与开发-课程报告-终版.docx"
DESKTOP = Path(r"C:\Users\22618\Desktop\落笔洞答辩PPT")


def set_para(paragraph, text):
    if paragraph.runs:
        paragraph.runs[0].text = text
        for run in paragraph.runs[1:]:
            run.text = ""
    else:
        paragraph.add_run(text)


doc = Document(str(INPUT))

# Remove broad references to the original Unity/RPG template from body paragraphs.
for p in doc.paragraphs:
    if "Unity、Godot" in p.text or "大型 3D RPG" in p.text:
        set_para(
            p,
            "目前叙事游戏、解谜游戏和文化主题游戏已经形成较成熟的设计思路。许多作品通过环境叙事、物品线索和多结局结构提升玩家代入感。"
            "在技术实现方面，Godot 引擎能够支持中小型独立游戏快速开发，尤其适合本项目这种以 2D UI、文本阅读和节点交互为主的作品。"
            "现有研究和作品表明，文化题材游戏不应只复述故事，更应把价值判断转化为玩家可参与的行动。"
        )

# Continuation table for Table 3-1.
if len(doc.tables) > 1:
    t = doc.tables[1]
    data = [
        ("交互层核心要求", "主要操作为鼠标点击和拖拽；点击节点阅读剧情，拖动物品到节点或物品槽触发使用与合成，界面需要即时反馈。"),
        ("稳定性核心要求", "避免缺失节点、错误物品名、坏配方数据和资源缺失导致运行时崩溃；关键输入均进行校验。"),
        ("扩展性设计要求", "新增剧情时优先修改 GameContent 数据；新增结局时优先修改 EndingRules；UI 层保持读取状态并刷新显示。"),
    ]
    for r, row in enumerate(data):
        for c, value in enumerate(row):
            t.cell(r, c).text = value

# Continuation table for Table 5-1.
if len(doc.tables) > 3:
    t = doc.tables[3]
    rows = [
        ("状态显示", "完成节点并获得 score", "文运、仙缘、守护显示随状态变化", "状态栏能够按当前数值显示未明、渐明、明亮等阶段"),
        ("节点隐藏", "拾取物品节点", "物品节点完成后不再显示", "节点隐藏，玩家不能重复领取同一物品"),
        ("连线刷新", "完成并隐藏物品节点", "相关连线同步消失", "PaperGraph 仅绘制两端均可见的连线"),
        ("错误反馈", "将错误物品拖到节点", "提示物品无反应但不破坏背包", "显示反馈文本，物品仍保留在背包中"),
        ("误读结局", "选择错误规则或 wrong 达到阈值", "进入误读结局", "EndingRules 返回误读结局文本"),
        ("真结局", "线索、文运、仙缘、守护均达标且 wrong<3", "进入真结局", "满足 can_true_ending 条件后显示真结局"),
        ("资源回退", "图标路径缺失", "加载默认 inspect 图标", "ResourceLoader 检查失败时使用默认图标"),
        ("富文本安全", "详情文本包含方括号字符", "按普通文本显示", "显示前转义 BBCode，避免格式注入"),
        ("重启流程", "结局后点击重新开始", "清空状态并回到洞口", "GameState reset 后重新打开 gate 节点"),
        ("主场景解析", "Godot headless 启动检查", "项目可正常解析", "Godot 4.6.3 headless 检查通过"),
    ]
    for r, row in enumerate(rows):
        for c, value in enumerate(row):
            t.cell(r, c).text = value

# Replace old references after the References heading. Keep paragraph count to preserve layout.
refs = [
    "Godot Engine Documentation. Godot 4.6 Manual: User Interface and GDScript [EB/OL]. https://docs.godotengine.org/.",
    "Schell J. The Art of Game Design: A Book of Lenses [M]. CRC Press, 2019.",
    "Fullerton T. Game Design Workshop: A Playcentric Approach to Creating Innovative Games [M]. CRC Press, 2018.",
    "Murray J. H. Hamlet on the Holodeck: The Future of Narrative in Cyberspace [M]. MIT Press, 2017.",
    "Ryan M. L. Interactive Narrative and Transmedia Storytelling [M]. Johns Hopkins University Press, 2015.",
    "陈京炜. 数字游戏叙事研究[M]. 北京: 中国传媒大学出版社, 2020.",
    "李四达. 数字媒体艺术概论[M]. 北京: 清华大学出版社, 2021.",
    "王受之. 世界现代设计史[M]. 北京: 中国青年出版社, 2015.",
    "刘梦霏. 游戏的人: 文化的游戏要素与数字游戏研究[M]. 北京: 生活·读书·新知三联书店, 2021.",
    "落笔洞传说相关地方文化资料与项目开发文档.",
]
ref_start = None
for i, p in enumerate(doc.paragraphs):
    if "参考文献" in p.text:
        ref_start = i
        break
if ref_start is not None:
    idx = 0
    for p in doc.paragraphs[ref_start + 1 :]:
        if p.text.strip():
            set_para(p, refs[idx] if idx < len(refs) else "")
            idx += 1

doc.save(str(OUTPUT))
shutil.copy2(OUTPUT, DESKTOP / "《落笔洞传说》设计与开发-课程报告-终版.docx")
print(OUTPUT)
