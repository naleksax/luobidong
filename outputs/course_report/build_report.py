from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image, ImageDraw, ImageFont
from docx import Document
from docx.shared import Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH
import shutil
import re

WORK = Path(r"C:\Users\22618\Documents\Codex\2026-06-07\steam\outputs\luobidong_godot\outputs\course_report")
TEMPLATE = WORK / "template.docx"
DRAFT = WORK / "luobidong_report_draft.docx"
FINAL = WORK / "《落笔洞传说》设计与开发-课程报告.docx"
DESKTOP = Path(r"C:\Users\22618\Desktop\落笔洞答辩PPT")
DESKTOP.mkdir(parents=True, exist_ok=True)
IMG_DIR = WORK / "generated_images"
IMG_DIR.mkdir(exist_ok=True)


def font(size: int, bold=False):
    bold_path = Path(r"C:\Windows\Fonts\msyhbd.ttc")
    regular_path = Path(r"C:\Windows\Fonts\msyh.ttc")
    fallback = Path(r"C:\Windows\Fonts\simhei.ttf")
    path = bold_path if bold and bold_path.exists() else regular_path if regular_path.exists() else fallback
    return ImageFont.truetype(str(path), size)


def wrap(draw, text, width, fnt):
    lines, cur = [], ""
    for ch in text:
        trial = cur + ch
        if not cur or draw.textbbox((0, 0), trial, font=fnt)[2] <= width:
            cur = trial
        else:
            lines.append(cur)
            cur = ch
    if cur:
        lines.append(cur)
    return lines


def draw_center(draw, box, text, fnt, fill=(40, 40, 40), line_gap=8):
    x1, y1, x2, y2 = box
    lines = wrap(draw, text, x2 - x1 - 24, fnt)
    total = len(lines) * fnt.size + (len(lines) - 1) * line_gap
    y = y1 + (y2 - y1 - total) / 2
    for line in lines:
        w = draw.textbbox((0, 0), line, font=fnt)[2]
        draw.text((x1 + (x2 - x1 - w) / 2, y), line, font=fnt, fill=fill)
        y += fnt.size + line_gap


def box(draw, xy, text, fill=(255, 255, 255), outline=(110, 110, 110), text_fill=(35, 35, 35), radius=18):
    draw.rounded_rectangle(xy, radius=radius, fill=fill, outline=outline, width=3)
    draw_center(draw, xy, text, font(34, True), text_fill)


def arrow(draw, start, end, fill=(80, 80, 80), width=5):
    draw.line((start, end), fill=fill, width=width)
    sx, sy = start
    ex, ey = end
    if abs(ex - sx) >= abs(ey - sy):
        sign = 1 if ex >= sx else -1
        pts = [(ex, ey), (ex - sign * 20, ey - 12), (ex - sign * 20, ey + 12)]
    else:
        sign = 1 if ey >= sy else -1
        pts = [(ex, ey), (ex - 12, ey - sign * 20), (ex + 12, ey - sign * 20)]
    draw.polygon(pts, fill=fill)


def title(draw, text):
    draw.text((60, 38), text, font=font(46, True), fill=(55, 45, 35))
    draw.line((60, 105, 1420, 105), fill=(170, 90, 70), width=5)


