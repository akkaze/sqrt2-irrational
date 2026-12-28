#!/usr/bin/env python3.10
"""用 drawsvg 生成教程里的章节插图。

出口：figures/*.svg，由 tools/build_site.py 复制进站点 assets/。
风格对齐现有 fletcher 图：圆角浅色块、细边框、仿宋/思源宋体、无背景。
"""

import math
from pathlib import Path

import drawsvg as dw
from PIL import ImageFont

OUT = Path(__file__).resolve().parent
REG = "/usr/share/fonts/opentype/noto/NotoSerifCJK-Regular.ttc"
BOLD = "/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc"

SERIF = "'Noto Serif CJK SC', 'Source Han Serif SC', FangSong, STFangsong, 'FangSong_GB2312', serif"
MONO = "'Noto Sans Mono CJK SC', Consolas, monospace"

INK = "#24303d"
MUTED = "#5b6b7c"
LINE = "#8a99a8"
PAPER = "#ffffff"

BLUE_F, BLUE_S = "#e8f1fb", "#8fb6dd"
GRAY_F, GRAY_S = "#f4f5f7", "#c6d0db"
GREEN_F, GREEN_S = "#e9f7ee", "#8bca9c"
RED_F, RED_S = "#fdecec", "#e3a1a1"
AMBER_F, AMBER_S = "#fdf4e4", "#dfb877"

_fonts = {}


def tw(s, size, bold=False):
    key = (round(size * 2), bold)
    if key not in _fonts:
        _fonts[key] = ImageFont.truetype(BOLD if bold else REG, key[0])
    return _fonts[key].getlength(s) / 2.0


def text(d, x, y, s, size=12.5, fill=INK, anchor="middle", bold=False, family=SERIF):
    d.append(dw.Text(s, size, x=x, y=y, font_family=family,
                     font_weight="600" if bold else "400",
                     fill=fill, text_anchor=anchor))


def label(d, x, y, s, size=10, fill=MUTED, anchor="middle", halo=True):
    if halo:
        w = tw(s, size) + 5
        h = size + 3
        if anchor == "middle":
            x0 = x - w / 2
        elif anchor == "end":
            x0 = x - w + 2
        else:
            x0 = x - 2
        d.append(dw.Rectangle(x0, y - size * 0.95, w, h, rx=2,
                              fill=PAPER, stroke="none"))
    text(d, x, y, s, size, fill, anchor)


def box(d, cx, y, w, h, title, sub=None, fill=GRAY_F, stroke=GRAY_S,
        tsize=12.5, ssize=10.5, tmono=False, tcolor=INK, tfamily=None,
        smono=False):
    d.append(dw.Rectangle(cx - w / 2, y, w, h, rx=6, fill=fill,
                          stroke=stroke, stroke_width=1.15))
    family = tfamily or (MONO if tmono else SERIF)
    lines = [] if sub is None else ([sub] if isinstance(sub, str) else list(sub))
    if not lines:
        text(d, cx, y + h / 2 + tsize * 0.34, title, tsize, tcolor,
             bold=True, family=family)
        return
    total = tsize + 5 + len(lines) * 13
    top = y + (h - total) / 2
    text(d, cx, top + tsize * 0.86, title, tsize, tcolor,
         bold=True, family=family)
    for i, line in enumerate(lines):
        mono = smono or line.startswith("|") or line.startswith("lake") or line.startswith("#")
        text(d, cx, top + tsize + 8 + i * 13, line, ssize, MUTED,
             family=MONO if mono else SERIF)


def arrow(d, x1, y1, x2, y2, color=LINE, width=1.25, head=4.8):
    d.append(dw.Line(x1, y1, x2, y2, stroke=color, stroke_width=width))
    ang = math.atan2(y2 - y1, x2 - x1)
    ux, uy = math.cos(ang), math.sin(ang)
    px, py = -uy, ux
    bx, by = x2 - ux * head * 1.6, y2 - uy * head * 1.6
    p = (f"M {x2:.2f} {y2:.2f} "
         f"L {bx + px * head * 0.52:.2f} {by + py * head * 0.52:.2f} "
         f"L {bx - px * head * 0.52:.2f} {by - py * head * 0.52:.2f} Z")
    d.append(dw.Path(d=p, fill=color))


