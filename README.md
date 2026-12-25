# √2 是无理数 · Lean 4 教程

一个面向初学者的中文教程：从 **类型即命题** 讲到 **无限递降**，完整走一遍 $\sqrt{2}$ 无理性的形式化证明。

在线阅读：**https://akkaze.github.io/sqrt2-irrational/**

## 讲什么

1. **语言直觉**：Curry–Howard 同构、形式化证明、策略如何拆解目标。
2. **数学地基**：奇偶性的定义、非奇即偶、奇偶互斥、平方守恒。
3. **核心论证**：平方偶⇒底数偶、强归纳下的无限递降、主定理。

## 证明本身

```lean
theorem sqrt_two_irrational (p q : Nat) (hq : q ≠ 0) : p * p ≠ 2 * (q * q)
```

只依赖 Lean 4 核心库，不需要 Mathlib。所有引理都在 `IrrationalTwo/` 下，按依赖顺序分三个文件：

| 文件 | 内容 |
|---|---|
| `IrrationalTwo/Basic.lean` | `Even` / `Odd` 的定义 |
| `IrrationalTwo/Parity.lean` | 非奇即偶、奇偶互斥、平方保持奇偶 |
| `IrrationalTwo/SqrtTwo.lean` | 关键引理、无限递降、主定理 |
| `IrrationalTwo/Tutorial.lean` | 教程正文引用的示例，保证可编译 |

## 运行

需要 Lean 4（`elan` 管理）与 Typst、D2。

```bash
lake build        # 编译证明
./build.sh        # 编译证明 + 生成站点
```

`build.sh` 会依次完成：Lean 工程编译、Typst 渲染公式与插图、D2 渲染流程图、Markdown 转 HTML。

## 站点是怎么来的

- 正文写在 `content/*.md`，用一套轻量语法；
- 行内公式 `$...$` 与行间公式 `$$...$$` 由 Typst 渲染成 SVG，使用 Typst 数学语法；
- 插图 `src/figures.typ` 用 fletcher 排版，`diagrams/*.d2` 用 D2 绘制；
- 生成脚本 `tools/build_site.py` 负责解析、替换与套模板。

产物直接放在仓库根目录，由 GitHub Pages 提供。

## 许可

代码与文字均可自由使用。
