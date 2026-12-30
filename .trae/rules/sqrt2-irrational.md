# sqrt2-irrational 教程站点：硬约束

适用于 `/home/zhengankun/tmp/sqrt2-irrational`（GitHub Pages 站点 + Lean 4 工程同仓）以及它的排版源缓存库。改内容、改样式、发布前都要对照本文件。

## 仓库与路径

- 站点仓库：`/home/zhengankun/tmp/sqrt2-irrational`，`main` 分支根目录即 Pages 源，线上 https://akkaze.github.io/sqrt2-irrational/
- 排版源不在站点仓库里，在缓存库 `/home/zhengankun/.cache/sqrt2-irrational`：
  - `src/figures.typ`（26 张 fletcher 图）、`src/_math_block.typ`、`src/_math_inline.typ`（构建时生成）
  - `diagrams/*.d2`（8 张 d2 图）
  - `figures/make_figures.py` + `figures/*.svg`（17 张 drawsvg 图，构建时复制进 `assets/`）
  - `tools/build_site.py`、`build.sh`
- 站点仓库 `.gitignore` 忽略 `src/ tools/ diagrams/ build.sh`；仓库里只留构建产物（HTML + `assets/*.svg`）
- 缓存库已挂远端，分支推送到站点仓库的 `sources` 分支：`git push origin master:sources`。要在别处取回源文件，用 `git fetch origin sources && git worktree add ../sqrt2-src sources`
- 改图/改公式/改渲染器 → 改缓存库并在缓存库 `git commit`；改正文 → 改站点仓库 `content/*.md`
- `404.html` 里的 `var map` 维护历史编号到新编号的跳转，重排章节后要补条目

## 构建

```bash
python3 /home/zhengankun/.cache/sqrt2-irrational/tools/build_site.py
```

- 成功输出形如 `pages=23 block=11 inline=536 figs=26 d2=8 draw=17`；`pages=23` 表示 22 章 + 首页
- 公式是 **Typst 数学语法**，不是 LaTeX（`$p^2 = 2 q^2$`、`$2 mid p$`）；多字母标识符会自动加引号
- 公式与插图先由 Typst 渲染成 SVG 再引用，SVG 内文字已转路径，不依赖字体
- 构建失败时先看 `typst` 报错；`figures.typ` 里 `nb`/`f-b`/`f-g`/`f-p` 辅助定义在文件前部，新增图沿用它们
- drawsvg 图改完后先在缓存库跑 `python3.10 figures/make_figures.py` 重出 `figures/*.svg`，再跑站点构建；`build_site.py` 只负责复制

## 发布

```bash
cd /home/zhengankun/tmp/sqrt2-irrational
git add -A && git commit -m "…"
for i in 1 2 3 4 5; do out=$(git push origin main 2>&1); \
  if echo "$out" | grep -q "main -> main"; then echo PUSH_OK; break; fi; sleep 6; done
```

- remote 必须是 SSH；HTTPS 推送会超时
- Pages 部署有 1–3 分钟延迟，`curl` 验证前先 `sleep 90`
- 验证用带时间戳的 URL：`curl -s "https://akkaze.github.io/sqrt2-irrational/12-roadmap.html?t=$(date +%s%N)"`

## 缓存与版本自检

- 每个页面头部写 `meta name="build"`（构建时间戳），`version.json` 存同一时间戳
- `assets/site.js` 比对两者，不一致就带 `?bust=` 重载一次——用户看到旧版时优先怀疑这里
- **改 `site.css` / `site.js` 必须同时把 `build_site.py` 模板里的 `?v=` 版本号升级**，否则浏览器命中旧缓存
- 页面加 `Cache-Control: no-cache` meta

## 站内链接

- 正文里一律用 HTML：`<a href="01-curry-howard.html">上一章</a>`。Markdown 的 `[文字](x.html)` 在 HTML 块里不会被解析（`build_site.py` 的 HTML 块分支虽已过 `inline()`，但混写容易漏）
- 「第 N 章」「上一章」「下一章」这类指代必须挂链接，不能只写编号
- 章节 slug：`content/00-index.md` → `index.html`，其余 `NN-name.md` → `NN-name.html`

