---
name: sqrt2-site
description: Edit, build and publish the sqrt2-irrational Lean 4 tutorial site. Use when the user asks to change its pages, figures, formulas, sidebar or styling, or to deploy and verify it on GitHub Pages.
---

# sqrt2-irrational 站点

站点仓库在 `/home/zhengankun/tmp/sqrt2-irrational`，排版源在缓存库 `/home/zhengankun/.cache/sqrt2-irrational`。仓库里只有产物；`src/`、`tools/`、`diagrams/`、`build.sh` 都被 `.gitignore` 忽略。

详细约束（章节结构、版式数值、写作口径）见 `.trae/rules/sqrt2-irrational.md`，改内容前先读它。

## 改哪里

| 想改的东西 | 改哪里 |
|---|---|
| 正文、小节、表格、链接 | `sqrt2-irrational/content/*.md` |
| 插图（fletcher） | 缓存库 `src/figures.typ` |
| 插图（d2） | 缓存库 `diagrams/*.d2` |
| 插图（drawsvg） | 缓存库 `figures/make_figures.py`，用 `python3.10` 跑一次重新出 `figures/*.svg` |
| 侧栏、锚点、模板、代码高亮 | 缓存库 `tools/build_site.py` |
| 颜色、字号、响应式 | `sqrt2-irrational/assets/site.css` |
| 抽屉、展开收起、版本自检 | `sqrt2-irrational/assets/site.js` |

两处都要各自 `git commit`：正文在站点仓库，排版源在缓存库。

## 构建

```bash
python3 /home/zhengankun/.cache/sqrt2-irrational/tools/build_site.py
```

正常输出 `pages=23 block=11 inline=… figs=26 d2=8 draw=17`。数字异常（pages 不是 23、figs 掉到 20 以下、draw 不是 17、inline 大幅减少）说明有页面没进来或公式没渲染，先查再发布。

改过 `site.css` 或 `site.js` 时，必须同步升级 `build_site.py` 模板里的 `?v=` 版本号，否则用户拿到旧缓存。

## 发布与验证

```bash
cd /home/zhengankun/tmp/sqrt2-irrational
git add -A && git commit -m "…"
for i in 1 2 3 4 5; do out=$(git push origin main 2>&1); \
  if echo "$out" | grep -q "main -> main"; then echo PUSH_OK; break; fi; sleep 6; done
sleep 90
curl -s "https://akkaze.github.io/sqrt2-irrational/<page>.html?t=$(date +%s%N)" | grep -o '<目标片段>'
```

remote 必须走 SSH（HTTPS 会超时）。Pages 有 1–3 分钟延迟，`sleep 90` 之后再 curl；验证要带时间戳参数绕过 CDN 缓存。

## 常见破法（都踩过）

- **链接点不动**：正文里写了 Markdown `[文字](x.html)`。改成 `<a href="x.html">文字</a>`。
- **表格串列**：单元里有裸 `|`。写成 `\|`，解析器只按未转义竖线切分。
- **手机端抽屉点不动**：`#navmask` 的 z-index 高于 `nav.side` 的 8，遮罩盖住了抽屉。遮罩留在 7。
- **改了却没生效**：`?v=` 没升级，或页面 `meta name="build"` 与 `version.json` 不一致。先看这两处再怀疑部署。
- **公式报错**：公式是 Typst 数学语法，`\frac`、`\le` 这类 LaTeX 写法要换成 `frac()`、`<=`。
- **HTML 块里的标记不解析**：`<p class="lede">` 这类块会原样输出，里面要写纯文本或手写标签。

## 交互自查清单

发布前在桌面与手机两个宽度各扫一遍：

- 侧栏五段齐全，短标题与文件一一对应，当前章小节默认展开
- 每章 h2/h3 都能从侧栏跳到正确位置（跳转后标题不被顶栏压住）
- 手机顶栏只有一行，抽屉能开、能点、点链接后自动收起
- 图片不超过 `450×470` 的观感上限，手机上不横向溢出
- 页内「第 N 章」「上一章」「下一章」全是可点击的锚点
