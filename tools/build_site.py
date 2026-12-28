#!/usr/bin/env python3
"""把 content/*.md 编译成教程站点（Markdown 正文 + Typst 渲染的公式与插图）。

约定：
  行内公式  $...$     -> assets/eqi-N.svg
  行间公式  $$...$$   -> assets/eqb-N.svg
  插图      src/figures.typ 逐页导出 -> assets/fig-N.svg
公式内容是 Typst 数学语法，不是 LaTeX。
"""

import html
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path("/home/zhengankun/tmp/sqrt2-irrational")  # 站点仓库根（构建产物输出处）
CONTENT = ROOT / "content"
ASSETS = ROOT / "assets"
CACHE = Path("/home/zhengankun/.cache/sqrt2-irrational")
SRC = CACHE / "src"
TYPST = shutil.which("typst") or str(Path.home() / ".cargo/bin/typst")
D2 = shutil.which("d2") or str(Path.home() / ".local/bin/d2")
D2_FONT = str(Path.home() / ".fonts/simhei.ttf")

LEAN_KEYWORDS = {
    "theorem", "lemma", "def", "abbrev", "example", "import", "namespace", "end",
    "section", "variable", "open", "by", "fun", "let", "have", "show", "from",
    "match", "with", "if", "then", "else", "do", "return", "structure", "class",
    "instance", "where", "mutual", "partial", "deriving", "noncomputable",
    "private", "protected", "export", "attribute", "set_option", "macro", "syntax",
    "elab", "rfl", "at", "using", "induction", "cases", "rcases", "obtain", "intro",
    "intros", "exact", "apply", "refine", "constructor", "simp", "rw", "rewrite",
    "unfold", "decide", "omega", "linarith", "norm_num", "ring", "calc", "sorry",
    "admit", "contradiction", "exfalso", "assumption", "trivial", "generalize",
    "specialize", "subst", "rename_i", "next", "case", "all_goals", "any_goals",
    "first", "try", "repeat", "simpa", "field_simp", "positivity", "gcongr",
    "rintro", "apply?", "exact?", "linarith", "norm_num",
}


def lean_highlight(code: str) -> str:
    out, i, n = [], 0, len(code)
    while i < n:
        if code.startswith("--", i):
            j = code.find("\n", i)
            j = n if j < 0 else j
            out.append(f'<span class="c">{html.escape(code[i:j])}</span>')
            i = j
        elif code.startswith("/-", i):
            depth, j = 1, i + 2
            while j < n and depth:
                if code.startswith("/-", j):
                    depth, j = depth + 1, j + 2
                elif code.startswith("-/", j):
                    depth, j = depth - 1, j + 2
                else:
                    j += 1
            out.append(f'<span class="c">{html.escape(code[i:j])}</span>')
            i = j
        elif code[i] == '"':
            j = i + 1
            while j < n and code[j] != '"':
                j += 2 if code[j] == "\\" else 1
            j = min(j + 1, n)
            out.append(f'<span class="s">{html.escape(code[i:j])}</span>')
            i = j
        elif code[i].isalpha() or code[i] == "_":
            j = i
            while j < n and (code[j].isalnum() or code[j] in "_'!?"):
                j += 1
            word = code[i:j]
            if word in LEAN_KEYWORDS:
                out.append(f'<span class="k">{word}</span>')
            elif word[:1].isupper():
                out.append(f'<span class="t">{word}</span>')
            else:
                out.append(html.escape(word))
            i = j
        elif code[i].isdigit():
            j = i
            while j < n and code[j].isdigit():
                j += 1
            out.append(f'<span class="n">{code[i:j]}</span>')
            i = j
        else:
            out.append(html.escape(code[i]))
            i += 1
    return "".join(out)


D2_FONT_CSS = (
    '<style>text,text.text,text.text-bold,text.text-italic{'
    'font-family:FangSong,STFangsong,"FangSong_GB2312","仿宋","Noto Serif CJK SC",'
    '"Source Han Serif SC",serif !important}</style>'
)