def frame(d, x, y, w, h):
    d.append(dw.Rectangle(x, y, w, h, rx=8, fill="none", stroke="#d7e0e9",
                          stroke_width=1.1, stroke_dasharray="5 4"))


def emit(name, d):
    path = OUT / f"{name}.svg"
    d.save_svg(str(path))
    print(name, "ok")


# ---------------------------------------------------------------- 03
def fig_inductive():
    d = dw.Drawing(420, 300)
    box(d, 210, 6, 250, 62, "inductive Nat where",
        ["zero : Nat", "succ : Nat → Nat"], BLUE_F, BLUE_S, tmono=True, smono=True)
    label(d, 210, 96, "没有第三条来源", 9.5)
    arrow(d, 210, 68, 116, 112)
    arrow(d, 210, 68, 304, 112)
    box(d, 116, 112, 190, 90, "match：定义函数",
        ["| zero => 0", "| succ k => ..."])
    box(d, 304, 112, 190, 90, "induction：证明命题",
        ["| zero => 基例", "| succ k ih => 归纳步"])
    arrow(d, 116, 202, 168, 238)
    arrow(d, 304, 202, 252, 238)
    box(d, 210, 238, 356, 52, "分支数 = 构造子数",
        "Or 两支，False 零支，自动闭合", AMBER_F, AMBER_S)
    emit("d03-inductive", d)


# ---------------------------------------------------------------- 08
def fig_rcases():
    d = dw.Drawing(420, 296)
    label(d, 300, 26, "语法糖", 9.5, BLUE_S)
    box(d, 100, 14, 140, 44, "obtain", "拆存在", tmono=True)
    box(d, 100, 66, 140, 44, "cases", "分情况", tmono=True)
    arrow(d, 170, 36, 250, 62)
    arrow(d, 170, 88, 250, 62)
    box(d, 320, 38, 140, 52, "rcases", "= obtain + cases", BLUE_F, BLUE_S, tmono=True)

    d.append(dw.Line(18, 130, 402, 130, stroke="#e2e8ef", stroke_width=1,
                     stroke_dasharray="3 5"))
    box(d, 100, 148, 140, 44, "intro", "搬前提", tmono=True)
    box(d, 100, 200, 140, 44, "rcases", "拆结构", tmono=True)
    arrow(d, 170, 170, 250, 194)
    arrow(d, 170, 222, 250, 194)
    box(d, 320, 170, 140, 52, "rintro", "= intro + rcases", BLUE_F, BLUE_S, tmono=True)

    box(d, 210, 258, 384, 32, "共同点：能力不变，只把两步并成一条", None,
        AMBER_F, AMBER_S, tsize=11.5)
    emit("d08-rcases", d)


# ---------------------------------------------------------------- 10
def fig_layers():
    d = dw.Drawing(400, 356)
    box(d, 200, 10, 300, 52, "Basic.lean", "Even / Odd 的定义", tmono=True)
    arrow(d, 200, 62, 200, 96)
    label(d, 246, 84, "import", 9.5)
    box(d, 200, 96, 300, 52, "Parity.lean", "非奇即偶 · 互斥 · 平方守恒", tmono=True)
    arrow(d, 200, 148, 200, 182)
    label(d, 246, 170, "import", 9.5)
    box(d, 200, 182, 300, 52, "SqrtTwo.lean", "关键引理 · 无限递降 · 主定理",
        BLUE_F, BLUE_S, tmono=True)
    arrow(d, 200, 234, 200, 268)
    label(d, 246, 256, "import", 9.5)
    box(d, 200, 268, 300, 52, "Tutorial.lean", "教程里引用的全部示例",
        GREEN_F, GREEN_S, tmono=True)
    label(d, 200, 342, "依赖单向：下层不知道上层存在", 10)
    emit("d10-layers", d)


