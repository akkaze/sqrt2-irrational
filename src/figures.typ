// 教程插图：每页一张，导出为 assets/fig-N.svg
// 统一用 grid 排卡片，保证宽高比在 0.9–1.8 之间，PC 与手机都能读。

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

// ---------------------------------------------------------------- 8 一段定理的四个部件
#align(center, grid(
  columns: (300pt,),
  row-gutter: 7pt,
  card([#text(fill: c-purple, weight: "bold")[`theorem`] #h(0.5em)说明这是一个定理], fill: purple, stroke: c-purple),
  card([#text(fill: c-blue, weight: "bold")[名字] #h(0.5em)`sqrt_two_irrational`], fill: blue, stroke: c-blue),
  card([#text(fill: c-amber, weight: "bold")[参数与陈述] #linebreak() `(p q : Nat) (hq : q ≠ 0) : p * p ≠ 2 * (q * q)`], fill: amber, stroke: c-amber),
  card([#text(fill: c-green, weight: "bold")[`:=`] #h(0.5em)后面跟着证明项], fill: green, stroke: c-green),
))