def inject_d2_font(path: Path):
    svg = path.read_text(encoding="utf-8")
    i = svg.find(">", svg.find("<svg")) + 1
    path.write_text(svg[:i] + D2_FONT_CSS + svg[i:], encoding="utf-8")


def render_typst(typ_path: Path, out_pattern: str):
    res = subprocess.run([TYPST, "compile", "--format", "svg", str(typ_path), out_pattern],
                         capture_output=True, text=True)
    if res.returncode != 0:
        sys.stderr.write(res.stderr)
        raise SystemExit(f"typst 渲染失败：{typ_path.name}")


def quote_idents(expr: str) -> str:
    """兼容 LaTeX 风格的写法；Typst 数学里多字母标识符要加引号。"""
    expr = re.sub(r"\\([a-zA-Z]+)", r"\1", expr)
    for a, b in (("cdot", "dot"), ("neq", "!="), ("ne", "!="), ("leq", "<="), ("le", "<="), ("geq", ">="), ("ge", ">="),
                 ("to", "->"), ("rightarrow", "->"), ("leftrightarrow", "<->"), ("iff", "<==>")):
        expr = re.sub(rf"\b{a}\b", b, expr)
    return re.sub(r'(?<![\w."])(Nat|Prop|False|True|Even|Odd)(?![\w."])', r'"\1"', expr)


def build_math(exprs, kind, size, prefix):
    if not exprs:
        return
    lines = [
        "#set page(width: auto, height: auto, margin: 1.5pt)",
        f"#set text(size: {size}pt)",
        '#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))',
    ]
    for i, expr in enumerate(exprs):
        if i:
            lines.append("#pagebreak()")
        lines.append(f"$ {quote_idents(expr)} $")
    path = SRC / f"_math_{kind}.typ"
    path.write_text("\n".join(lines), encoding="utf-8")
    render_typst(path, str(ASSETS / f"{prefix}-{{p}}.svg"))