# ---------------------------------------------------------------- 14
def fig_exists():
    d = dw.Drawing(420, 288)
    frame(d, 8, 6, 196, 226)
    frame(d, 216, 6, 196, 226)
    text(d, 106, 30, "造：Exists.intro", 12, INK, bold=True)
    text(d, 314, 30, "拆：obtain", 12, INK, bold=True)

    box(d, 106, 42, 160, 40, "见证 w")
    box(d, 106, 94, 160, 40, "证据 h : P w")
    arrow(d, 106, 82, 106, 94)
    arrow(d, 106, 134, 106, 164)
    box(d, 106, 164, 160, 56, "⟨w, h⟩", "∃ x, P x", GREEN_F, GREEN_S,
        tfamily="'DejaVu Serif', serif")

    box(d, 314, 42, 160, 40, "h : ∃ x, P x")
    label(d, 314, 112, "拆成两样", 9.5)
    arrow(d, 314, 82, 266, 148)
    arrow(d, 314, 82, 362, 148)
    box(d, 266, 148, 84, 56, "w", "见证", GREEN_F, GREEN_S)
    box(d, 362, 148, 84, 56, "hw", "证据", GREEN_F, GREEN_S)

    box(d, 210, 246, 384, 32, "造与拆互逆：尖括号里先见证、后证据", None,
        AMBER_F, AMBER_S, tsize=11.5)
    emit("d14-exists", d)


# ---------------------------------------------------------------- 16
def fig_clash():
    d = dw.Drawing(420, 306)
    box(d, 210, 6, 120, 42, "n : Nat")
    arrow(d, 210, 48, 112, 80)
    arrow(d, 210, 48, 308, 80)
    box(d, 112, 80, 174, 52, "n = 2a", "偶数的写法")
    box(d, 308, 80, 174, 52, "n = 2b + 1", "奇数的写法")
    arrow(d, 112, 132, 160, 178)
    arrow(d, 308, 132, 260, 178)
    box(d, 210, 178, 356, 72, "2a = 2b + 1",
        "左边是偶数，右边是奇数：无解", RED_F, RED_S)
    arrow(d, 210, 250, 210, 264)
    box(d, 210, 264, 300, 32, "omega 判定：此路不通", None,
        AMBER_F, AMBER_S, tsize=11.5)
    emit("d16-clash", d)


# ---------------------------------------------------------------- 21
def fig_chain():
    d = dw.Drawing(380, 430)
    label(d, 190, 16, "读法：上层只依赖下层", 10)
    rows = [
        ("主定理：√2 不是有理数", "20", RED_F, RED_S),
        ("核心：p² = 2q² 只有平凡解", "19", BLUE_F, BLUE_S),
        ("关键：平方偶 ⇒ 底数偶", "18", BLUE_F, BLUE_S),
        ("守恒：奇数的平方仍奇", "17", GRAY_F, GRAY_S),
        ("互斥：不能既偶又奇", "16", GRAY_F, GRAY_S),
        ("分类：任何自然数非偶即奇", "15", GRAY_F, GRAY_S),
        ("定义：Even / Odd 写成存在量词", "14", GREEN_F, GREEN_S),
    ]
    y = 34
    for i, (title, chap, fill, stroke) in enumerate(rows):
        d.append(dw.Rectangle(40, y, 300, 42, rx=6, fill=fill,
                              stroke=stroke, stroke_width=1.15))
        text(d, 54, y + 26, title, 11.5, INK, anchor="start")
        text(d, 326, y + 26, chap, 9.5, MUTED, anchor="end")
        if i < len(rows) - 1:
            arrow(d, 190, y + 42, 190, y + 54)
        y += 58
    emit("d21-chain", d)


# ---------------------------------------------------------------- 22
def fig_loop():
    d = dw.Drawing(400, 246)
    box(d, 62, 22, 104, 58, "写证明", "改一条策略", BLUE_F, BLUE_S)
    box(d, 200, 22, 104, 58, "lake build", "逐文件编译", tmono=True, tsize=11.5)
    box(d, 338, 22, 104, 58, "#print axioms", "列出依赖公理", tmono=True, tsize=11.5)

    box(d, 338, 156, 104, 58, "改坏一处", "删前提 / 改见证", RED_F, RED_S)
    box(d, 200, 156, 104, 58, "读报错", "定位未闭合目标", AMBER_F, AMBER_S)
    box(d, 62, 156, 104, 58, "改回", "恢复并重跑", GREEN_F, GREEN_S)

    arrow(d, 114, 51, 148, 51)
    label(d, 131, 43, "编译", 9)
    arrow(d, 252, 51, 286, 51)
    label(d, 269, 43, "查公理", 9)
    arrow(d, 338, 80, 338, 156)
    label(d, 350, 122, "故意", 9, anchor="start")
    arrow(d, 286, 185, 252, 185)
    label(d, 269, 176, "报错", 9)
    arrow(d, 148, 185, 114, 185)
    label(d, 131, 176, "定位", 9)
    arrow(d, 62, 156, 62, 80)
    label(d, 74, 122, "修好", 9, anchor="start")
    label(d, 200, 122, "一轮验证", 10.5)
    emit("d22-loop", d)


