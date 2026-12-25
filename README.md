# √2 是无理数 · Lean 4 证明与逐符号解读

用 **Lean 4.7 core**（不依赖 Mathlib）证明 *√2 不是有理数*，并把证明过程拆成
**Lean 代码 / 公式变形 / 自然语言步骤** 三栏对照，逐符号讲解每个 tactic 的用法、机制与常见错误。

在线页面（GitHub Pages，逐页 SVG）：

**https://akkaze.github.io/sqrt2-irrational/**

## 内容结构

- **引言**：奇偶性反证法的整体思路，以及引理依赖全景图
- **策略用法详解**：`rw`、`rfl`、`intro`、`exact`、`cases`、`induction`、`refine`、`have`、`calc`、`decide`、`absurd`、`omega` 各一节
- **概念与记号**：构造子、记号速查、奇偶性引理库
- **主定理**：`sqrt_two_irrational` 的完整证明
- **附录**：Nat 引理清单、纸面词汇对照、如何复核

证明只依赖公理 `propext`、`Classical.choice`、`Quot.sound`。

## 仓库结构

```text
.
├── src/proof.typ      # Typst 源文件（全文）
├── build.sh           # 编译 + 生成页面
└── public/            # GitHub Pages 根目录（构建产物）
    ├── index.html     # 逐页嵌入 SVG 的阅读页
    ├── pages/p*.svg   # 每页一张矢量图
    ├── proof.pdf      # 整本 PDF，供下载与打印
    └── .nojekyll      # 关闭 Jekyll 处理
```

## 构建

需要 [Typst](https://typst.app) 0.13+ 与本机 CJK 字体（`Noto Serif CJK SC` 等）。

```bash
./build.sh
```

脚本会：

1. `typst compile --format svg src/proof.typ "public/pages/p{p}.svg"` 逐页导出矢量图；
2. `typst compile src/proof.typ public/proof.pdf` 生成整本 PDF；
3. 重新生成 `public/index.html`，按页码顺序把 SVG 逐页嵌入。

首次构建时 Typst 会自动下载依赖包 `@preview/fletcher:0.5.8`。

## 为什么用逐页 SVG

Typst 导出的 SVG 会把字形转成路径，**页面不依赖访问者本地字体**，中文与数学符号在任何设备上都能正确显示；同时全文保持矢量，缩放与打印都不失真。整站约 11 MB，图片均为 `loading="lazy"` 按需加载。
