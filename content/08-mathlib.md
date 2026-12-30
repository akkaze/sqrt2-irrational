# Mathlib 生态写法：rcases 与 rintro

<p class="lede">这两个策略不属于 Lean 4 core，而来自 Mathlib。本项目不用它们，但读别人的代码绕不开——这一章专门讲清楚差别。</p>

## 为什么值得单开一章

Lean 4 自带的内核很小，`intro`、`cases`、`rw` 这些都在里面。而 **Mathlib** 是一个独立的数学库，它在 core 之上又提供了一大批策略：`rcases`、`rintro`、`simp`、`linarith`、`positivity` 等等。

- 本项目==刻意零依赖==：`lakefile.toml` 里没有 `require mathlib`，整个证明只靠 core。
- 但你在 GitHub 上看到的绝大多数 Lean 代码都会 `import Mathlib`，那时 `rcases` 遍地都是。
- 所以这一章的目标不是「用」，而是==「认得、读得懂、必要时能换成本项目的写法」==。

::: note 一句话区别
`rcases` = `obtain` + `cases` 的合体增强版；`rintro` = `intro` + `rcases` 的合体。它们都是**语法糖**，不是新能力。
:::

![rcases 与 rintro 各自把两步合成一条命令](assets/d08-rcases.svg)

- 上半：`obtain` 拆存在、`cases` 分情况，两步合成一条 `rcases`。
- 下半：`intro` 搬前提、`rcases` 拆结构，两步合成一条 `rintro`。
- 右边的新名字只是语法糖，能力与左边两步完全等价。
- 读别人代码时认得出来，需要时拆回两行 core 写法即可。

## rcases：一次拆到底

**一句话**：`obtain` 的增强版，一次拆开多层存在、合取与析取，还能按分支写。

**用法**：`rcases h with ⟨a, ha⟩ | ⟨b, hb⟩`。

**机制**：

- `|` 分隔析取的分支，`⟨⟩` 逐层剥开嵌套结构；
- 可以一路拆到需要的原子事实，不必写中间的临时名字；
- 每支作用域独立，==不同分支可以用同一个名字==。

**对照**：

```lean
-- Mathlib 写法
rcases even_or_odd n with hn | hn
· exact hn
· exact (even_ne_odd h (odd_mul_self hn)).elim

-- 本项目（core）的等价写法
cases even_or_odd n with
| inl hn => exact hn
| inr hn => exact (even_ne_odd h (odd_mul_self hn)).elim
```

- 第一行同时完成了「按 `∨` 分两支」和「两支都取名为 `hn`」，比 `cases` 紧凑。
- 拆存在时更明显：`rcases h with ⟨k, hk⟩` 等价于 `obtain ⟨k, hk⟩ := h`。
- 嵌套结构也能一步到底：`rcases h with ⟨a, ⟨b, hb⟩⟩` 一次剥两层。
- 纸面上说「分两种情形」；Lean 里就是 `rcases h with` 后面按分支各写一个名字，core 里是 `cases h with` 加 `inl` 与 `inr` 两支——`rcases` 是 `obtain` 与 `cases` 的合体，不是新能力。
- 纸面上说「先把这个存在拆开」；Lean 里就是 `rcases h with ⟨k, hk⟩`，等于 `obtain ⟨k, hk⟩ := h`——尖括号模式逐层剥开依赖对。

## rintro：引入即解构

**一句话**：`intro` 与 `rcases` 合体，一边搬前提一边拆结构。

**用法**：`rintro ⟨p, hp⟩`、`rintro rfl`。

**机制**：

- 目标是 `∀ p, P p → Q` 时，`rintro p hp` 一步完成两步 `intro`；
- 目标是 `∃ p, P p → Q` 时，`rintro ⟨p, hp⟩` 一步取出见证并搬入假设；
- `rintro rfl` 还能顺便把等式代入，省掉一次 `subst`。

**对照**：

```lean
-- Mathlib 写法
rintro ⟨p, hp⟩
-- 本项目写法
obtain ⟨p, hp⟩ := h
```