# ---------------------------------------------------------------- 02
def fig_sort():
    d = dw.Drawing(420, 260)

    frame(d, 8, 8, 190, 240)
    text(d, 103, 32, "宇宙层级", 11.5, INK, bold=True)
    box(d, 103, 48, 150, 40, "Sort 2 = Type 1", None,
        GRAY_F, GRAY_S, tsize=10.5, tmono=True)
    box(d, 103, 100, 150, 40, "Sort 1 = Type 0", None,
        BLUE_F, BLUE_S, tsize=10.5, tmono=True)
    box(d, 103, 152, 150, 40, "Sort 0 = Prop", None,
        GREEN_F, GREEN_S, tsize=10.5, tmono=True)
    arrow(d, 103, 100, 103, 88)
    arrow(d, 103, 152, 103, 140)
    text(d, 120, 94, "∈", 10, MUTED)
    text(d, 120, 146, "∈", 10, MUTED)
    text(d, 103, 222, "每层都住在上层里", 9.5, MUTED)

    frame(d, 212, 8, 200, 240)
    text(d, 312, 32, "Π 与 Σ 的落点", 11.5, INK, bold=True)
    box(d, 312, 48, 180, 40, "α : Sort u  ·  β a : Sort v", None, tsize=10)
    arrow(d, 312, 88, 260, 118)
    arrow(d, 312, 88, 364, 118)
    box(d, 260, 118, 94, 72, "Π a : α, β a", ["Sort", "(imax u v)"],
        BLUE_F, BLUE_S, tsize=10, ssize=9.5)
    box(d, 364, 118, 94, 72, "Σ a : α, β a", ["Sort", "(max u v)"],
        GREEN_F, GREEN_S, tsize=10, ssize=9.5)
    text(d, 312, 222, "层号由 α、β 决定", 9.5, MUTED)
    emit("d02-sort", d)


# ---------------------------------------------------------------- 05
def fig_states():
    d = dw.Drawing(440, 446)
    rows = [32, 118, 204, 290, 376]
    text(d, 161, 20, "假设区", 11, MUTED, bold=True)
    text(d, 363, 20, "目标", 11, MUTED, bold=True)

    for i, y in enumerate(rows):
        d.append(dw.Line(18, 40, 18, 400, stroke="#d7e0e9", stroke_width=1.2))
        color = GREEN_S if i == 4 else (BLUE_S if i == 0 else "#b9842f")
        d.append(dw.Circle(18, y + 30, 8, fill="#ffffff", stroke=color, stroke_width=1.4))
        text(d, 18, y + 34, str(i), 9, MUTED)

    def row(y, assumptions, goal, new=False):
        d.append(dw.Rectangle(36, y, 250, 62, rx=6, fill=GRAY_F,
                              stroke=GRAY_S, stroke_width=1.15))
        for j, s in enumerate(assumptions):
            fill = "#2f7d4f" if s.startswith("hp") else INK
            text(d, 50, y + 22 + j * 16, s, 10.5, fill, anchor="start")
        if new:
            text(d, 278, y + 54, "新增", 8.5, "#2f7d4f", anchor="end")
        d.append(dw.Rectangle(296, y, 134, 62, rx=6, fill=BLUE_F,
                              stroke=BLUE_S, stroke_width=1.15))
        text(d, 363, y + 38, goal, 12.5, INK)

    row(rows[0], ["h : p → q", "g : q → r"], "p → r")
    row(rows[1], ["h : p → q", "g : q → r", "hp : p"], "r", new=True)
    row(rows[2], ["h : p → q", "g : q → r", "hp : p"], "q")
    row(rows[3], ["h : p → q", "g : q → r", "hp : p"], "p")

    for y, cmd in zip(rows[:-1], ["intro hp", "apply g", "apply h", "exact hp"]):
        arrow(d, 220, y + 62, 220, y + 86)
        label(d, 232, y + 78, cmd, 9.5, INK, anchor="start")

    d.append(dw.Rectangle(36, rows[4], 394, 56, rx=6, fill=GREEN_F,
                          stroke=GREEN_S, stroke_width=1.15))
    text(d, 233, rows[4] + 34, "✓  清单清空，证明完成", 13, "#2f6b45")
    emit("d05-states", d)