def save_use_case():
    img = Image.new("RGB", (1500, 900), (250, 247, 238))
    d = ImageDraw.Draw(img)
    title(d, "《落笔洞传说》系统用例图")
    d.ellipse((80, 360, 150, 430), outline=(55, 55, 55), width=4)
    d.line((115, 430, 115, 570), fill=(55, 55, 55), width=4)
    d.line((60, 485, 170, 485), fill=(55, 55, 55), width=4)
    d.line((115, 570, 65, 690), fill=(55, 55, 55), width=4)
    d.line((115, 570, 165, 690), fill=(55, 55, 55), width=4)
    d.text((78, 710), "玩家", font=font(32, True), fill=(45, 45, 45))
    d.rounded_rectangle((300, 155, 1400, 820), radius=28, outline=(95, 90, 78), width=4, fill=(255, 255, 255))
    d.text((330, 175), "游戏系统", font=font(34, True), fill=(132, 61, 44))
    cases = [
        ("开始/重开游戏", 430, 260),
        ("节点地图探索", 760, 260),
        ("阅读剧情详情", 1090, 260),
        ("拾取线索物品", 430, 455),
        ("拖拽物品使用", 760, 455),
        ("物品合成", 1090, 455),
        ("查看文运/仙缘/守护", 520, 650),
        ("触发多结局", 980, 650),
    ]
    for text, x, y in cases:
        d.ellipse((x - 145, y - 55, x + 145, y + 55), fill=(247, 241, 225), outline=(156, 96, 68), width=3)
        draw_center(d, (x - 140, y - 48, x + 140, y + 48), text, font(28, True))
        arrow(d, (180, 520), (x - 150, y), fill=(100, 100, 100), width=3)
    img.save(IMG_DIR / "use_case.png")


def save_ui():
    img = Image.new("RGB", (1500, 900), (226, 184, 104))
    d = ImageDraw.Draw(img)
    title(d, "当前版本主界面与背包 UI 示意图")
    d.rounded_rectangle((70, 135, 1430, 790), radius=20, fill=(205, 166, 91), outline=(100, 78, 42), width=4)
    d.text((590, 165), "石碑下方的浅字像刚写完。", font=font(34, True), fill=(255, 255, 255))
    # nodes
    nodes = [(210, 345, "洞口碑"), (210, 540, "洞口老人"), (435, 440, "浅字"), (650, 440, "仙墨滴水处")]
    for x, y, t in nodes:
        d.rounded_rectangle((x - 95, y - 33, x + 95, y + 33), radius=8, fill=(108, 78, 39), outline=(55, 45, 30), width=3)
        draw_center(d, (x - 90, y - 28, x + 90, y + 28), t, font(25, True), fill=(240, 230, 205))
    d.line((305, 345, 435, 440), fill=(73, 60, 38), width=5)
    d.line((305, 540, 435, 440), fill=(73, 60, 38), width=5)
    # detail panel
    d.rounded_rectangle((540, 260, 1240, 525), radius=12, fill=(225, 195, 135), outline=(91, 70, 45), width=4)
    d.text((570, 295), "浅字", font=font(36, True), fill=(43, 32, 20))
    d.text((570, 350), "你细看石碑。浅字没有刻痕，只像被水汽润出来。", font=font(27, True), fill=(43, 32, 20))
    d.text((570, 405), "它不是让你许愿，也不是让你求神。", font=font(27, True), fill=(43, 32, 20))
    d.rounded_rectangle((1115, 282, 1205, 325), radius=6, fill=(82, 67, 50))
    draw_center(d, (1115, 282, 1205, 325), "收起", font(22, True), fill=(245, 238, 218))
    # status / bag
    d.rounded_rectangle((95, 655, 1370, 760), radius=8, fill=(93, 72, 39), outline=(93, 72, 39), width=2)
    for i, text in enumerate(["文运：渐明", "仙缘：未明", "守护：未明"]):
        y = 665 + i * 30
        d.rounded_rectangle((115, y, 285, y + 27), radius=4, fill=(218, 202, 163))
        draw_center(d, (115, y, 285, y + 27), text, font(19, True))
    for row in range(2):
        for col in range(9):
            x = 310 + col * 105
            y = 665 + row * 42
            d.rounded_rectangle((x, y, x + 95, y + 35), radius=4, fill=(103, 80, 43), outline=(86, 67, 38), width=2)
    d.text((95, 815), "说明：当前游戏以节点地图、详情面板、底部背包和三类状态栏构成主要操作界面。", font=font(27), fill=(70, 55, 30))
    img.save(IMG_DIR / "ui.png")