## 正文书写约定

- 中文，教程口吻，句子短；先自然语言、再公式、再一处代码
- 强调：`==高亮==`、`!!红!!`、`^^蓝^^`、`%%绿%%`、`**粗体**`、`` `代码` ``
- 行内公式 `$...$`，行间公式独占 `$$...$$`
- 表格单元里不要写裸 `|`，需要时写 `\|`（解析器按未转义竖线切分）
- 「纸面说法」的对照要散落在讲该概念的小节里，**不要再单开 `##` 小节**（表格式的章末对照已被否掉一次）
- 图：优先带节点、带边、边上写策略的 fletcher/d2 图；原 Typst 文档里的图和表要全部保留
- 每个代码块与每张图后面紧跟 2–4 条列表式解读：这段在做什么、关键一步为什么这么写、常见的坑。不要用整段散文代替列表；代码与图紧邻时，代码后给一组、图后再给一组，不能只留一组笼统覆盖两者，解读也不能只是复述代码
- 编译、渲染、排版细节不写进正文

## 章节结构（22 章五部分）

- I 语言：01 类型即命题、02 类型的世界、03 归纳类型与递归、04 联结词与记号
- II 证明：05 证明状态与策略、06 拆与收、07 构造与判定、08 Mathlib 生态、09 代码骨架
- III 工程：10 工程结构、11 证明为什么可信
- IV 应用：12 路线图、13 翻译命题、14 存在与见证、15 非奇即偶、16 奇偶互斥、17 平方与奇偶、18 关键一步、19 无限递降、20 主定理
- V 复盘：21 回头看、22 自己验证
- 首页 `00-index.md` 用五个 `<div class="part">` 块 + 卡片，卡片 `href` 要与实际文件名一致

## 篇幅与拆分

- 手机优先：单章正文约 300–400 行、二级小节不超过 12 个。==内容一多就拆章，不要等写完再回头拆==，也不要用「先塞进这一页」的办法拖过去。
- 拆章优先新增独立一章（编号顺延）：一章一个中心主题，多出来的部分独立成章。拆完同步 `content/NN-*.md` 文件名、`build_site.py` 里的侧栏分组与标题、每页「上一章 / 下一章」链接、`404.html` 的 `var map`、首页卡片、README 的章节表与章节数。
- 二级小节下挂的三级小节控制在 2–4 个；某个小节吞掉半章时，把它提升成新的二级小节，而不是继续往下堆三级。
- 拆章前后各跑一次构建：`pages` 数应加一，并抽查新页与相邻页的侧栏、`s1..sN` 锚点、上下章链接。

## 版式

- 正文 PC 15.6px、手机 16.5px；标题无衬线，正文 Libertinus Serif/思源宋体，代码 Consolas，图内文字仿宋
- 插图 PC 上限 `max-width:min(100%,450px);max-height:470px`
- 侧栏：固定展开、五段分组、组标题 13.5px、短标题取标题冒号前那半截；每页结构必须一致
- 侧栏每章下面挂本章 h2/h3 小节，锚点 id 为 `s1..sN`；当前章默认展开，其他章用 `▸` 手动展开
- 手机端：顶栏收成一行（书名 + 目录按钮），副标题与名言放进抽屉；抽屉是 `.navbody` 的 fixed 形态，**遮罩 `#navmask` 的 z-index 必须低于 `nav.side`（8）**，否则整层遮罩会挡住抽屉内的点击
- 桌面端 `navbody` 在书名下面，视觉顺序仍是书名 → 副标题 → 名言 → 章节

## Lean 工程

- `IrrationalTwo/{Basic,Parity,SqrtTwo,Tutorial}.lean` + `lakefile.toml` + `lean-toolchain`，`lake build` 必须通过
- 证明不允许 `sorry`、不允许自定义公理；正文里的 `#print axioms` 输出要与实际一致