# ---------------------------------------------------------------- 05 split
def fig_split():
    d = dw.Drawing(420, 250)
    box(d, 210, 12, 200, 48, "A ∧ B", None, BLUE_F, BLUE_S, tsize=15)

    d.append(dw.Line(210, 60, 210, 78, stroke=LINE, stroke_width=1.25))
    d.append(dw.Line(105, 78, 315, 78, stroke=LINE, stroke_width=1.25))
    arrow(d, 105, 78, 105, 104)
    arrow(d, 315, 78, 315, 104)
    label(d, 220, 76, "constructor", 9.5, INK, anchor="start")

    box(d, 105, 104, 170, 50, "A", None, BLUE_F, BLUE_S, tsize=14)
    box(d, 315, 104, 170, 50, "B", None, BLUE_F, BLUE_S, tsize=14)

    arrow(d, 105, 154, 105, 180)
    arrow(d, 315, 154, 315, 180)
    label(d, 115, 172, "exact ha", 9.5, INK, anchor="start")
    label(d, 325, 172, "exact hb", 9.5, INK, anchor="start")

    d.append(dw.Rectangle(20, 190, 380, 46, rx=6, fill=GREEN_F,
                          stroke=GREEN_S, stroke_width=1.15))
    text(d, 210, 219, "两个子目标都关闭，原目标成立", 12.5, "#2f6b45")
    emit("d05-split", d)


# ---------------------------------------------------------------- 06 cases
def fig_cases():
    d = dw.Drawing(420, 286)
    box(d, 210, 10, 180, 44, "h : A ∨ B", None, BLUE_F, BLUE_S, tsize=13)

    d.append(dw.Line(210, 54, 210, 74, stroke=LINE, stroke_width=1.25))
    d.append(dw.Line(110, 74, 310, 74, stroke=LINE, stroke_width=1.25))
    arrow(d, 110, 74, 110, 98)
    arrow(d, 310, 74, 310, 98)
    label(d, 220, 72, "cases h", 9.5, INK, anchor="start")

    for x, assum, cmd in [(110, "ha : A", "Or.inr ha"), (310, "hb : B", "Or.inl hb")]:
        d.append(dw.Rectangle(x - 90, 98, 180, 84, rx=6, fill=GRAY_F,
                              stroke=GRAY_S, stroke_width=1.15))
        text(d, x, 124, assum, 12, "#2f7d4f")
        text(d, x, 146, "目标", 8, MUTED)
        text(d, x, 168, "B ∨ A", 12.5, INK)
        arrow(d, x, 182, x, 208)
        label(d, x + 10, 200, cmd, 9, INK, anchor="start")
        d.append(dw.Rectangle(x - 90, 208, 180, 38, rx=6, fill=GREEN_F,
                              stroke=GREEN_S, stroke_width=1.15))
        text(d, x, 232, "✓ 该支关闭", 10.5, "#2f6b45")

    text(d, 210, 270, "两支都关闭，B ∨ A 成立", 10.5, MUTED)
    emit("d06-cases", d)