def save_flow():
    img = Image.new("RGB", (1500, 900), (250, 247, 238))
    d = ImageDraw.Draw(img)
    title(d, "任务与探索流程图")
    steps = [
        ("进入洞口 gate", "阅读洞口碑、导览册与老人提示"),
        ("解锁路线", "石阶 → 滴水处 → 听水石径"),
        ("获得物品", "导览册、仙墨水滴、拓片、纸角"),
        ("拖拽验证", "物品到节点或物品之间合成"),
        ("规则辨析", "文曲回廊选择正确规则"),
        ("回文章廊", "整理线索，选择最后一笔"),
        ("结局判定", "根据 wen/yuan/guard/wrong 进入结局"),
    ]
    x_positions = [100, 500, 900]
    y_positions = [180, 385, 590]
    coords = [(100, 180), (500, 180), (900, 180), (900, 385), (500, 385), (100, 385), (500, 590)]
    for idx, ((head, body), (x, y)) in enumerate(zip(steps, coords), start=1):
        d.rounded_rectangle((x, y, x + 330, y + 125), radius=16, fill=(255, 255, 255), outline=(150, 96, 68), width=3)
        d.text((x + 22, y + 18), f"{idx}. {head}", font=font(27, True), fill=(132, 61, 44))
        for line_i, line in enumerate(wrap(d, body, 280, font(22))[:2]):
            d.text((x + 25, y + 64 + line_i * 31), line, font=font(22), fill=(50, 45, 38))
    arrows = [((430, 242), (500, 242)), ((830, 242), (900, 242)), ((1065, 305), (1065, 385)), ((900, 448), (830, 448)), ((500, 448), (430, 448)), ((265, 510), (500, 625))]
    for s, e in arrows:
        arrow(d, s, e, fill=(93, 86, 72), width=5)
    d.text((100, 805), "流程特征：节点完成后记录 completed，后续由 unlock 解锁；错误理解会增加 wrong 并影响结局。", font=font(28, True), fill=(82, 68, 47))
    img.save(IMG_DIR / "flow.png")


save_use_case()
save_ui()
save_flow()


def set_para_text_keep_format(paragraph, text):
    if paragraph.runs:
        paragraph.runs[0].text = text
        for run in paragraph.runs[1:]:
            run.text = ""
    else:
        paragraph.add_run(text)


def replace_contains(doc, needle, replacement):
    for p in doc.paragraphs:
        if needle in p.text:
            set_para_text_keep_format(p, replacement)


doc = Document(str(TEMPLATE))

# Cover/title block. Preserve paragraph alignment as-is; do not force centering.
replace_contains(doc, "《落笔洞传说》的设计与开发", "《落笔洞传说》的设计与开发")
replace_contains(doc, "Unity3D引擎；模块化设计；游戏开发", "Godot引擎；互动叙事；节点探索；多结局")

# Abstract paragraph is the first long paragraph after 摘要; replace very broad template body if present.
abstract = (
    "《落笔洞传说》是一款基于 Godot 引擎开发的 2D 互动叙事解谜游戏。游戏以“落笔洞”民间传说为题材，"
    "围绕仙墨、悬笔石、石砚台、文曲回廊和仙郎洞等叙事意象，设计了节点地图探索、背包物品拖拽、"
    "线索收集、物品合成和多结局判定等玩法。玩家在洞内逐步阅读场景文本、拾取关键物品，并通过正确使用"
    "导览册、仙墨水滴、拓片等线索理解“文运不是捷径，传说需要被守护和传承”的主题。系统采用内容数据、"
    "运行状态、结局规则和界面表现分层设计，便于扩展剧情节点并降低逻辑耦合。测试结果表明，当前版本能够完成"
    "从进入洞口、探索节点、拖拽物品、触发结局到重新开始的完整游戏流程。"
)
for i, p in enumerate(doc.paragraphs):
    if "摘要" in p.text:
        for nxt in doc.paragraphs[i + 1 : i + 8]:
            if len(nxt.text.strip()) > 30:
                set_para_text_keep_format(nxt, abstract)
                break
        break

replacements = {
    "1.1 研究背景及意义": "1.1 研究背景及意义",
    "1.2 国内外研究现状": "1.2 国内外研究现状",
    "1.3 主要研究内容": "1.3 主要研究内容",
    "2.1 Unity3D游戏引擎": "2.1 Godot 游戏引擎",
    "2.2 开发语言": "2.2 GDScript 开发语言",
    "4.2 怪物功能实现": "4.2 物品与背包功能实现",
    "4.3 任务功能实现": "4.3 节点任务与解锁功能实现",
    "4.4 战斗功能实现": "4.4 结局规则功能实现",
}
for k, v in replacements.items():
    replace_contains(doc, k, v)

