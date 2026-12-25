// 教程插图：每页一张，导出为 assets/fig-N.svg
// 统一用 grid 排卡片，保证宽高比在 0.9–1.8 之间，PC 与手机都能读。

#import "@preview/fletcher:0.5.8": diagram, node, edge

#let Ev = math.op("Even")
#let Op = math.op("Odd")
#let Gd = math.op("gcd")

#set page(width: auto, height: auto, margin: 10pt)
#set text(size: 10.5pt, font: ("Noto Serif CJK SC", "Libertinus Serif"))
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 9.5pt)
#set par(justify: false, leading: 0.72em)

#let accent = rgb("#1f4e79")
#let blue = rgb("#eaf1f8")
#let gray = rgb("#f4f6f8")
#let green = rgb("#eaf6ee")
#let amber = rgb("#fdf4e3")
#let red = rgb("#fdeeec")
#let purple = rgb("#f3eefb")
#let c-blue = rgb("#2563eb")
#let c-green = rgb("#16a34a")
#let c-amber = rgb("#d97706")
#let c-red = rgb("#dc2626")
#let c-purple = rgb("#7c3aed")
#let c-gray = rgb("#64748b")

#let nb(body, fill: rgb("#e8ebef"), line: rgb("#9aa7b4")) = box(
  fill: fill, stroke: 0.7pt + line, radius: 4pt, inset: 5pt, body,
)
#let f-g = rgb("#e8ebef")
#let f-gl = rgb("#96a3b0")
#let f-b = rgb("#dde4fb")
#let f-bl = rgb("#2b4bab")
#let f-p = rgb("#fbe0db")
#let f-pl = rgb("#b5533f")

#let card(body, fill: white, stroke: accent, width: 100%) = box(
  stroke: 0.7pt + stroke,
  fill: fill,
  radius: 4pt,
  inset: (x: 7pt, y: 6pt),
  width: width,
  body,
)

// ---------------------------------------------------------------- 1 证明骨架（单列）
#let step(n, title, body, fill: gray, stroke: accent) = card(
  [#text(fill: stroke, weight: "bold")[#n]#h(0.45em)*#title* #body],
  fill: fill,
  stroke: stroke,
)

#align(center, grid(
  columns: (310pt,),
  row-gutter: 7pt,
  step([①], [假设], [有分数 $p/q$，且 $(p\/q)^2 = 2$], fill: amber, stroke: c-amber),
  step([②], [去分母], [$p^2 = 2 q^2$]),
  step([③], [平方是偶数，底数就是偶数], [$p = 2a$]),
  step([④], [代入并约去一个 2], [$2 a^2 = q^2$]),
  step([⑤], [再取一次偶数], [$q = 2b$，于是 $a^2 = 2 b^2$]),
  step([⑥], [得到更小的一对解，无限递降], [矛盾],fill: red, stroke: c-red),
))

#pagebreak()