# ---------------------------------------------------------------- 06 obtain
def fig_obtain():
    d = dw.Drawing(420, 252)
    box(d, 110, 10, 180, 44, "hm : ∃ a, m = 2a", None, BLUE_F, BLUE_S, tsize=11.5)
    box(d, 310, 10, 180, 44, "hn : ∃ b, n = 2b", None, BLUE_F, BLUE_S, tsize=11.5)

    arrow(d, 110, 54, 110, 88)
    arrow(d, 310, 54, 310, 88)
    label(d, 118, 72, "obtain：取出 a、ha", 8.8, INK, anchor="start")
    label(d, 318, 72, "obtain：取出 b、hb", 8.8, INK, anchor="start")

    box(d, 110, 88, 180, 58, "a : Nat", ["ha : m = 2a"],
        GRAY_F, GRAY_S, tsize=11, ssize=9.5)
    box(d, 310, 88, 180, 58, "b : Nat", ["hb : n = 2b"],
        GRAY_F, GRAY_S, tsize=11, ssize=9.5)

    d.append(dw.Line(110, 146, 110, 166, stroke=LINE, stroke_width=1.25))
    d.append(dw.Line(310, 146, 310, 166, stroke=LINE, stroke_width=1.25))
    d.append(dw.Line(110, 166, 310, 166, stroke=LINE, stroke_width=1.25))
    arrow(d, 210, 166, 210, 182)
    label(d, 220, 164, "exact：用 a + b 作见证", 8.8, INK, anchor="start")

    box(d, 210, 182, 300, 52, "∃ c, m + n = 2c", ["见证 c = a + b"],
        GREEN_F, GREEN_S, tsize=12.5, ssize=9.5)
    emit("d06-obtain", d)


# ---------------------------------------------------------------- 06 induction
def fig_induction():
    d = dw.Drawing(420, 302)
    box(d, 210, 10, 180, 44, "0 + n = n", None, BLUE_F, BLUE_S, tsize=13)

    d.append(dw.Line(210, 54, 210, 74, stroke=LINE, stroke_width=1.25))
    d.append(dw.Line(110, 74, 310, 74, stroke=LINE, stroke_width=1.25))
    arrow(d, 110, 74, 110, 98)
    arrow(d, 310, 74, 310, 98)
    label(d, 220, 72, "induction n", 9.5, INK, anchor="start")

    for x in (110, 310):
        d.append(dw.Rectangle(x - 90, 98, 180, 124, rx=6, fill=GRAY_F,
                              stroke=GRAY_S, stroke_width=1.15))
        d.append(dw.Line(x - 78, 134, x + 78, 134, stroke="#dde4eb", stroke_width=1))

    text(d, 110, 122, "n = 0", 11.5, INK, bold=True)
    text(d, 110, 152, "目标", 8, MUTED)
    text(d, 110, 172, "0 + 0 = 0", 10.5, INK)
    text(d, 110, 202, "rfl", 9, "#2f6b45", family=MONO)

    text(d, 310, 122, "n → n + 1", 11.5, INK, bold=True)
    text(d, 310, 148, "ih : 0 + n = n", 9, "#2f7d4f")
    text(d, 310, 168, "目标", 8, MUTED)
    text(d, 310, 186, "0 + (n + 1) = n + 1", 9.5, INK)
    text(d, 310, 208, "rw [Nat.add_succ, ih]", 8, "#2f6b45", family=MONO)

    arrow(d, 110, 222, 110, 238)
    arrow(d, 310, 222, 310, 238)
    d.append(dw.Rectangle(20, 238, 180, 36, rx=6, fill=GREEN_F,
                          stroke=GREEN_S, stroke_width=1.15))
    d.append(dw.Rectangle(220, 238, 180, 36, rx=6, fill=GREEN_F,
                          stroke=GREEN_S, stroke_width=1.15))
    text(d, 110, 261, "✓ 基例关闭", 10.5, "#2f6b45")
    text(d, 310, 261, "✓ 归纳步关闭", 10.5, "#2f6b45")
    text(d, 210, 292, "两支都关闭，0 + n = n 成立", 10.5, MUTED)
    emit("d06-induction", d)


# ---------------------------------------------------------------- 04 and swap
def fig_and_swap():
    d = dw.Drawing(420, 205)
    for x, head, rows, fill, stroke in [
        (40, "h : A ∧ B", ["h.1 : A", "h.2 : B"], BLUE_F, BLUE_S),
        (240, "B ∧ A", ["B", "A"], GREEN_F, GREEN_S),
    ]:
        d.append(dw.Rectangle(x, 50, 140, 110, rx=6, fill=fill,
                              stroke=stroke, stroke_width=1.15))
        text(d, x + 70, 72, head, 12, INK, bold=True)
        d.append(dw.Line(x + 10, 82, x + 130, 82, stroke="#dde4eb", stroke_width=1))
        text(d, x + 70, 106, rows[0], 10.5, INK)
        text(d, x + 70, 142, rows[1], 10.5, INK)

    arrow(d, 180, 106, 240, 142)
    arrow(d, 180, 142, 240, 106)
    label(d, 198, 118, "h.1", 9, INK)
    label(d, 222, 132, "h.2", 9, INK)
    text(d, 210, 190, "拆开，再按相反顺序打包", 10.5, MUTED)
    emit("d04-and", d)