class Converter:
    def __init__(self):
        self.blocks = []     # 行间公式
        self.inlines = []    # 行内公式
        self.codes = []      # 代码块
        self.heads = []      # 本页二三级标题 (level, 纯文本)

    @staticmethod
    def plain(text: str) -> str:
        """标题转侧栏文本：去掉行内公式占位与各类标记。"""
        text = re.sub(r"\x00EQI\d+\x00", "", text)
        text = re.sub(r"`([^`]+)`", r"\1", text)
        text = re.sub(r"==|\*\*|!!|\^\^|%%", "", text)
        return text.strip()

    # ---------- 行内 ----------
    def inline(self, text: str) -> str:
        spans = []

        def keep_code(m):
            spans.append(f"<code>{html.escape(m.group(1))}</code>")
            return f"\x00S{len(spans) - 1}\x00"

        text = re.sub(r"`([^`]+)`", keep_code, text)

        def img(m):
            alt, src = m.group(1), m.group(2)
            cap = f"<figcaption>{alt}</figcaption>" if alt else ""
            return (f'<figure><img src="{src}" alt="{html.escape(alt)}" '
                    f'loading="lazy">{cap}</figure>')

        text = re.sub(r"!\[([^\]]*)\]\(([^)]+)\)", img, text)
        text = re.sub(r"\[([^\]]+)\]\(([^)]+)\)",
                      lambda m: f'<a href="{m.group(2)}">{m.group(1)}</a>', text)
        text = re.sub(r"==([^\n]+?)==", r'<span class="hi">\1</span>', text)
        text = re.sub(r"!!([^!\n]+)!!", r'<span class="r">\1</span>', text)
        text = re.sub(r"\^\^([^^\n]+)\^\^", r'<span class="b">\1</span>', text)
        text = re.sub(r"%%([^%\n]+)%%", r'<span class="g">\1</span>', text)
        text = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", text)
        text = re.sub(r"(?<![\w*])\*([^*\n]+)\*(?![\w*])", r"<em>\1</em>", text)

        for i, s in enumerate(spans):
            text = text.replace(f"\x00S{i}\x00", s)
        return text

    # ---------- 块级 ----------
    def convert(self, md: str) -> str:
        def stash_code(m):
            self.codes.append(((m.group(1) or "").strip(), m.group(2)))
            return f"\x00CODE{len(self.codes) - 1}\x00"

        md = re.sub(r"```([\w+-]*)\n(.*?)```", stash_code, md, flags=re.S)

        def stash_block(m):
            self.blocks.append(m.group(1).strip())
            return f"\x00EQB{len(self.blocks) - 1}\x00"

        def stash_inline(m):
            self.inlines.append(m.group(1).strip())
            return f"\x00EQI{len(self.inlines) - 1}\x00"

        md = re.sub(r"\$\$(.+?)\$\$", stash_block, md, flags=re.S)
        md = re.sub(r"(?<![$\w])\$([^$\n]+?)\$", stash_inline, md)

        return self.render(md)

    def render(self, md: str) -> str:
        lines = md.split("\n")
        out, para, stack = [], [], []
        i = 0

        def flush():
            nonlocal para
            if not para:
                return
            text = " ".join(para).strip()
            html_text = self.inline(text)
            if html_text.startswith("<figure>") and html_text.endswith("</figure>"):
                close_lists()
                out.append(html_text)
            else:
                out.append(f"<p>{html_text}</p>")
            para = []

        def close_lists(to=0):
            while len(stack) > to:
                out.append(f"</{stack.pop()}>")

        while i < len(lines):
            raw = lines[i]
            line = raw.strip()

            if not line:
                flush()
                i += 1
                continue

            m = re.fullmatch(r"\x00CODE(\d+)\x00", line)
            if m:
                flush()
                close_lists()
                lang, body = self.codes[int(m.group(1))]
                code = lean_highlight(body.rstrip("\n")) if lang.lower() == "lean" \
                    else html.escape(body.rstrip("\n"))
                out.append(f'<pre data-lang="{lang}"><code>{code}</code></pre>')
                i += 1
                continue

            if line in ("---", "***"):
                flush()
                close_lists()
                out.append("<hr>")
                i += 1
                continue

            m = re.match(r"^(#{1,4})\s+(.*)$", line)
            if m:
                flush()
                close_lists()
                lv = len(m.group(1))
                text = m.group(2)
                hid = ""
                if lv in (2, 3):
                    self.heads.append((lv, self.plain(text)))
                    hid = f' id="s{len(self.heads)}"'
                out.append(f"<h{lv}{hid}>{self.inline(text)}</h{lv}>")
                i += 1
                continue

            m = re.match(r"^:::\s*(note|warn)?\s*(.*)$", line)
            if m:
                flush()
                close_lists()
                kind = m.group(1) or "note"
                title = m.group(2).strip()
                body = []
                i += 1
                while i < len(lines) and lines[i].strip() != ":::":
                    body.append(lines[i])
                    i += 1
                i += 1
                cls = "note warn" if kind == "warn" else "note"
                head = f"<b>{self.inline(title)}</b>" if title else ""
                inner = self.render("\n".join(body))
                out.append(f'<aside class="{cls}">{head}{inner}</aside>')
                continue

            if line.startswith(">"):
                flush()
                close_lists()
                buf = []
                while i < len(lines) and lines[i].strip().startswith(">"):
                    buf.append(lines[i].strip()[1:].strip())
                    i += 1
                out.append(f"<blockquote><p>{self.inline(' '.join(buf))}</p></blockquote>")
                continue

            if line.startswith("|") and i + 1 < len(lines) and \
                    re.match(r"^\|[\s:|-]+\|$", lines[i + 1].strip()):
                flush()
                close_lists()

                def cells(row: str):
                    row = row.strip()
                    if row.startswith("|"):
                        row = row[1:]
                    if row.endswith("|") and not row.endswith("\\|"):
                        row = row[:-1]
                    return [c.replace("\\|", "|").strip()
                            for c in re.split(r"(?<!\\)\|", row)]

                head = cells(line)
                i += 2
                rows = []
                while i < len(lines) and lines[i].strip().startswith("|"):
                    rows.append(cells(lines[i]))
                    i += 1
                ths = "".join(f"<th>{self.inline(c)}</th>" for c in head)
                trs = "".join("<tr>" + "".join(f"<td>{self.inline(c)}</td>" for c in r) + "</tr>"
                              for r in rows)
                out.append(f"<table><thead><tr>{ths}</tr></thead><tbody>{trs}</tbody></table>")
                continue

            m = re.match(r"^(\d+)\.\s+(.*)$", line)
            if m:
                flush()
                if not stack or stack[-1] != "ol":
                    close_lists()
                    out.append("<ol>")
                    stack.append("ol")
                out.append(f"<li>{self.inline(m.group(2))}</li>")
                i += 1
                continue

            m = re.match(r"^[-*]\s+(.*)$", line)
            if m:
                flush()
                if not stack or stack[-1] != "ul":
                    close_lists()
                    out.append("<ul>")
                    stack.append("ul")
                out.append(f"<li>{self.inline(m.group(1))}</li>")
                i += 1
                continue

            if line.startswith("<"):
                flush()
                close_lists()
                buf = []
                while i < len(lines) and lines[i].strip():
                    buf.append(lines[i])
                    i += 1
                out.append("\n".join(self.inline(l) for l in buf))
                continue

            para.append(line)
            i += 1

        flush()
        close_lists()
        return "\n".join(out)