section_text = {
    "1.1 研究背景及意义": (
        "随着数字媒体和游戏技术的发展，地方传说、民俗故事等文化资源可以通过互动方式获得新的表达空间。"
        "落笔洞传说包含仙人落笔、仙墨未干、文运祈愿和遗址守护等意象，具有较强的叙事性和地域文化特征。"
        "本课题将其改编为互动叙事解谜游戏，使玩家通过探索、收集、判断和选择理解传说内涵，而不是被动阅读说明文本。"
        "项目的意义在于探索传统文化题材与轻量化游戏机制结合的可行方式，同时训练游戏系统设计、状态管理和界面交互实现能力。"
    ),
    "1.2 国内外研究现状": (
        "目前叙事游戏、解谜游戏和文化主题游戏已经形成较成熟的设计思路。国内外许多作品通过环境叙事、物品线索和多结局结构提升玩家代入感。"
        "在技术实现方面，Unity、Godot 等引擎都能支持中小型独立游戏开发。与大型 3D RPG 相比，本项目更接近轻量化互动叙事作品，"
        "强调文本、节点关系、物品组合和规则反馈。现有研究和作品表明，文化题材游戏不应只复述故事，更应把价值判断转化为玩家可参与的行动。"
    ),
    "1.3 主要研究内容": (
        "本课题主要完成四方面内容：第一，梳理落笔洞传说中的地点、人物、物品和主题价值，将其整理为可交互节点；第二，设计节点地图、"
        "背包拖拽、物品合成和状态反馈等核心玩法；第三，使用 Godot 与 GDScript 实现游戏主流程、数据表、状态机、结局规则和 UI；"
        "第四，对启动、节点探索、物品使用、合成、结局触发和重新开始等流程进行测试，并根据当前版本进行重构和安全加固。"
    ),
    "2.1 Godot 游戏引擎": (
        "Godot 是一款开源游戏引擎，适合 2D 与轻量化独立游戏开发。它的节点场景体系能够将界面、脚本和资源清晰组织在一起，"
        "便于快速搭建交互原型。本项目使用 Godot 4.x 的 Control 节点构建界面，将地图节点、背包栏、详情面板和结局弹窗统一放在主场景中。"
        "通过脚本动态创建按钮、面板和绘制元素，可以在不依赖复杂美术资源的情况下完成完整的叙事交互流程。"
    ),
    "2.2 GDScript 开发语言": (
        "GDScript 是 Godot 官方脚本语言，语法简洁，适合与引擎节点系统结合。本项目使用 GDScript 编写 Main、GameContent、GameState、"
        "EndingRules、PaperGraph、EndingDialog 等脚本。GameContent 负责静态剧情数据，GameState 负责运行时状态，EndingRules 负责结局判断，"
        "Main 负责场景构建和交互调度。通过这种分层方式，游戏逻辑更加清晰，也方便后续新增节点、物品和结局。"
    ),
    "3.1 游戏需求分析": (
        "根据当前游戏版本，系统需要满足节点探索、剧情阅读、物品收集、物品拖拽使用、物品合成、状态显示、多结局触发和重新开始等功能。"
        "玩家不需要复杂的移动与战斗操作，而是通过鼠标点击和拖拽完成主要交互。系统用例图如图3-1所示。"
    ),
    "3.2 游戏总体设计": (
        "游戏总体采用数据驱动的互动叙事结构。所有地点、物品、剧情文本、解锁关系和合成配方集中在内容数据层；玩家已访问节点、已完成节点、"
        "背包物品、线索数量和数值状态集中在状态层；结局规则独立为规则层；界面层只负责读取状态并刷新显示。"
    ),
    "3.3 游戏功能设计": (
        "游戏功能围绕“探索—收集—验证—选择”展开。玩家从洞口碑进入，逐步解锁石阶、仙墨滴水处、悬笔石、石砚台、旧题名壁、文曲回廊、"
        "仙郎洞和回文章廊等地点。每个节点根据完成状态决定是否显示，完成后的物品节点会隐藏，相关连线也会同步消失。"
    ),
    "4.1 功能实现": (
        "主场景脚本 Main.gd 在运行时动态创建背景、地图节点、玩家标记、详情面板、底部背包栏和结局弹窗。玩家点击节点时，系统先判断节点是否解锁，"
        "再移动玩家标记、记录访问状态、显示剧情文本并发放奖励。若节点需要特定物品，则必须通过背包拖拽完成验证。背包 UI 图如图4-1所示。"
    ),
    "4.2 物品与背包功能实现": (
        "物品系统由 GameContent 中的物品节点、直接拾取表和合成配方共同构成。玩家点击可拾取节点后，物品进入 found_items 背包数组并成为当前选中物品。"
        "拖拽结束时，系统检测鼠标位置：落在其他物品上则尝试合成，落在节点上则尝试使用。当前版本还增加了物品存在性校验，避免非法物品名进入规则流程。"
    ),
    "4.3 节点任务与解锁功能实现": (
        "节点任务并不是传统任务面板，而是通过 unlock 字段和 completed 状态推进。每个节点完成后会解锁后续节点，并根据 score 字段增加文运、仙缘、守护或误读值。"
        "地图连线由 PaperGraph 绘制，只有连线两端节点都可见时才显示，因此完成并隐藏的节点不会留下多余连线。任务流程图如图4-13所示。"
    ),
    "4.4 结局规则功能实现": (
        "结局规则集中在 EndingRules.gd 中实现。若玩家选择投机、带走神笔、忽略仙缘等误读路线，wrong 值会增加并可能直接触发误读结局。"
        "真结局要求线索数量不少于 8，文运不少于 6，仙缘不少于 3，守护不少于 3，且 wrong 小于 3。否则系统会根据玩家偏向进入文运、守护或仙缘结局。"
    ),
    "5.1 游戏功能测试": (
        "功能测试主要围绕启动、节点点击、物品拾取、拖拽使用、物品合成、节点隐藏、连线刷新、结局触发和重新开始展开。具体测试结果列在表5.1中。"
    ),
    "5.2 游戏性能测试": (
        "本项目属于轻量级 2D 互动叙事游戏，场景元素主要由 Control 节点、按钮、文本面板和少量绘制线条组成。经 Godot headless 启动检查，项目能够正常解析并进入主场景。"
        "在普通 PC 环境下，节点数量和 UI 元素数量较少，运行负担低，主要性能风险来自频繁刷新背包控件和绘制连线。当前版本通过刷新时统一重绘和可见性判断控制开销。"
    ),
    "6 结语": (
        "本文围绕《落笔洞传说》互动叙事游戏完成了题材分析、需求分析、系统设计、功能实现和测试说明。项目以 Godot 为开发工具，"
        "实现了节点地图探索、背包拖拽、物品合成、状态数值记录和多结局规则等功能。通过本次开发，传统传说被转化为玩家可参与的探索过程，"
        "同时也验证了数据驱动叙事和状态机设计在小型游戏项目中的实用价值。后续可继续完善美术资源、音效氛围、存档系统和更多支线剧情。"
    ),
}