# ---------------------------------------------------------------- 08 rintro
def fig_rintro():
    d = dw.Drawing(420, 220)
    box(d, 210, 12, 260, 46, "¬ ∃ n, Even n ∧ Odd n", None, BLUE_F, BLUE_S, tsize=13)

    arrow(d, 210, 58, 145, 100)
    arrow(d, 210, 58, 335, 100)
    label(d, 220, 78, "rintro：一次拆三层", 9.5, INK, anchor="start")

    d.append(dw.Rectangle(30, 100, 230, 86, rx=6, fill=GRAY_F,
                          stroke=GRAY_S, stroke_width=1.15))
    text(d, 44, 124, "n : Nat", 10.5, INK, anchor="start")
    text(d, 44, 146, "hn : Even n", 10.5, INK, anchor="start")
    text(d, 44, 168, "ho : Odd n", 10.5, INK, anchor="start")

    d.append(dw.Rectangle(280, 100, 110, 86, rx=6, fill=BLUE_F,
                          stroke=BLUE_S, stroke_width=1.15))
    text(d, 335, 124, "目标", 8, MUTED)
    text(d, 335, 154, "False", 13, INK)
    text(d, 210, 210, "等价于先 intro，再 obtain 拆三层", 10, MUTED)
    emit("d08-rintro", d)


# ---------------------------------------------------------------- 10 names
def fig_names():
    d = dw.Drawing(420, 210)
    d.append(dw.Rectangle(30, 30, 220, 110, rx=8, fill="#fafbfc",
                          stroke="#b9c6d4", stroke_width=1.2, stroke_dasharray="5,4"))
    text(d, 44, 50, "namespace IrrationalTwo", 9, MUTED, anchor="start")
    box(d, 140, 68, 160, 44, "even_or_odd", None, GREEN_F, GREEN_S, tsize=12)

    box(d, 345, 68, 130, 44, "IrrationalTwo.", ["even_or_odd"],
        BLUE_F, BLUE_S, tsize=9.5, ssize=9.5)

    arrow(d, 220, 90, 280, 90)
    label(d, 250, 82, "补前缀", 9, INK)
    text(d, 210, 178, "命名空间内写短名，外面写全名", 10.5, MUTED)
    text(d, 210, 196, "open 之后可以在外面继续写短名", 9.5, MUTED)
    emit("d10-names", d)


# ---------------------------------------------------------------- 11 axioms
def fig_axioms():
    d = dw.Drawing(440, 236)
    cols = [
        (70, "干净证明", ["propext", "Classical.choice", "Quot.sound"], "3 条", GREEN_F, GREEN_S),
        (220, "sorry", ["sorryAx", "…"], "多一条", RED_F, RED_S),
        (370, "native_decide", ["Lean.ofReduceBool", "Lean.trustCompiler", "…"], "多两条", AMBER_F, AMBER_S),
    ]
    for x, head, rows, foot, fill, stroke in cols:
        text(d, x, 28, head, 11, INK, bold=True)
        d.append(dw.Rectangle(x - 65, 40, 130, 150, rx=6, fill=fill,
                              stroke=stroke, stroke_width=1.15))
        for i, s in enumerate(rows):
            text(d, x, 70 + i * 26, s, 8.8, INK)
        text(d, x, 168, foot, 9.5, MUTED)
    text(d, 220, 216, "清单越短，信任越少；多一个名字就多一份假设", 10, MUTED)
    emit("d11-axioms", d)


if __name__ == "__main__":
    fig_inductive()
    fig_rcases()
    fig_layers()
    fig_exists()
    fig_clash()
    fig_chain()
    fig_loop()
    fig_sort()
    fig_states()
    fig_split()
    fig_cases()
    fig_obtain()
    fig_induction()
    fig_and_swap()
    fig_rintro()
    fig_names()
    fig_axioms()