PAGE = """<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{page_title}</title>
<meta name="description" content="用 Lean 4 逐步证明 √2 不是有理数的中文教程。">
<meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
<meta name="build" content="{build}">
<link rel="stylesheet" href="assets/site.css?v=20261226d">
</head>
<body>
<div id="bar"></div>
<div class="wrap">
<nav class="side">
  <a class="brand" href="index.html">√2 是无理数</a>
  <button class="navbtn" type="button" aria-expanded="false" aria-controls="navbody">目录 ▾</button>
  <div class="navbody" id="navbody">
  <div class="drawer-head"><span>目录</span><button class="drawer-close" type="button" aria-label="关闭目录">×</button></div>
  <div class="sub">Lean 4 证明 · 循序渐进的教程</div>
  <div class="quote">「数学存于万物之中。」<span class="who">毕达哥拉斯</span></div>
  {nav}
  <div class="foot">
    <a href="https://github.com/akkaze/sqrt2-irrational">源代码</a><br>
    <a href="https://github.com/akkaze/sqrt2-irrational#readme">如何运行</a>
  </div>
  </div>
</nav>
<main>
<article>
{body}
</article>
<nav class="pager">{prev}{next}</nav>
</main>
</div>
<div id="navmask"></div>
<script src="assets/site.js?v=20261226d"></script>
</body>
</html>
"""