for heading, body in section_text.items():
    for i, p in enumerate(doc.paragraphs):
        if heading in p.text:
            # Prefer replacing the first non-caption body paragraph after the heading.
            for nxt in doc.paragraphs[i + 1 : min(i + 8, len(doc.paragraphs))]:
                txt = nxt.text.strip()
                if txt and not txt.startswith("图") and not txt.startswith("表") and len(txt) > 8:
                    set_para_text_keep_format(nxt, body)
                    break
            break

# Captions.
for p in doc.paragraphs:
    if "系统用例图" in p.text:
        set_para_text_keep_format(p, "图3-1 系统用例图")
    if "背包UI图" in p.text or "背包 UI" in p.text:
        set_para_text_keep_format(p, "图4-1 主界面与背包UI图")
    if "任务流程图" in p.text:
        set_para_text_keep_format(p, "图4-13 任务与探索流程图")

# Table 3-1 replacement.
for table in doc.tables:
    if table.rows and "分类" in table.cell(0, 0).text:
        data = [
            ("游戏核心定位", "面向单机玩家的 2D 互动叙事解谜游戏，以落笔洞传说为题材，突出文化理解、线索整理和多结局选择。"),
            ("核心需求维度", "叙事完整性、交互清晰性、状态反馈准确性、结局规则可验证性。"),
            ("玩法层核心要求", "支持节点地图探索、剧情阅读、物品拾取、背包拖拽、物品合成、错误选择反馈和多结局触发。"),
            ("交互层核心要求", "主要使用鼠标点击和拖拽；节点完成后隐藏，相关连线同步消失；底部背包与状态栏实时刷新。"),
            ("性能层核心要求", "保持轻量 2D UI 运行稳定，避免无效绘制和异常数据导致崩溃，支持 PC 端流畅运行。"),
            ("核心功能模块", "内容数据模块、运行状态模块、结局规则模块、地图节点模块、背包交互模块、详情与结局弹窗模块。"),
        ]
        # ensure enough rows
        while len(table.rows) < len(data) + 1:
            table.add_row()
        for row_i, (a, b) in enumerate(data, start=1):
            table.cell(row_i, 0).text = a
            table.cell(row_i, 1).text = b
        break

