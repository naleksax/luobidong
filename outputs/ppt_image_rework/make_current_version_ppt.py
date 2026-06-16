from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import shutil

WORK = Path(r'C:\Users\22618\Documents\Codex\2026-06-07\steam\outputs\luobidong_godot\outputs\ppt_image_rework')
SOURCE = WORK / 'source.pptx'
OUT = WORK / 'luobidong-current-version-corrected.pptx'
REPL_DIR = WORK / 'replacements_current'
REPL_DIR.mkdir(parents=True, exist_ok=True)
DESKTOP = Path(r'C:\Users\22618\Desktop\落笔洞答辩PPT')
DESKTOP.mkdir(parents=True, exist_ok=True)

W, H = 2560, 1440
BG = (246, 241, 229)
PAPER = (255, 252, 244)
PANEL = (252, 248, 235)
INK = (48, 42, 34)
MUTED = (116, 105, 86)
RED = (170, 64, 47)
GREEN = (61, 83, 63)
BROWN = (110, 76, 42)
GOLD = (192, 139, 55)
BLACK = (43, 39, 35)
LIGHT = (248, 241, 222)
LINE = (213, 199, 173)

def font(size, bold=False):
    p = Path(r'C:\Windows\Fonts\msyhbd.ttc') if bold else Path(r'C:\Windows\Fonts\msyh.ttc')
    if not p.exists():
        p = Path(r'C:\Windows\Fonts\simhei.ttf')
    return ImageFont.truetype(str(p), size)

def draw_wrap(draw, text, xy, width, fnt, fill=INK, gap=12, max_lines=None):
    x, y = xy
    lines, cur = [], ''
    for ch in text:
        trial = cur + ch
        if not cur or draw.textbbox((0,0), trial, font=fnt)[2] <= width:
            cur = trial
        else:
            lines.append(cur); cur = ch
    if cur:
        lines.append(cur)
    if max_lines and len(lines) > max_lines:
        lines = lines[:max_lines]
        lines[-1] = lines[-1].rstrip('，。；、 ') + '…'
    for line in lines:
        draw.text((x,y), line, font=fnt, fill=fill)
        y += fnt.size + gap
    return y

def rounded(draw, box, radius, fill, outline=None, width=2):
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)

def base(title, kicker, subtitle=None):
    img = Image.new('RGB', (W,H), BG)
    d = ImageDraw.Draw(img)
    for y in range(80, H, 120):
        d.line((0,y,W,y), fill=(236,229,212), width=2)
    for x,c in [(0,(239,234,222)),(2280,(235,230,218)),(2380,(229,224,211))]:
        d.rectangle((x,0,x+90,H), fill=c)
    d.text((160,120), kicker, font=font(28, True), fill=RED)
    d.text((160,178), title, font=font(66, True), fill=INK)
    d.line((0,350,W,350), fill=(204,196,172), width=2)
    if subtitle:
        d.rectangle((160,470,1830,610), fill=(241,235,221))
        d.rectangle((160,470,168,610), fill=RED)
        draw_wrap(d, '“' + subtitle + '”', (230,505), 1540, font(36, True), INK, 10, 2)
    return img, d

def card(d, x, y, w, h, head, body, accent=RED, dark=False):
    fill = BLACK if dark else PAPER
    text_color = LIGHT if dark else INK
    rounded(d, (x,y,x+w,y+h), 10, fill, None)
    d.rectangle((x,y,x+7,y+h), fill=accent)
    d.text((x+42,y+38), head, font=font(34, True), fill=accent if not dark else (218,166,83))
    draw_wrap(d, body, (x+42,y+96), w-84, font(29), text_color, 14, 4)

def small_label(d, text, x, y, color=RED):
    d.text((x,y), text, font=font(25, True), fill=color)

# Slide 4 replacement.
img,d = base('核心玩法与 UI 系统', 'GAMEPLAY MECHANICS & UI', '当前版本以节点地图、背包拖拽、物品合成和多结局规则构成完整闭环。')
d.text((160,690), '◆ 核心玩法', font=font(46, True), fill=INK)
card(d,160,780,1020,170,'节点探索','点击地图节点阅读场景文本；完成的物品节点会隐藏，相关连线也会同步消失。', RED)
card(d,160,990,1020,170,'背包拖拽','物品进入底部背包后，可拖到地点节点使用，也可拖到另一物品上尝试合成。', BROWN)
card(d,160,1200,1020,150,'规则推进','节点通过 need、unlock、score、ending_choice 控制剧情解锁与结局触发。', BLACK)
d.line((1280,650,1280,1310), fill=(197,188,166), width=2)
d.text((1390,690), '◆ UI 操作系统', font=font(46, True), fill=INK)
card(d,1390,780,870,170,'界面组成','顶部提示、详情面板、地图节点、玩家标记、背包网格、物品说明与结局弹窗。', GREEN)
card(d,1390,990,870,170,'状态显示','底部展示文运、仙缘、守护三类正向指标；误读值在规则层参与结局判定。', GOLD)
card(d,1390,1200,870,150,'视觉风格','泛黄纸页、民俗手稿、低饱和棕绿配色，让探索像整理一张洞内线索图。', RED)
img.save(REPL_DIR/'slide-04.png')

