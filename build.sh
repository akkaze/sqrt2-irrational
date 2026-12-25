#!/usr/bin/env bash
# Build the proof into per-page SVG plus a GitHub Pages index.
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p public/pages
rm -f public/pages/*.svg

typst compile --format svg src/proof.typ "public/pages/p{p}.svg"
typst compile src/proof.typ public/proof.pdf

python3 - <<'PY'
import glob, os, re

pages = sorted(
    glob.glob("public/pages/p*.svg"),
    key=lambda p: int(re.search(r"p(\d+)\.svg$", p).group(1)),
)
cards = "\n".join(
    f'''      <figure class="page">
        <img src="pages/{os.path.basename(p)}" alt="第 {i + 1} 页" loading="lazy">
        <figcaption>{i + 1} / {len(pages)}</figcaption>
      </figure>'''
    for i, p in enumerate(pages)
)

html = f'''<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>√2 是无理数 · Lean 4 证明与逐符号解读</title>
<meta name="description" content="用 Lean 4 core 证明 √2 无理：代码、公式、自然语言三栏对照，图示贯穿全文。">
<style>
  :root {{
    --ink: #1b2430;
    --muted: #5c6b7a;
    --line: #d8dee6;
    --accent: #1f4e79;
    --bg: #eef1f5;
    --card: #ffffff;
  }}
  * {{ box-sizing: border-box; }}
  body {{
    margin: 0;
    background: var(--bg);
    color: var(--ink);
    font-family: "Noto Serif CJK SC", "Source Han Serif SC", Georgia, serif;
    line-height: 1.7;
  }}
  header {{
    padding: 56px 24px 40px;
    text-align: center;
    background: linear-gradient(180deg, #ffffff 0%, var(--bg) 100%);
    border-bottom: 1px solid var(--line);
  }}
  h1 {{
    margin: 0 0 10px;
    font-size: clamp(26px, 4.4vw, 42px);
    letter-spacing: .02em;
    color: var(--accent);
  }}
  .sub {{ margin: 0; color: var(--muted); font-size: 15px; }}
  .meta {{
    margin-top: 18px;
    display: flex; flex-wrap: wrap; gap: 10px; justify-content: center;
    font-size: 13px; color: var(--muted);
  }}
  .meta span {{ border: 1px solid var(--line); border-radius: 999px; padding: 4px 12px; background: #fff; }}
  .meta a {{ color: var(--accent); text-decoration: none; border-bottom: 1px solid currentColor; }}
  main {{ max-width: 900px; margin: 0 auto; padding: 36px 20px 80px; }}
  .page {{
    margin: 0 0 26px;
    background: var(--card);
    border: 1px solid var(--line);
    border-radius: 6px;
    box-shadow: 0 1px 2px rgba(27, 36, 48, .06), 0 10px 28px rgba(27, 36, 48, .05);
    padding: 6px 6px 0;
  }}
  .page img {{ display: block; width: 100%; height: auto; aspect-ratio: 210 / 297; }}
  .page figcaption {{
    padding: 6px 4px 8px;
    text-align: right;
    font-size: 12px;
    color: var(--muted);
    font-family: ui-monospace, "DejaVu Sans Mono", monospace;
  }}
  footer {{
    max-width: 900px; margin: 0 auto; padding: 0 20px 60px;
    font-size: 13px; color: var(--muted); text-align: center;
  }}
  .top {{
    position: fixed; right: 18px; bottom: 18px;
    width: 42px; height: 42px; border-radius: 50%;
    display: grid; place-items: center;
    background: var(--accent); color: #fff; text-decoration: none;
    box-shadow: 0 6px 18px rgba(31, 78, 121, .35);
    font-size: 18px;
  }}
  @media print {{
    header, footer, .top, figcaption {{ display: none; }}
    body {{ background: #fff; }}
    .page {{ border: 0; box-shadow: none; margin: 0; page-break-after: always; }}
  }}
</style>
</head>
<body>
<header>
  <h1>√2 是无理数</h1>
  <p class="sub">Lean 4 core 证明 · 逐符号解读 · 公式 / 代码 / 自然语言三栏对照</p>
  <div class="meta">
    <span>Lean 4.7 core（无 Mathlib）</span>
    <span>公理：propext · Classical.choice · Quot.sound</span>
    <a href="https://github.com/akkaze/sqrt2-irrational">源码</a>
    <a href="proof.pdf">PDF</a>
  </div>
</header>

<main>
{cards}
</main>

<footer>
  由 Typst 渲染为逐页 SVG，直接嵌入本页；正文与图表均为矢量。
</footer>
<a class="top" href="#" aria-label="返回顶部">↑</a>
</body>
</html>
'''
open("public/index.html", "w", encoding="utf-8").write(html)
print(f"index.html: {len(pages)} pages")
PY

touch public/.nojekyll
echo "done"