# Functional test table replacement: find the wider 4-column table.
for table in doc.tables:
    if len(table.columns) >= 4 and ("功能点" in table.cell(0, 0).text or "输入" in table.cell(0, 1).text):
        rows = [
            ("启动游戏", "运行 Godot 主场景", "进入游戏主界面", "成功显示节点地图、提示文字和背包栏"),
            ("节点探索", "点击已解锁节点", "显示对应剧情详情并记录访问状态", "节点文本、顶部提示和玩家标记均正常更新"),
            ("物品拾取", "点击可拾取物品节点", "物品进入背包，节点完成后隐藏", "背包新增物品，节点与相关连线同步消失"),
            ("物品使用", "将背包物品拖拽到目标节点", "若物品匹配则解锁后续剧情", "正确物品触发文本与奖励，错误物品给出反馈"),
            ("物品合成", "将两个背包物品互相拖拽", "存在配方时生成新物品", "合成后删除输入物品并加入结果物品"),
            ("结局触发", "完成回文章廊并选择最后一笔", "根据状态进入对应结局", "可进入误读、文运、仙缘、守护或真结局"),
            ("重新开始", "点击重新开始或按 R", "状态清空并回到洞口", "背包、分数、节点状态恢复初始值"),
        ]
        while len(table.rows) < len(rows) + 1:
            table.add_row()
        headers = ["功能点", "输入或操作", "期望输出", "实际输出"]
        for c, h in enumerate(headers):
            table.cell(0, c).text = h
        for r, row in enumerate(rows, start=1):
            for c, value in enumerate(row):
                table.cell(r, c).text = value
        # blank extra old rows if any
        for r in range(len(rows) + 1, len(table.rows)):
            for c in range(len(table.columns)):
                table.cell(r, c).text = ""
        break

doc.save(str(DRAFT))

# Replace embedded images without touching geometry/format.
with ZipFile(DRAFT, "r") as src, ZipFile(FINAL, "w", ZIP_DEFLATED) as dst:
    replacements = {
        "word/media/image1.jpeg": IMG_DIR / "use_case.png",
        "word/media/image2.png": IMG_DIR / "ui.png",
        "word/media/image3.png": IMG_DIR / "flow.png",
    }
    for item in src.infolist():
        data = src.read(item.filename)
        if item.filename in replacements:
            data = replacements[item.filename].read_bytes()
        dst.writestr(item, data)

desktop_out = DESKTOP / FINAL.name
shutil.copy2(FINAL, desktop_out)
print(f"final={FINAL}")
print(f"desktop={desktop_out}")
print("images=use_case.png, ui.png, flow.png")