# Slide 5 replacement.
img,d = base('核心数值系统：四类状态指标', 'VALUE RECORDING & RULES', '数值不只是分数，而是玩家对传说理解方向的记录。')
d.text((160,650), '▌正向指标', font=font(48, True), fill=INK)
card(d,160,760,1060,180,'文运 wen','衡量玩家对仙笔、仙墨、文曲规则与“久读久写”主题的理解。', RED)
card(d,160,990,1060,180,'仙缘 yuan','衡量玩家对仙女传说、人间相知与仙郎洞故事的理解。', RED)
card(d,160,1220,1060,150,'守护 guard','衡量玩家对遗址保护、文化记忆与“不可带走之物”的重视。', RED)
d.line((1320,670,1320,1320), fill=(204,196,172), width=2)
d.text((1460,650), '▌误读值 wrong', font=font(48, True), fill=INK)
card(d,1460,770,840,210,'判定逻辑','选择“投机”“带走神笔”“忽略仙缘”等错误理解时，wrong 增加。', BROWN)
card(d,1460,1040,840,230,'产生后果','wrong 达到 3，或直接选择误读选项，会进入误读结局；真结局要求 wrong < 3。', BLACK, dark=True)
d.text((1460,1290), '真结局条件：线索≥8，文运≥6，仙缘≥3，守护≥3，wrong<3。', font=font(29, True), fill=RED)
img.save(REPL_DIR/'slide-05.png')

# Slide 7 replacement.
img,d = base('主要地点节点设计', 'SLIDE OVERVIEW: 叙事功能与地图节点', '当前版本地图由主地点节点与附属互动节点共同组成，探索顺序由 unlock 控制。')
items = [
    ('洞口碑 / 导览册','开场节点 gate，介绍传说并解锁导览册、浅字和洞口老人。'),
    ('入洞石阶 / 仙墨滴水处','雨痕与水声引导玩家理解：仙墨不是捷径，而是让纸页显字的线索。'),
    ('听水石径 / 悬笔石','通过湿墨导览册理解“神笔化石”，并获得悬笔拓影。'),
    ('砚影岔路 / 石砚台','把悬笔石与石砚台联系起来，形成“笔在上、砚在下”的空间意象。'),
    ('保护栏 / 旧题名壁','强调遗址不可带走，玩家应把愿望写在纸上而不是破坏石壁。'),
    ('文曲回廊 / 仙郎洞','规则辨析与仙缘支线，分别推动文运、守护、仙缘三类理解。'),
    ('老人讲述处 / 回文章廊','收束玩家理解，整理残句，选择最后一笔进入多结局。'),
]
for i,(h,b) in enumerate(items):
    x = 160 + (i%2)*1130
    y = 545 + (i//2)*205
    dark = i == 6
    card(d,x,y,1000,155,f'NODE {i+1:02d}  {h}',b,[RED,BROWN,GREEN,GOLD,RED,BROWN,BLACK][i],dark)
img.save(REPL_DIR/'slide-07.png')

# Slide 12 replacement with current screenshot cropped into deck style.
img,d = base('运行演示：当前游戏画面', 'CURRENT BUILD SHOWCASE', '去除 Godot 调试窗口栏，展示当前版本的节点探索、详情面板、背包状态和连线行为。')
orig = Image.open(WORK/'slide_images'/'slide-12.png').convert('RGB')
# crop old debug title/toolbar, keep gameplay area
crop = orig.crop((0,69,orig.width,orig.height))
shadow = Image.new('RGBA',(1400,820),(0,0,0,0))
sd = ImageDraw.Draw(shadow); sd.rounded_rectangle((40,40,1360,780), radius=24, fill=(40,30,20,80))
shadow = shadow.filter(ImageFilter.GaussianBlur(18)); img.paste(shadow,(1020,505),shadow)
rounded(d,(1060,535,2360,1260),24,(55,45,34),(55,45,34),2)
d.rectangle((1060,535,2360,590), fill=(42,35,29))
for i,c in enumerate([(218,83,69),(232,178,73),(87,164,94)]):
    d.ellipse((1090+i*34,553,1110+i*34,573), fill=c)
d.text((1230,550),'Luobidong: Ink Still Wet · playable prototype',font=font(22),fill=(224,210,182))
crop.thumbnail((1240,630), Image.Resampling.LANCZOS)
img.paste(crop,(1090,620))
d.rectangle((1090,620,1090+crop.width,620+crop.height), outline=(215,182,122), width=3)
card(d,160,690,760,160,'节点探索','点击地图节点后显示剧情详情，并移动玩家标记。',GREEN)
card(d,160,900,760,160,'背包状态','底部背包保留物品格，文运、仙缘、守护实时显示。',BROWN)
card(d,160,1110,760,160,'连线刷新','节点完成隐藏后，相关连线同步消失，不再残留。',GOLD)
img.save(REPL_DIR/'slide-12.png')

replace = {4:'ppt/media/image4.png',5:'ppt/media/image5.png',7:'ppt/media/image7.png',12:'ppt/media/image12.png'}
with ZipFile(SOURCE,'r') as src, ZipFile(OUT,'w',ZIP_DEFLATED) as dst:
    for item in src.infolist():
        data = src.read(item.filename)
        for slide_no, media in replace.items():
            if item.filename == media:
                data = (REPL_DIR/f'slide-{slide_no:02d}.png').read_bytes()
        dst.writestr(item, data)

desktop_out = DESKTOP / '落笔洞游戏说明文档-当前版本修正版.pptx'
shutil.copy2(OUT, desktop_out)
for p in REPL_DIR.glob('slide-*.png'):
    shutil.copy2(p, DESKTOP / p.name)
print('out=' + str(OUT))
print('desktop=' + str(desktop_out))
print('replaced=4,5,7,12')
