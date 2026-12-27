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

## 站点是怎么来的

- 正文在 `content/*.md`，每章一篇；
- 公式与插图都是**矢量资源**，放在 `assets/`，随页面一起加载，不依赖任何字体；
- 成品 HTML 直接放在仓库根目录，由 GitHub Pages 提供。

排版源文件不在 `main` 分支上：`src/`（Typst 图与公式模板）、`diagrams/`（d2）、`tools/build_site.py` 都推在 `sources` 分支，`main` 里保存的是成品。取回源文件：

```bash
git fetch origin sources
git worktree add ../sqrt2-src sources
```

站点的书写与发布约定在 `.trae/rules/`，构建流程在 `.trae/skills/`。

## 许可

代码与文字均可自由使用。