def main():
    import json as _json, time as _time
    build_id = str(int(_time.time()))

    ASSETS.mkdir(exist_ok=True)
    for old in ASSETS.glob("*.svg"):
        old.unlink()

    files = sorted(CONTENT.glob("*.md"))
    if not files:
        raise SystemExit("content/ 没有 Markdown")

    pages, conv = [], Converter()
    for f in files:
        raw = f.read_text(encoding="utf-8")
        m = re.search(r"^#\s+(.+)$", raw, re.M)
        title = m.group(1).strip() if m else f.stem
        slug = "index" if f.stem.startswith("00-") else f.stem
        conv.heads = []
        body = conv.convert(raw)
        pages.append((slug, title, body, list(conv.heads)))

    # 占位符里的编号就是全局公式序号
    def fix_eq(body):
        body = re.sub(r"\x00EQB(\d+)\x00",
                      lambda m: f'<div class="eqb"><img src="assets/eqb-{int(m.group(1)) + 1}.svg" alt="公式"></div>',
                      body)
        body = re.sub(r"\x00EQI(\d+)\x00",
                      lambda m: f'<img class="eqi" src="assets/eqi-{int(m.group(1)) + 1}.svg" alt="公式">',
                      body)
        return body

    build_math(conv.blocks, "block", 12.5, "eqb")
    build_math(conv.inlines, "inline", 11.0, "eqi")

    if (SRC / "figures.typ").exists():
        render_typst(SRC / "figures.typ", str(ASSETS / "fig-{p}.svg"))
    figs = len(list(ASSETS.glob("fig-*.svg")))
    d2s = 0
    for src in sorted((CACHE / "diagrams").glob("*.d2")):
        out = ASSETS / (src.stem + ".svg")
        cmd = [D2, str(src), str(out), "--layout", "tala", "--pad", "8",
               "--font-regular", D2_FONT, "--font-bold", D2_FONT,
               "--font-semibold", D2_FONT, "--font-italic", D2_FONT,
               "--theme", "0", "--dark-theme", "0"]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            sys.stderr.write(res.stderr)
            raise SystemExit(f"d2 渲染失败：{src.name}")
        inject_d2_font(out)
        d2s += 1

    drawsvg_figs = 0
    for src in sorted((CACHE / "figures").glob("*.svg")):
        shutil.copyfile(src, ASSETS / src.name)
        drawsvg_figs += 1

    total = len(pages)
    for idx, (slug, title, body, _heads) in enumerate(pages):
        body = fix_eq(body)

        def _link(item):
            _s, _t, _b, _h = item
            short = _t.split("：")[0].split(":")[0]
            cur = _s == slug
            cls = "on" if cur else ""
            if not _h:
                return (f'<li class="pg"><div class="pgrow">'
                        f'<a class="{cls}" href="{_s}.html">{short}</a></div></li>')
            subs = []
            for k, (lv, _txt) in enumerate(_h, 1):
                href = f"#s{k}" if cur else f"{_s}.html#s{k}"
                subs.append(f'<li class="lv{lv}"><a href="{href}">{html.escape(_txt)}</a></li>')
            return (f'<li class="pg has-sub{" open" if cur else ""}">'
                    f'<div class="pgrow"><a class="{cls}" href="{_s}.html">{short}</a>'
                    f'<button class="caret" type="button" aria-expanded="{"true" if cur else "false"}" '
                    f'aria-label="展开 {html.escape(short)} 的子章节"></button></div>'
                    f'<ol class="subs">{"".join(subs)}</ol></li>')

        SECTIONS = [("I · 语言", ("01", "02", "03", "04")),
                    ("II · 证明", ("05", "06", "07", "08", "09")),
                    ("III · 工程", ("10", "11")),
                    ("IV · 应用", ("12", "13", "14", "15", "16", "17", "18", "19", "20")),
                    ("V · 复盘", ("21", "22"))]
        nav = ""
        for grp, nums in SECTIONS:
            items = [p for p in pages if p[0][:2] in nums]
            if not items:
                continue
            nav += (f'<div class="navsec"><div class="grp">{grp}'
                    f'<span class="cnt">{len(items)}</span></div><ol class="pages">'
                    + "".join(_link(p) for p in items) + '</ol></div>')
        prev = (f'<a href="{pages[idx - 1][0]}.html">← {pages[idx - 1][1]}</a>'
                if idx > 0 else '<span class="ph">←</span>')
        nxt = (f'<a href="{pages[idx + 1][0]}.html">{pages[idx + 1][1]} →</a>'
               if idx + 1 < total else '<span class="ph">→</span>')
        escaped = html.escape(title)
        page_title = escaped if slug == "index" else f"{escaped} · √2 是无理数"
        (ROOT / f"{slug}.html").write_text(
            PAGE.format(title=escaped, page_title=page_title, nav=nav, body=body, prev=prev, next=nxt,
                        build=build_id),
            encoding="utf-8")

    (ROOT / ".nojekyll").write_text("", encoding="utf-8")
    import json as _json, time as _time
    (ROOT / "version.json").write_text(
        _json.dumps({"v": build_id}), encoding="utf-8")
    print(f"pages={total} block={len(conv.blocks)} inline={len(conv.inlines)} "
          f"figs={figs} d2={d2s} draw={drawsvg_figs}")


if __name__ == "__main__":
    main()