// ---------------------------------------------------------------- 2 非奇即偶
#align(center, grid(
  columns: (150pt, 150pt),
  column-gutter: 10pt,
  row-gutter: 8pt,
  card([*偶数* #linebreak() $n = 2k$ #linebreak() 能被 2 整除], fill: green, stroke: c-green),
  card([*奇数* #linebreak() $n = 2k + 1$ #linebreak() 除以 2 余 1], fill: amber, stroke: c-amber),
  card([#text(fill: c-green)[加一之后] #linebreak() $n+1 = 2k+1$ 变成奇], fill: white, stroke: c-gray),
  card([#text(fill: c-amber)[加一之后] #linebreak() $n+1 = 2(k+1)$ 变成偶], fill: white, stroke: c-gray),
))

#pagebreak()

// ---------------------------------------------------------------- 3 平方保持奇偶
#align(center, grid(
  columns: (150pt, 150pt),
  column-gutter: 10pt,
  row-gutter: 8pt,
  card([*取一个偶数* #linebreak() $n = 2k$], fill: green, stroke: c-green),
  card([*取一个奇数* #linebreak() $n = 2k + 1$], fill: amber, stroke: c-amber),
  card([*平方* #linebreak() $n^2 = 4 k^2 = 2 dot (2k^2)$], fill: white, stroke: c-gray),
  card([*平方* #linebreak() $n^2 = 4k^2 + 4k + 1$ #linebreak() $= 2 dot (2k^2 + 2k) + 1$], fill: white, stroke: c-gray),
  card([*结论* #linebreak() 仍是偶数],fill: green, stroke: c-green),
  card([*结论* #linebreak() 仍是奇数],fill: amber, stroke: c-amber),
))

#pagebreak()

// ---------------------------------------------------------------- 4 关键引理的分支
#align(center, grid(
  columns: (300pt,),
  row-gutter: 8pt,
  card([已知：$p^2$ 是偶数], fill: blue, stroke: c-blue),
  card([对 $p$ 分类讨论：它只能偶或者奇], fill: white, stroke: c-gray),
  card([*若 $p$ 是偶数* #linebreak() 这正是要证的结论，分支闭合],fill: green, stroke: c-green),
  card([*若 $p$ 是奇数* #linebreak() 那么 $p^2$ 也是奇数，与「平方是偶数」矛盾],fill: red, stroke: c-red),
))

#pagebreak()

// ---------------------------------------------------------------- 5 三种语言说同一句话
#align(center, grid(
  columns: (300pt,),
  row-gutter: 8pt,
  card([*自然语言* #linebreak() 平方是偶数，所以底数也是偶数], fill: purple, stroke: c-purple),
  card([*数学公式* #linebreak() $p^2$ 是偶数 $=>$ $p$ 是偶数], fill: blue, stroke: c-blue),
  card([*Lean 代码* #linebreak() `even_of_mul_self_even`], fill: green, stroke: c-green),
))

#pagebreak()

// ---------------------------------------------------------------- 6 三位一体
#align(center, grid(
  columns: (300pt,),
  row-gutter: 8pt,
  card([*命题* #linebreak() $sqrt(2)$ 不是有理数], fill: purple, stroke: c-purple),
  card([*类型* #linebreak() `∀ p q, q ≠ 0 → p * p ≠ 2 * (q * q)`], fill: blue, stroke: c-blue),
  card([*证明* #linebreak() 恰好具有这个类型的一个项], fill: green, stroke: c-green),
))

#pagebreak()

// ---------------------------------------------------------------- 7 证明状态
#align(center, grid(
  columns: (168pt, 168pt),
  column-gutter: 10pt,
  row-gutter: 8pt,
  card([#text(fill: c-gray, weight: "bold")[假设区] #linebreak() （空）], fill: white, stroke: c-gray),
  card([#text(fill: c-blue, weight: "bold")[目标] #linebreak() $A -> A$], fill: blue, stroke: c-blue),
  card([#text(fill: c-gray, weight: "bold")[假设区] #linebreak() $a : A$], fill: white, stroke: c-gray),
  card([#text(fill: c-blue, weight: "bold")[目标] #linebreak() $A$], fill: blue, stroke: c-blue),
  card([#text(fill: c-green, weight: "bold")[假设区] #linebreak() $a : A$], fill: white, stroke: c-gray),
  card([#text(fill: c-green, weight: "bold")[目标] #linebreak() 已闭合 ✓], fill: green, stroke: c-green),
))

#pagebreak()

// ---------------------------------------------------------------- 8 带边版本
#align(center, diagram(
  spacing: 2.1em,
  node((0, 0), nb([`theorem` #linebreak() 声明这是一条定理], fill: f-b, line: f-bl)),
  node((0, 1), nb([名字 `sqrt_two_irrational` #linebreak() 之后可以引用它], fill: f-b, line: f-bl)),
  node((0, 2), nb([参数与陈述 #linebreak() `:` 之后是「要证什么」], fill: f-g, line: f-gl)),
  node((0, 3), nb([证明体 `:= by` #linebreak() 一串策略], fill: f-g, line: f-gl)),
  node((0, 4), nb([内核逐条检查 #linebreak() 通过才算证完], fill: f-p, line: f-pl)),
  edge((0, 0), (0, 1), [命名]),
  edge((0, 1), (0, 2), [`:` 定陈述]),
  edge((0, 2), (0, 3), [`:=` 给出证明]),
  edge((0, 3), (0, 4), [`by` 进策略模式]),
))

#pagebreak()

// ---------------------------------------------------------------- 9 策略分类
#align(center, grid(
  columns: (322pt,),
  row-gutter: 8pt,
  card([#text(fill: c-blue, weight: "bold")[① 搬前提] #text(size: 9.5pt, fill: c-gray)[把信息拆进假设区] #linebreak()
        `intro` · `obtain` · `cases` · `rcases` · `rintro`],
       fill: blue, stroke: c-blue),
  card([#text(fill: c-amber, weight: "bold")[② 改目标] #text(size: 9.5pt, fill: c-gray)[换一个更容易的说法] #linebreak()
        `rw` · `refine` · `have` · `calc` #linebreak()
        `exfalso` · `by_cases`],
       fill: amber, stroke: c-amber),
  card([#text(fill: c-green, weight: "bold")[③ 收尾] #text(size: 9.5pt, fill: c-gray)[判定并闭合当前目标] #linebreak()
        `exact` · `rfl` · `decide` · `omega` · `absurd`],
       fill: green, stroke: c-green),
))

#pagebreak()

// ---------------------------------------------------------------- 10 rw 的四步
#align(center, grid(
  columns: (322pt,),
  row-gutter: 7pt,
  card([#text(fill: c-blue, weight: "bold")[① 找匹配] #linebreak()
        在目标里找*第一个*与引理左端匹配的子项], fill: blue, stroke: c-blue),
  card([#text(fill: c-blue, weight: "bold")[② 替换] #linebreak()
        把该模式的所有出现换成右端], fill: blue, stroke: c-blue),
  card([#text(fill: c-green, weight: "bold")[③ 自动收尾] #linebreak()
        清单处理完后试一次 `rfl`，定义相等即闭合], fill: green, stroke: c-green),
  card([#text(fill: c-red, weight: "bold")[④ 失败] #linebreak()
        找不到模式：`did not find instance of the pattern`], fill: red, stroke: c-red),
))

#pagebreak()

// ---------------------------------------------------------------- 11 omega 流水线
#align(center, diagram(
  spacing: 2.0em,
  node((0, 0), nb([*上下文 + 目标* #linebreak() 所有已知事实与待证命题], fill: f-g, line: f-gl)),
  node((0, 1), nb([*收集线性约束* #linebreak() $2a$，$n + 1$，$dots$], fill: f-b, line: f-bl)),
  node((0, 2), nb([*非线性子项原子化* #linebreak() $k dot k -> "atom"$], fill: f-g, line: f-gl)),
  node((0, 3), nb([*整数线性判定* #linebreak() 分支消解], fill: f-b, line: f-bl)),
  node((0, 4), nb([*反射构造证明项* #linebreak() 交回内核复核], fill: f-p, line: f-pl)),
  edge((0, 0), (0, 1), [`omega` 启动]),
  edge((0, 1), (0, 2)),
  edge((0, 2), (0, 3)),
  edge((0, 3), (0, 4)),
))

#pagebreak()

// ---------------------------------------------------------------- 12 两棵树
#align(center, grid(
  columns: (172pt, 172pt),
  column-gutter: 10pt,
  row-gutter: 7pt,
  card([#text(fill: c-blue, weight: "bold")[数据] #linebreak() $3$], fill: blue, stroke: c-blue, width: 100%),
  card([#text(fill: c-purple, weight: "bold")[证明] #linebreak() $"Odd" 3$], fill: purple, stroke: c-purple, width: 100%),
  card([`succ` #linebreak() #text(size: 9pt, fill: c-gray)[$3 = "succ" 2$]], fill: white, stroke: c-gray, width: 100%),
  card([`Exists.intro` #linebreak() #text(size: 9pt, fill: c-gray)[造出存在证明]], fill: white, stroke: c-gray, width: 100%),
  card([`succ` #linebreak() #text(size: 9pt, fill: c-gray)[$2 = "succ" 1$]], fill: white, stroke: c-gray, width: 100%),
  card([见证 #linebreak() #text(size: 9pt, fill: c-gray)[$k = 1$]], fill: white, stroke: c-gray, width: 100%),
  card([`zero` #linebreak() #text(size: 9pt, fill: c-gray)[$0$]], fill: white, stroke: c-gray, width: 100%),
  card([等式证明 #linebreak() #text(size: 9pt, fill: c-gray)[$3 = 2 dot 1 + 1$]], fill: white, stroke: c-gray, width: 100%),
))

#pagebreak()

// ---------------------------------------------------------------- 13 带边版本
#align(center, diagram(
  spacing: 2.1em,
  node((0, 0), nb([*① 没有 `sorry`* #linebreak() 每一处都填满], fill: f-b, line: f-bl)),
  node((0, 1), nb([*② 没有自定义公理* #linebreak() `#print axioms` 只列三条标准公理], fill: f-b, line: f-bl)),
  node((0, 2), nb([*③ 定义与陈述准确* #linebreak() 与纸面逐字对应], fill: f-g, line: f-gl)),
  node((0, 3), nb([*④ 内核逐条编译* #linebreak() `lake build` 无警告], fill: f-g, line: f-gl)),
  node((0, 4), nb([*结论：可信* #linebreak() 信的是内核，不是作者], fill: f-p, line: f-pl)),
  edge((0, 0), (0, 1), [grep 检查]),
  edge((0, 1), (0, 2), [对照纸面]),
  edge((0, 2), (0, 3), [逐项编译]),
  edge((0, 3), (0, 4), [三项全过]),
))

#pagebreak()

// ---------------------------------------------------------------- 14 Pi vs 归纳
#align(center, grid(
  columns: (156pt, 156pt),
  column-gutter: 8pt,
  row-gutter: 7pt,
  card([#text(fill: c-blue, weight: "bold")[Pi 类型]], fill: blue, stroke: c-blue, width: 100%),
  card([#text(fill: c-green, weight: "bold")[归纳类型]], fill: green, stroke: c-green, width: 100%),
  card([函数 `∀ x, P x`], fill: white, stroke: c-gray, width: 100%),
  card([构造子 `inductive`], fill: white, stroke: c-gray, width: 100%),
  card([造值 `fun x => ...`], fill: white, stroke: c-gray, width: 100%),
  card([造值 `Or.inl` · `Exists.intro`], fill: white, stroke: c-gray, width: 100%),
  card([拆值 应用 `f a`], fill: white, stroke: c-gray, width: 100%),
  card([拆值 `cases` · `obtain`], fill: white, stroke: c-gray, width: 100%),
))

#pagebreak()

// ---------------------------------------------------------------- 15 引理依赖全景

#{
  set text(size: 9.2pt)
  align(center, diagram(
    spacing: 2.1em,
    node((1, 0), nb([`notation ℕ => Nat` #linebreak() 声明 ℕ 记号], fill: f-g, line: f-gl)),
    node((0, 1), nb([`def Even` #linebreak() $n = 2k$：可被 2 整除], fill: f-b, line: f-bl)),
    node((2, 1), nb([`def Odd` #linebreak() $n = 2k+1$：除 2 余 1], fill: f-b, line: f-bl)),
    node((0, 2), nb([`even_or_odd` #linebreak() 非奇即偶], fill: f-g, line: f-gl)),
    node((1, 2), nb([`even_ne_odd` #linebreak() 奇偶互斥], fill: f-g, line: f-gl)),
    node((2, 2), nb([`odd_mul_self` #linebreak() 奇² 仍奇], fill: f-g, line: f-gl)),
    node((2, 3), nb([`mul_two_mul_self` #linebreak() 辅助恒等式 $k(2k) = 2k^2$], fill: f-g, line: f-gl)),
    node((3, 3), nb([`even_mul_self` #linebreak() 偶² 仍偶], fill: f-g, line: f-gl)),
    node((1, 4), nb([`even_of_mul_self_even` #linebreak() 平方偶 ⇒ 根偶], fill: f-b, line: f-bl)),
    node((1, 5), nb([`no_square_is_twice_square` #linebreak() 既约分数平方 $!= 2$], fill: f-g, line: f-gl)),
    node((1, 6), nb([`sqrt_two_irrational` #linebreak() 主定理：√2 不是分数], fill: f-p, line: f-pl)),
    edge((1, 0), (0, 1), "-|>"), edge((1, 0), (2, 1), "-|>"),
    edge((0, 1), (0, 2), "-|>"), edge((2, 1), (0, 2), "-|>"),
    edge((0, 1), (1, 2), "-|>"), edge((2, 1), (1, 2), "-|>"),
    edge((2, 1), (2, 2), "-|>"),
    edge((0, 2), (1, 4), "-|>"), edge((1, 2), (1, 4), "-|>"),
    edge((2, 2), (1, 4), "-|>"),
    edge((2, 3), (3, 3), "-|>"), edge((0, 1), (3, 3), "-|>"),
    edge((1, 4), (1, 5), "-|>"), edge((1, 5), (1, 6), "-|>"),
  ))
}

#pagebreak()

// ---------------------------------------------------------------- 16 Pi 依赖 vs 非依赖
#align(center, grid(
  columns: (158pt, 158pt), column-gutter: 8pt, row-gutter: 7pt,
  card([#text(fill: c-blue, weight: "bold")[非依赖]], fill: blue, stroke: c-blue, width: 100%),
  card([#text(fill: c-green, weight: "bold")[依赖]], fill: green, stroke: c-green, width: 100%),
  card([`Even : ℕ → Prop`], fill: white, stroke: c-gray, width: 100%),
  card([`∀ n, Even n ∨ Odd n`], fill: white, stroke: c-gray, width: 100%),
  card([每个输入的输出类型相同], fill: white, stroke: c-gray, width: 100%),
  card([输出类型随 `n` 变], fill: white, stroke: c-gray, width: 100%),
  card([普通箭头 `α → β`], fill: white, stroke: c-gray, width: 100%),
  card([Pi 的退化情形], fill: white, stroke: c-gray, width: 100%),
))

#pagebreak()

// ---------------------------------------------------------------- 17 beta 归约
#align(center, grid(
  columns: (330pt,), row-gutter: 7pt,
  card([① Pi 证明项 #linebreak() $f = "fun" n => Ev(n) or Op(n)$], fill: blue, stroke: c-blue),
  card([② 应用 #linebreak() $f(2)$], fill: white, stroke: c-gray),
  card([③ $beta$ 归约：$n := 2$ 代入 #linebreak() $Ev(2) or Op(2)$], fill: green, stroke: c-green),
))

#pagebreak()

// ---------------------------------------------------------------- 18 Prop 四层
#align(center, grid(
  columns: (330pt,), row-gutter: 7pt,
  card([#text(weight: "bold")[数据层] `x : ℕ` #linebreak()
        被描述的对象，算术的原料], fill: blue, stroke: c-blue),
  card([#text(weight: "bold")[谓词层] `Even : ℕ → Prop` #linebreak()
        性质模板，喂给它一个对象就得到命题], fill: blue, stroke: c-blue),
  card([#text(weight: "bold")[命题层] `Even 2 : Prop` #linebreak()
        一个具体的问句，有真假但还没有答案], fill: green, stroke: c-green),
  card([#text(weight: "bold")[证明层] `even_two : Even 2` #linebreak()
        问句的答案与凭证], fill: green, stroke: c-green),
))

#pagebreak()

// ---------------------------------------------------------------- 19 带边版本
#align(center, diagram(
  spacing: 1.9em,
  node((0, 0), nb([起始 `hsq` #linebreak() $2(q dot q) = p dot p$], fill: f-b, line: f-bl)),
  node((0, 1), nb([代入 $p = 2a$ #linebreak() $2(q dot q) = (2a)(2a)$], fill: f-g, line: f-gl)),
  node((0, 2), nb([打开括号 #linebreak() $2(q dot q) = 2(a dot (2a))$], fill: f-g, line: f-gl)),
  node((0, 3), nb([内部交换 #linebreak() $2(q dot q) = 2(a dot (a dot 2))$], fill: f-g, line: f-gl)),
  node((0, 4), nb([收拢 #linebreak() $2(q dot q) = 2(2(a dot a))$], fill: f-p, line: f-pl)),
  edge((0, 0), (0, 1), [`rw [ha]`]),
  edge((0, 1), (0, 2), [`rw [Nat.mul_assoc]`]),
  edge((0, 2), (0, 3), [`rw [Nat.mul_comm 2 a]`]),
  edge((0, 3), (0, 4), [`rw [← Nat.mul_assoc]`]),
))

#pagebreak()

// ---------------------------------------------------------------- 20 带边版本
#align(center, diagram(
  spacing: 2.3em,
  node((0, 0), nb([目标 #linebreak() $succ(2 dot k) = 2 dot k + 1$], fill: f-b, line: f-bl)),
  node((0, 1), nb([左端算一步 #linebreak() $succ(2 dot k) -> 2 dot k + 1$], fill: f-g, line: f-gl)),
  node((0, 2), nb([两边是同一项 #linebreak() `rfl` 闭合], fill: f-p, line: f-pl)),
  edge((0, 0), (0, 1), [$iota$ 归约 · 展开定义]),
  edge((0, 1), (0, 2), [`rfl` 检查定义相等]),
))

#pagebreak()

// ---------------------------------------------------------------- 21 calc 链
#align(center, grid(
  columns: (330pt,), row-gutter: 7pt,
  card([$n^2$], fill: blue, stroke: c-blue),
  card([$= n(2k+1)$ #linebreak() 代入 $n = 2k+1$], fill: white, stroke: c-gray),
  card([$= n dot 2k + n dot 1$ #linebreak() 分配律], fill: white, stroke: c-gray),
  card([$= 2(n k) + n$ #linebreak() 交换与结合], fill: green, stroke: c-green),
))

#pagebreak()

// ---------------------------------------------------------------- 22 核心事实四步
#align(center, diagram(
  spacing: 2.2em,
  node((0, 0), nb([*假设* $sqrt(2) = p \/ q$，既约 #linebreak() $q != 0$，$Gd(p, q) = 1$], fill: rgb("#fbe0db"), line: rgb("#b5533f"))),
  node((0, 1), nb([$p^2 = 2q^2$ #linebreak() 平方假设 `hsq`], fill: white, line: c-gray)),
  node((0, 2), nb([*第 1 步* $p = 2a$ #linebreak() $Ev(p^2) -> Ev(p)$], fill: blue, line: c-blue)),
  node((0, 3), nb([*第 2 步* $q^2 = 2 a^2$ #linebreak() 代入后两边除以 2], fill: white, line: c-gray)),
  node((0, 4), nb([*第 3 步* $q = 2b$ #linebreak() 同构：$q$ 也拆半], fill: blue, line: c-blue)),
  node((0, 5), nb([*第 4 步* $2 divides Gd(2a, 2b)$ #linebreak() 2 是两数的公约数], fill: white, line: c-gray)),
  node((0, 6), nb([*第 5 步* $2 divides 1$ 与 $Op(1)$ 矛盾 #linebreak() 1 既「偶」又「奇」], fill: blue, line: c-blue)),
  node((0, 7), nb([*结论* 不存在这样的 $p, q$ #linebreak() $sqrt(2) in.not QQ$：不是分数], fill: rgb("#fbe0db"), line: rgb("#b5533f"))),
  edge((0, 0), (0, 1), [$q != 0$ · `intro`]),
  edge((0, 1), (0, 2), [`ha` · 引理 · `cases`]),
  edge((0, 2), (0, 3), [`hq2` · 消去 2 · `rw`]),
  edge((0, 3), (0, 4), [`hb` · 引理 · `cases`]),
  edge((0, 4), (0, 5), [`hcop` · `have`]),
  edge((0, 5), (0, 6), [引理 2 · `rw` · `cases`]),
  edge((0, 6), (0, 7), [矛盾 · `exact`]),
))

#pagebreak()

// ---------------------------------------------------------------- 23 奇偶交替链
#align(center, diagram(
  spacing: 1.9em,
  node((0, 0), nb([$Ev(0)$ #linebreak() $0 = 2 dot 0$，偶], fill: f-b, line: f-bl)),
  node((0, 1), nb([$Op(1)$ #linebreak() $2 dot 0 + 1$，奇], fill: f-g, line: f-gl)),
  node((0, 2), nb([$Ev(2)$ #linebreak() $2(0+1)$，偶], fill: f-b, line: f-bl)),
  node((0, 3), nb([$Op(3)$ #linebreak() $2 dot 1 + 1$，奇], fill: f-g, line: f-gl)),
  edge((0, 0), (0, 1), [$+1$ · `rw` 代入]),
  edge((0, 1), (0, 2), [$+1$ · `rw` 代入]),
  edge((0, 2), (0, 3), [$+1$ · `rw` 代入]),
))

#pagebreak()

// ---------------------------------------------------------------- 24 带边版本
#align(center, diagram(
  spacing: 2.0em,
  node((0, 0), nb([*数据类型* `NN` #linebreak() 元素 $0, 1, 2, dots$，算术的原料], fill: f-b, line: f-bl)),
  node((0, 1), nb([*谓词类型* `NN -> Prop` #linebreak() 例：`Even`、`Odd`，性质模板], fill: f-b, line: f-bl)),
  node((0, 2), nb([*命题宇宙* `Prop` #linebreak() 例：$Ev(2)$，真假待定的问句], fill: f-g, line: f-gl)),
  node((0, 3), nb([*证明项* 形如 `h` #linebreak() 例：`even_two`，问句的答案], fill: f-p, line: f-pl)),
  edge((0, 0), (0, 1), [抽象成谓词]),
  edge((0, 1), (0, 2), [应用到 $2$]),
  edge((0, 2), (0, 3), [给出证据]),
))

#pagebreak()

// ---------------------------------------------------------------- 25 带边版本
#align(center, diagram(
  spacing: 1.9em,
  node((0, 0), nb([*目标* #linebreak() $not exists p q, q != 0 and p dot p = 2(q dot q)$], fill: f-p, line: f-pl)),
  node((0, 1), nb([`p` · 分子], fill: f-b, line: f-bl)),
  node((0, 2), nb([`q` · 分母], fill: f-b, line: f-bl)),
  node((0, 3), nb([`hq` · $q != 0$], fill: f-g, line: f-gl)),
  node((0, 4), nb([`hcop` · $Gd(p, q) = 1$], fill: f-g, line: f-gl)),
  node((0, 5), nb([`hsq` · $2 q^2 = p^2$], fill: f-g, line: f-gl)),
  edge((0, 0), (0, 1), [`intro p`]),
  edge((0, 1), (0, 2), [`intro q`]),
  edge((0, 2), (0, 3), [`intro hq`]),
  edge((0, 3), (0, 4), [`intro hcop`]),
  edge((0, 4), (0, 5), [`intro hsq`]),
))

#pagebreak()

// ---------------------------------------------------------------- 26 exact 四实参
#align(center, diagram(
  spacing: 2.4em,
  node((0, 0), nb([`p` · 分子], fill: blue, line: c-blue)),
  node((1, 0), nb([`q` · 分母], fill: blue, line: c-blue)),
  node((2, 0), nb([`hcop` · $Gd(p, q) = 1$], fill: rgb("#dbf0e0"), line: c-green)),
  node((3, 0), nb([`hsq` · $2 q^2 = p^2$], fill: rgb("#dbf0e0"), line: c-green)),
  node((1.5, 1), nb([`no_square_is_twice_square` #linebreak() $NN -> NN -> (Gd = 1) -> (2 q^2 = p^2) -> "False"$], fill: blue, line: c-blue)),
  node((1.5, 2), nb([`False` #linebreak() 恰为目标，证明完成], fill: rgb("#fbe0db"), line: rgb("#b5533f"))),
  edge((0, 0), (1.5, 1), [实参 1]),
  edge((1, 0), (1.5, 1), [实参 2]),
  edge((2, 0), (1.5, 1), [实参 3]),
  edge((3, 0), (1.5, 1), [实参 4]),
  edge((1.5, 1), (1.5, 2), [返回值 · `exact` 闭合]),
))