- 当结论是「存在某个 $p$，使得……」的否定形式时，两者结构一样，只是名字不同。
- 本项目用 `obtain`，因为它属于 core，且在 `have` 内部同样能用。
- 纸面上说「任取 $p$，再设它满足……」；Lean 里就是 `rintro p hp`，等于两步 `intro`——引入与解构做成了一条命令。
- 纸面上说「设 $p = a$，直接代进去」；Lean 里就是 `rintro rfl`，core 里要一次 `subst`——等式模式顺便完成代入。

最小例子——证明不存在既偶又奇的数：

```lean
-- Mathlib 写法：rintro 一次完成 intro + obtain
example : ¬ (∃ n, Even n ∧ Odd n) := by
  rintro ⟨n, hn, ho⟩
  exact odd_not_even ho hn
```

```lean
-- 本项目 core 写法
example : ¬ (∃ n, Even n ∧ Odd n) := by
  intro h
  obtain ⟨n, hn, ho⟩ := h
  exact odd_not_even ho hn
```

- 上面是 Mathlib 写法，下面是 core 写法，两段证的是同一个命题。
- `rintro ⟨n, hn, ho⟩` 一条命令做三件事：`intro` 搬进假设、`obtain` 拆存在、再拆合取。
- core 里没有 `rintro`，只能拆成 `intro h` 与 `obtain ⟨n, hn, ho⟩ := h` 两步。
- 两种写法最后的收尾相同，都是把 `hn : Even n` 与 `ho : Odd n` 交给 `odd_not_even`。

![rintro 把「引入存在假设」和「拆三层」压成一条命令](assets/d08-rintro.svg)

- 图里三个小框 `n`、`hn`、`ho` 就是模式拆出来的三个名字，名字由你起。
- 模式顺序必须与 `∃ n, Even n ∧ Odd n` 的分量顺序一致，顺序错了会得到类型不匹配。
- 纸面上说「反设存在这样的 $n$，设它既偶又奇」；Lean 里就是 `rintro ⟨n, hn, ho⟩`。

## 常用 Mathlib 策略与 core 对照

读别人代码时，这张表最实用：

| Mathlib 写法 | core 里的等价做法 | 说明 |
|---|---|---|
| `rcases` | `obtain` / `cases` | 增强解构 |
| `rintro` | `intro` + `obtain` | 引入并解构 |
| `simp` | 一串 `rw` + `rfl` | 自动化化简，本项目手工写 |
| `linarith` | `omega`（线性部分） | 线性算术 |
| `norm_num` | `decide` / `omega` | 数值计算 |
| `exact_mod_cast` | 显式 `Nat` 与 `Int` 转换 | 类型转换 |
| `positivity` | 手写不等式 | 证明「这个式子为正」 |

- `simp` 是最常见的：它一次尝试大量重写规则，==方便但不可控==——同一个 `simp` 在不同 Mathlib 版本下可能给出不同结果。
- 本项目的等量替换全部手写 `rw`，好处是每一步都能指出来「用的是哪条引理」。
- `omega` 是少数既在 core、又能自动化的策略，所以本项目可以放心用它。
- 纸面上说「这个式子化简一下」；Lean 里就是 `simp`，约等于一串 `rw` 加 `rfl`——自动重写，方便但不可控。

## 如果要用 Mathlib

在自己的项目里启用只需两步：

```toml
-- lakefile.toml
require mathlib from git
  "https://github.com/leanprover-community/mathlib4"
```

```lean
-- 文件开头
import Mathlib
```

- 第一个块写进 `lakefile.toml`：`require` 声明依赖，`from git` 表示从仓库拉取。
- 第二个块写进任何要用 Mathlib 的 `.lean` 文件开头：`import Mathlib` 一次性载入整库。
- 两步缺一不可：只写 `require` 而忘了 `import`，文件里仍然找不到 Mathlib 的名字。

代价也很明确：

- **编译时间**：完整 Mathlib 首次构建以小时计，缓存下载也有几个 GB。
- **版本绑定**：`rcases`、`simp` 的行为会随 Mathlib 版本变化，一年后可能编译不过。
- **审计成本**：依赖越多，`#print axioms` 的追溯链越长。

正因如此，这份教程的主证明坚持零依赖：==一条 `rw` 能说清楚的事，不必交给 `simp` 去猜==。

生态写法看完了。<a href="09-lean-basics.html">下一章</a>回到具体代码：一段定理由哪几个部件组成，报错该怎么读。
