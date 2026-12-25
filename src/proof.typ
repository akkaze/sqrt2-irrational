// ============================================================
//  √2 无理性的 Lean 证明 — 汇总文档(fletcher 图贯穿全文版)
//  编译:typst compile annotated.typ
// ============================================================

#import "@preview/fletcher:0.5.8": diagram, node, edge

#set document(title: "√2 无理性证明:逐符号解读与三栏对照", author: "IrrationalTwo 项目")
#set page(
  paper: "a4",
  margin: (top: 2.2cm, bottom: 2.2cm, left: 2cm, right: 2cm),
  numbering: "1",
  header: align(right, text(size: 8pt, fill: luma(130))["√2 无理性的 Lean 证明 · 逐符号解读"]),
)
#set text(
  lang: "zh",
  size: 11.5pt,
  font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), "Noto Serif CJK SC"),
)
#set par(first-line-indent: (amount: 2em, all: true), justify: true)
#set heading(numbering: "1.1 ")

// —— 配色(重点内容专用,正文保持朴素)——
#let c-primary = rgb("#1f4e79")
#let c-accent  = rgb("#2e74b5")
#let c-key     = rgb("#7d3c98")
#let c-danger  = rgb("#b03a2e")
#let c-ok      = rgb("#1e7145")
#let c-hdr     = rgb("#dbe9f7")

#show heading: it => {
  set text(fill: c-primary, font: ("Noto Sans CJK SC", "Libertinus Serif"), weight: "bold")
  it
}
#show raw.where(block: true): it => block(
  fill: luma(246), inset: 7pt, radius: 3pt, width: 100%, breakable: false, it,
)
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK SC"), size: 9pt)
#show table: set text(size: 10pt)
#show table: set par(first-line-indent: 0em)
#show raw.where(block: false): set text(fill: c-key)  // 行内 Lean 符号用紫色

// —— 常用记号 ——
#let lean(code) = raw(code, block: true, lang: "lean")
#let Ev = math.op("Even")
#let Od = math.op("Odd")
#let gd = math.op("gcd")

#let keybox(body) = block(
  fill: rgb("#fdf3f2"), stroke: (left: 3pt + c-danger),
  inset: 10pt, radius: (right: 4pt), width: 100%, breakable: false,
  text(fill: c-danger, body),
)
#let infobox(body) = block(
  fill: rgb("#f0f6fc"), stroke: (left: 3pt + c-accent),
  inset: 10pt, radius: (right: 4pt), width: 100%, breakable: false,
  text(fill: rgb("#274e67"), body),
)
#let step(zh) = text(fill: c-danger, weight: "bold")[#zh]
#let fignote(..items) = infobox(block([
  #text(fill: c-accent, weight: "bold")[图示解读]
  #list(..items.pos())
]))

#let hc(body) = table.cell(fill: c-hdr, text(fill: c-primary, weight: "bold", body))

#let align3(..rows) = table(
  columns: (1.25fr, 0.8fr, 0.95fr),
  align: (left, center, left),
  inset: (x: 6pt, y: 10pt),
  stroke: (x: none, y: 0.4pt + luma(200)),
  table.header(hc[*Lean 代码*], hc[*公式 / 变形*], hc[*自然语言步骤*]),
  ..rows.pos().fold((), (acc, row) => acc + (
    text(fill: luma(15), row.at(0)),
    text(fill: c-primary, row.at(1)),
    text(fill: rgb("#1e5631"), row.at(2)),
  ))
)

#let tok(..rows) = table(
  columns: (0.22fr, 0.2fr, 0.58fr),
  align: (left, center, left),
  inset: (x: 6pt, y: 9pt),
  stroke: (x: none, y: 0.4pt + luma(200)),
  table.header(hc[*符号*], hc[*读法*], hc[*在此片段中的作用*]),
  ..rows.pos().fold((), (acc, row) => acc + row),
)

#let dict2(..rows) = table(
  columns: (0.32fr, 0.68fr),
  align: (left, left),
  inset: (x: 6pt, y: 9pt),
  stroke: (x: none, y: 0.4pt + luma(200)),
  table.header(hc[*符号 / 名称*], hc[*含义*]),
  ..rows.pos().fold((), (acc, row) => acc + row),
)

// 自然语言句子 ↔ 代码 ↔ 策略讲解
#let nl3(..rows) = table(
  columns: (0.85fr, 1fr, 1.15fr),
  align: (left, left, left),
  inset: (x: 6pt, y: 10pt),
  stroke: (x: none, y: 0.4pt + luma(200)),
  table.header(hc[*自然语言句子*], hc[*对应 Lean 代码*], hc[*策略讲解(用法 · 机制 · 纸面词汇)*]),
  ..rows.pos().fold((), (acc, row) => acc + (
    text(fill: c-key, row.at(0)),
    text(fill: luma(15), row.at(1)),
    text(fill: luma(15), row.at(2)),
  )),
)

#let stmt(code, formula) = table(
  columns: (1.35fr, 0.65fr),
  align: (left, center),
  inset: (x: 6pt, y: 10pt),
  stroke: (x: none, y: 0.4pt + luma(200)),
  hc[*Lean 陈述*], hc[*数学陈述*],
  table.cell(lean(code)), table.cell(text(fill: c-primary, formula)),
)

#let nbox(body, fill) = box(
  stroke: 0.6pt + rgb("#2b4bab"), fill: fill, radius: 4pt, inset: 7pt, body,
)
#let c-rw     = rgb("#2e7d32") // 绿
#let c-rfl    = rgb("#34495e") // 石板蓝
#let c-intro  = rgb("#1a5276") // 深蓝
#let c-exact  = rgb("#c0392b") // 红
#let c-cases  = rgb("#b9770e") // 琥珀
#let c-induct = rgb("#9a7d0a") // 暗金
#let c-refine = rgb("#5b2c6f") // 紫罗兰
#let c-have   = rgb("#8e44ad") // 紫
#let c-calc   = rgb("#a04000") // 赭
#let c-decide = rgb("#148f77") // 青绿
#let c-absurd = rgb("#c2185b") // 洋红
#let c-omega  = rgb("#2874a6") // 靛蓝
#let c-hyp    = rgb("#5d6d7e") // 假设说明·灰蓝
#let c-blue = rgb("#dde4fb")
#let c-gray = rgb("#e3e3ea")
#let c-pink = rgb("#fbe0db")

// ============================================================ 封面与目录
#align(center)[
  #v(2.5cm)
  #text(size: 22pt, fill: c-primary, weight: "bold", font: "Noto Sans CJK SC")[√2 无理性的 Lean 证明]
  #v(0.4cm)
  #text(size: 12pt, fill: luma(90))[逐符号解读 · 公式 / 代码 / 自然语言三栏对照 · 图示贯穿全文]
  #v(0.3cm)
  #text(size: 9pt, fill: luma(130))[IrrationalTwo 项目 · Lean 4.7 core(无 Mathlib)]
]
#pagebreak()
#outline(title: [目录], indent: auto, depth: 3)
#pagebreak()

// ============================================================ 1 引言
= 引言

本文档解读 IrrationalTwo 项目:用 Lean 4(不依赖 Mathlib)证明 *√2 是无理数*。

证明采用经典的奇偶性反证法:若既约分数 $p / q$ 满足 $p^2 = 2q^2$,则 $p$ 与
$q$ 必都是偶数,与既约性矛盾。全文将 *Lean 代码、公式、自然语言证明*逐行对照;
第 2 节顺着自然语言证明逐句讲解 tactic(`rw`、`rfl` 等)的用法;
附录给出 Nat 引理清单与纸面词汇对照。

*约定*:全文只用 Lean 4.7 core;主定理证明依赖公理
$["propext", "Classical.choice", "Quot.sound"]$。

== 全景:引理依赖

#align(center, diagram(
  spacing: 2.6em,
  node((1, 0), nbox([`notation ℕ => Nat` \
    声明 ℕ 记号], c-gray)),
  node((0, 1), nbox([`def Even` \
    $n = 2k$:可被 2 整除], c-blue)),
  node((2, 1), nbox([`def Odd` \
    $n = 2k+1$:除 2 余 1], c-blue)),
  node((0, 2), nbox([`even_or_odd` \
    非奇即偶], c-gray)),
  node((1, 2), nbox([`even_ne_odd` \
    奇偶互斥], c-gray)),
  node((2, 2), nbox([`odd_mul_self` \
    奇² 仍奇], c-gray)),
  node((2, 3), nbox([`mul_two_mul_self` \
    辅助恒等式 $k(2k) = 2k^2$], c-gray)),
  node((3, 3), nbox([`even_mul_self` \
    偶² 仍偶], c-gray)),
  node((1, 4), nbox([`even_of_mul_self_even` \
    平方偶 ⇒ 根偶], c-blue)),
  node((1, 5), nbox([`no_square_is_twice_square` \
    既约分数平方 $!= 2$], c-gray)),
  node((1, 6), nbox([`sqrt_two_irrational` \
    主定理:√2 不是分数], c-pink)),
  edge((1, 0), (0, 1), "-|>"), edge((1, 0), (2, 1), "-|>"),
  edge((0, 1), (0, 2), "-|>"), edge((2, 1), (0, 2), "-|>"),
  edge((0, 1), (1, 2), "-|>"), edge((2, 1), (1, 2), "-|>"),
  edge((2, 1), (2, 2), "-|>"),
  edge((0, 2), (1, 4), "-|>"), edge((1, 2), (1, 4), "-|>"),
  edge((2, 2), (1, 4), "-|>"),
  edge((2, 3), (3, 3), "-|>"), edge((0, 1), (3, 3), "-|>"),
  edge((1, 4), (1, 5), "-|>"), edge((1, 5), (1, 6), "-|>"),
))

#fignote(
  [自上而下 = 依赖方向:箭头 $A -> B$ 表示 B 的证明引用了 A;粉红节点 = 主定理],
  [两条 `def` 是公共底座:`Even` 被 6 处引用、`Odd` 被 5 处引用],
  [`even_of_mul_self_even` 汇聚三条上游(非奇即偶、互斥、奇² 仍奇),是奇偶层的枢纽——它正是主定理两处调用的引理],
  [`mul_two_mul_self -> even_mul_self` 是唯一独立支线,核心事实未用到 `even_mul_self`],
  [依赖深度 7 层:记号 → 定义 → 基元引理 → 平方守恒 → 关键引理 → 核心事实 → 主定理],
)

// ============================================================ 2 策略用法详解
= 策略用法详解:每个策略一节

本节为证明中出现的*每个 tactic 单独立节*,逐项展开:*证明原句*、*用法*、
*机制*、*变体*、*完整实例(逐步注解)*、*常见错误*与*纸面词汇*。

== #text(fill: c-rw)[`rw`]:重写

*证明原句*:"把 $n$ 代入为 $2k$""代入后两边除以 2 得 $q^2 = 2a^2$""移括号、提公因子"。

*用法*:`rw [l_1, l_2, …, l_n]`——依序用引理 $l_1, …, l_n$ 改写目标;每个 $l_i$
是等式 $a = b$ 或等价 $a <-> b$。

*机制*(四步):
#list(
  [在目标(或 `at h` 指定的假设)中找*第一个*与 $l_i$ 左端匹配的子项],
  [把该模式的所有出现替换为右端],
  [清单处理完后自动尝试 `rfl`(受限可归约透明度)——两边恰好定义相等即闭合],
  [找不到模式则报错 `did not find instance of the pattern`],
)

*变体*:
#list(
  [`rw [← l]`:*反向*重写,右端 → 左端。例:`← Nat.mul_add` 即"提公因子" $2n k + 2k -> 2(n k+k)$],
  [`rw [l] at h`:改写*假设*而非目标。本项目改了三个:`hsq`、`hcop`、`hdvd`],
  [显式给参:`rw [Nat.mul_comm k (2 * k)]` 把模式固定为 $k dot 2k$,防止抓错目标中第一个乘法],
)

*完整实例(逐步注解)*——核心事实第 2 步:

#lean("rw [ha, Nat.mul_assoc, Nat.mul_comm 2 a,
    ← Nat.mul_assoc a a 2, Nat.mul_comm (a * a) 2] at hsq")

#list(
  [起始:`hsq : 2 * (q * q) = p * p`],
  [`ha`($p = 2a$):右端变形为 $2q^2 = (2a) dot (2a)$],
  [`Nat.mul_assoc`:$2q^2 = 2(a dot (2a))$——打开括号],
  [`Nat.mul_comm 2 a`:内部 $2a -> a dot 2$,得 $2(a dot (a dot 2))$],
  [`← Nat.mul_assoc a a 2`:显式指定内层,收拢为 $2((a dot a) dot 2)$],
  [`Nat.mul_comm (a * a) 2`:交换得 $2(2(a dot a))$——两边除以 2 的准备完成],
)

*常见错误*:
#list(
  [交换律/结合律不给参:`rw [Nat.mul_comm]` 会抓到目标中第一个乘法,常改错地方],
  [自动 `rfl` 失败就以为重写错了——其实只是透明度不够(见 `rfl` 一节)],
  [忘记 `at h`:想改假设却一直在改目标,报"找不到模式"],
)

*纸面*:每一次 `rw` = 一句*"代入 / 由…改写 / 即"*;一串 `rw` = 一行等式变形链。

== #text(fill: c-rfl)[`rfl`]:自反

*证明原句*:"$0 = 2 dot 0$,偶"(基例);"$1 = 2 dot 0 + 1$,奇";"两边显然相等"。

*用法*:`rfl` 闭合形如 $t = t$ 的目标;更强:允许两边经*定义归约*归约为同一项。

*机制*——两种归约:
#list(
  [*δ 展开*: unfolds 定义,如 `Even 0` 展开为 $exists k, 0 = 2k$],
  [*ι 计算*:归纳类型的递归计算,如 `Nat.add` 对字面量:$2 dot 0$ 归约为 $0$,$1 + 1$ 归约为 $2$,$succ(2k)$ 与 $2k + 1$ 归约为同一项],
)

*两个出场*:
#list(
  [*显式*:基例 `⟨0, rfl⟩` 证 $0 = 2 dot 0$;`⟨a, rfl⟩` 证 $2a = 2 dot a$(即 $2 divides 2a$)],
  [*自动*:`rw` 结束时总是尝试收尾——引理 1 第一分支 $succ(2k) = 2k + 1$ 即由此闭合],
)

*常见错误*:
#list(
  [期望 `rfl` 证明需要归纳的等式,如 $a + n = n + a$——它的两个方向都要递归计算另一个参数,不满足定义归约,须引理 `Nat.add_comm`],
  [`rw` 的自动 `rfl` 受*可归约透明度*限制:引理 1 第二分支 $succ(2k+1) = 2(k+1)$ 需穿过 `Nat.mul` 递归,自动收尾失败——故改用显式重写链,每步可见],
)

*纸面*:"两边显然相等"——纸面证明里省略的那句验证。

== #text(fill: c-intro)[`intro`]:引入假设

*证明原句*:"反证:设既约分数 $p / q$ 满足 $p^2 = 2q^2$"。

*用法*:对 `∀ x, P x`、`P -> Q` 或 `¬ P` 形状的目标,把前提收进上下文。

*机制*:
#list(
  [`¬ A` 定义为 `A -> "False"`:证 `¬ A` = "设 A,导出 `False`"——`intro h` 后目标恰为 `False`],
  [支持*嵌套匿名构造子模式*:`intro ⟨p, q, _hq, hcop, hsq⟩` 一次把 $exists p, exists q, A_0 and A_1 and A_2$ 拆出 5 个绑定(两个 witness + 三个证明),等价于连续五次单层解构],
  [`_hq` 下划线开头 = 有意不用的绑定:分母非零实际被既约性蕴含],
)

*常见错误*:
#list(
  [模式与嵌套结构不符——分量个数错了会报"解构失败"],
  [对 `∃` 目标忘记 `intro` 直接想证,或反过来对 `∀` 目标过早 `exact`],
)

*纸面*:"反证:设……"。

== #text(fill: c-exact)[`exact`]:直接闭合

*证明原句*:"0 是偶数(基例即得)""两边除以 2 得 $q^2 = 2a^2$""核心事实给出矛盾"。

*用法*:`exact e`,给出目标命题的证明项 e,逐字匹配。

*机制*:e 可以是引理名(部分应用)、已证 `have`、匿名构造子、函数应用;类型必须
*恰为*目标——不留残差,这是它与 `refine`/`apply` 的分界。

*本项目实例*:
#list(
  [`exact no_square_is_twice_square p q hcop hsq`——四个分量喂给核心事实,结论 `False` 恰闭合 `¬` 目标],
  [`exact Nat.eq_of_mul_eq_mul_left (by decide : (0 : ℕ) < 2) hsq`——引理部分应用 + 内联策略],
)

*常见错误*:类型差一层包装(如目标是 `Even 1` 而手头是 $exists$ 的证明)——此时用类型标注 `(⟨…⟩ : Even 1)` 或 `show` 对齐。

*纸面*:"由……即得"。

== #text(fill: c-cases)[`cases`]:解构

*证明原句*:"按归纳假设分'偶 / 奇'两种情形""设 $n = 2k$""从 $2 divides 1$ 取出 $1 = 2c$"。

*用法*:`cases h with | 构造子名 分量名 => …`,按 h 类型的构造子分情形。

*机制*:
#list(
  [构造子决定分支数:$∨$ 两个(`inl` / `inr`)、$exists$ 一个(`intro`,带 witness 与性质证明)、$∣$ 展开后也是 $exists$、`And` 一个(`intro`)、`False` 零个(不需要分支——自动闭合)],
  [进入分支后目标被*特化*:拆 $Ev(n)$ 得 witness 与等式;拆 $2 divides 1$ 得 $1 = 2c$],
  [穷尽性:每个值必由某构造子造出,故分支覆盖一切可能],
)

*本项目实例*:`cases hdvd with | intro c hc`——从 $2 divides 1$ 取出商 $c$ 与等式
$1 = 2c$,即 1 是偶数。

*常见错误*:分支名写错(如把 `Exists` 的分支写成别的名字)——分支名 = 构造子名,
不是随便起的。

*纸面*:"分两种情形 / 设 $n = 2a$"。

== #text(fill: c-induct)[`induction`]:归纳

*证明原句*:"对 $n$ 归纳。基例 $n = 0$:$0 = 2 dot 0$,偶。归纳步:若 $n$ 偶……若 $n$ 奇……"。

*用法*:`induction n with | zero => … | succ n ih => …`;分支名 = `Nat` 的构造子。

*机制*:
#list(
  [产生两个子目标:基例(把 $n$ 换成 $0$)与归纳步(把 $n$ 换成 $succ n$,并附归纳假设 `ih`)],
  [`ih` 自动携带:若目标含其它已引变量,`ih` 对它们全称化——本项目里 `ih : Ev(n) or Od(n)`],
  [对 $forall n$ 开头的目标归纳最自然;目标若只含固定的 $n$,需先 `revert`/泛化],
)

*本项目实例*:`even_or_odd` 的整个证明——两个分支分别处理"0"与"succ",归纳假设
按奇偶分情形后继续解构。

*常见错误*:归纳变量在目标中不自由(被别的假设"钉死")时归纳无效——需先泛化。

*纸面*:"对 $n$ 归纳。基例:……;归纳步:假设……,则……"。

== #text(fill: c-refine)[`refine`]:构造一半

*证明原句*:"取 $n^2 = 2 dot (2k^2)$,余下验证等式"。

*用法*:`refine ⟨_, ?_⟩`——填一部分构造子,`?_` 表示剩余子目标。

*机制*:
#list(
  [与 `exact` 相反:允许留洞;`?_` 按出现顺序生成新目标,后续 tactic 逐个闭合],
  [`refine` 也可以只写函数骨架,如 `refine Nat.dvd_gcd ?_ ?_` 把两个整除证明留空],
)

*本项目实例*:`refine ⟨2 * (k * k), ?_⟩`——猜出 witness $2k^2$,留下待证等式
$n^2 = 2(2k^2)$,由 `rw [hk, Nat.mul_assoc, mul_two_mul_self]` 闭合。

*常见错误*:`?_` 留了洞但忘了后续处理;或洞的顺序与预期不符(按出现顺序编号)。

*纸面*:"取 $dots$,余下验证 $dots$"。

== #text(fill: c-have)[`have`]:中间引理

*证明原句*:"先证辅助结论 $2(n k) + n = 2(n k) + (2k+1)$,再提取公因子";"先证 $2 divides gd(2a, 2b)$"。

*用法*:`have h : P := by …`,在证明内部先证出 P 存为 h。

*机制*:
#list(
  [把长证明切成带名字的块;h 之后可任意引用,也可 `rw [h]` / `exact h …`],
  [类型注解可省(`have h := …`,类型自动推断),但显式写出更清晰],
  [作用域:仅当前证明内有效],
)

*本项目实例*:`have key : n * n = 2 * (n * k) + n`(奇平方展开的中间式)、
`have step1 : …`(把单独加项 n 换成 $2k+1$)、
`have hdvd : 2 ∣ Nat.gcd (2 * a) (2 * b)`(整除传导)。

*常见错误*:中间引理陈述太弱或太强——太弱拼不出主结论,太强证不动;先在纸面上
把"需要什么辅助事实"想清楚。

*纸面*:"先证一个辅助结论:……"。

== #text(fill: c-calc)[`calc`]:链式等式

*证明原句*:"$n^2 = n(2k+1) = n dot 2k + n dot 1 = 2(n k) + n$"。

*用法*:
#lean("calc a = b := 理由
  _ = c := 理由
  _ = d := 理由")

每行的 `_` 承接上一行右端;理由可以是引理项或策略块。

*机制*:整条链合并为一个传递性证明;任意相邻两行成立即可,不必全局重写。

*本项目实例*(`odd_mul_self`):
#list(
  [首行 `n * n = n * (2 * k + 1) := by rw [hk]`——两边同代,恒等成立],
  [第二行直接给引理项 `Nat.mul_add n (2 * k) 1`(分配律),不经策略],
  [第三行 `rw` 链把 $n dot 2k$ 整形为 $2(n k)$:乘 1 约去 → 交换 → 结合 → 再交换],
)

*常见错误*:相邻两行的左端不衔接(`_` 必须逐字匹配上一行右端);理由给错方向。

*纸面*:等式变形链"于是 $a = b = c$"。

== #text(fill: c-decide)[`decide`]:判定可判定命题

*证明原句*:"显然 $0 < 2$(除法合法的前提)"。

*用法*:`(by decide : P)`,对可判定命题直接计算真值。

*机制*:对 P 的 `Decidable` 实例穷举/归约求值;只对小闭式(纯字面量的比较、
相等)可行——*含变量的命题无法 `decide`*。

*本项目实例*:`(by decide : (0 : ℕ) < 2)`——为核心事实第 2 步提供除法消去的
正性前提(4.7 core 的 `Nat.eq_of_mul_eq_mul_left` 签名要求 $0 < m$)。

*常见错误*:对含自由变量的命题 `decide`(直接报错);对大数字面量 `decide`(超时)。

*纸面*:"显然 $0 < 2$"。

== #text(fill: c-absurd)[`absurd`]:矛盾收尾

*证明原句*:"若 $n$ 奇,则 $n^2$ 奇,与 $n^2$ 偶矛盾,故 $n$ 偶"。

*用法*:`absurd h_1 h_2`,签名 $a -> not a -> b$:h_1 证 a,h_2 证 $not a$,得到任意 b。

*机制*:"矛盾推出一切"(ex falso quodlibet)的便捷封装;目标不必是 `False`——
任意目标都能由一对相反证据闭合。

*本项目实例*:`exact absurd (odd_mul_self ho) (even_ne_odd h)`——h₁ = $Od(n^2)$
(由奇性),h₂ = $not Ev(n^2)$(由互斥引理),结论 `Even n` 恰是当前目标。

*常见错误*:两个参数顺序反了(h₁ 是正题、h₂ 是反题);忘记 `absurd` 的结论是
*任意*类型,恰可用于"排除法"收尾。

*纸面*:"与……矛盾,故结论成立"。

== #text(fill: c-omega)[`omega`]:线性算术决策程序

*证明原句*:"$2a = 2b + 1$:左边是 2 的倍数、右边模 2 余 1,矛盾"(引理 2,全文唯一一处)。

*用法*:对线性 ℕ/ℤ 算术目标,自动判定并给出证明项——不搜索证明,而是直接判定。

*机制*:见下方流水线图。

#align(center, diagram(
  spacing: 1.9em,
  node((0, 0), nbox([上下文 + 目标], c-gray)),
  node((0, 1), nbox([收集线性约束 \
    $2a$, $n + 1$, $dots$], c-blue)),
  node((0, 2), nbox([非线性子项原子化 \
    $k dot k -> "atom"$], c-gray)),
  node((0, 3), nbox(["ℤ" 线性判定 \
    分支消解], c-blue)),
  node((0, 4), nbox([反射构造证明项], c-pink)),
  edge((0, 0), (0, 1), "-|>", label: [#text(fill: c-omega)[`omega` 启动]]),
  edge((0, 1), (0, 2), "-|>"),
  edge((0, 2), (0, 3), "-|>"),
  edge((0, 3), (0, 4), "-|>"),
))

#fignote(
  [决策程序:直接判定真假并反射出证明项——内核可验证,不依赖 tactic 可靠性],
  [能处理:加减、常数乘除($2a$、$q / 2$)、比较、字面量、ℕ↔ℤ 转换;不能处理:变量相乘(非线性),此类项被当作不透明原子],
  [`Classical.choice` 公理仅由此进入依赖;含平方的步骤全部留给显式 `rw`——这正是"等式变形归 `rw`、一句话线性矛盾归 `omega`"的分工线],
)

*常见错误*:对非线性目标 `omega`(报错或原子化后判不出);期望它做等式变形
(那是 `rw` 的职责)。

*纸面*:"显然 / 由奇偶性知矛盾 / 简单计算可得"。

== 概念:什么是构造子(用证明原句看)

#infobox[
  *构造子 = 归纳类型的"造值规则"*。每个归纳类型在定义时列出若干构造子——
  每种造出一个该类型值的方式;该类型的*所有*值都恰好是构造子按某种方式组合
  出来的,没有例外。构造子本质是函数:输入分量,返回该类型的值。
  *证明也是值*,所以证明也有构造子——它们正是"推理规则"的形式化身。
]

顺着自然语言证明的原句看:

#table(
  columns: (0.42fr, 0.58fr),
  align: (left, left),
  inset: (x: 6pt, y: 10pt),
  stroke: (x: none, y: 0.4pt + luma(200)),
  table.header(hc[*证明原句*], hc[*构造子视角*]),
  [①"$0 = 2 dot 0$,偶"(基例)],
    list([*造值*:`Even 0` 的证明就是 $exists k, 0 = 2k$ 的一个值,由 $exists$ 的构造子 `Exists.intro` 造出:分量 $k := 0$ 与等式证明 `rfl`],[*写法*:`⟨0, rfl⟩` 是它的匿名构造子糖——由期望类型自动找到 `Exists.intro` 并填分量]),
  [②"若 $n$ 偶,*设* $n = 2k$"],
    list([*拆值*:"设"就是 `cases he`:把 $Ev(n)$ 的证明值反过来读——它由 `Exists.intro` 造出,故必是某对 $(k, "等式")$,拆出 witness 与等式],[*穷尽性*:每个值必由某个构造子造出,所以按构造子分情形不会遗漏]),
  [②"则 $n + 1 = 2k + 1$,奇"],
    list([*造值*:"$n+1$ 是奇" = 造出一个 $Od(n+1)$ 的证明 = `Or.inr`(装着 $⟨k, …⟩$)],[*"要么"的形式化*:非奇即偶里的"要么",就是 `Or` 的两个构造子 `Or.inl` / `Or.inr`]),
  [⑤"2 整除两数 ⇒ 2 整除 gcd"],
    list([*现场造证明*:`Nat.dvd_gcd` 的两个实参 $2 divides 2a$、$2 divides 2b$ 由 `⟨a, rfl⟩` 当场构造——仍是 $exists$ 构造子:商 $a$ + 自反等式]),
  [⑥"1 既偶又奇——矛盾"],
    list([*零构造子*:`False` 没有任何构造子——没有任何造值规则能造出它;唯一的途径是真正的矛盾],[*互斥的本质*:$Ev(1)$ 的证明(由 $exists$ 造:$1 = 2c$)与 $Od(1)$ 的证明(由 $exists$ 造:$1 = 2 dot 0 + 1$)描述了两种不相容的造值方式,引理 2 形式化这一点],[*写法*:`absurd` 把两份证据相撞,得到任意命题]),
)

数据与证明同构——都是构造子树:

#align(center, diagram(
  spacing: 2em,
  node((0, -0.5), nbox([数据世界:$3 : NN$], c-blue)),
  node((0, 0.6), nbox([`succ`], c-gray)),
  node((0, 1.6), nbox([`succ`], c-gray)),
  node((0, 2.6), nbox([`succ`], c-gray)),
  node((0, 3.6), nbox([`zero`], c-gray)),
  node((2.6, -0.5), nbox([命题世界:$h : Od(3)$], c-pink)),
  node((2.6, 0.6), nbox([`Exists.intro`], c-blue)),
  node((2, 1.6), nbox([witness \ $k := 1$], c-gray)),
  node((3.2, 1.6), nbox([等式证明 \ $3 = 2 dot 1 + 1$(`rfl`)], c-gray)),
  edge((0, -0.5), (0, 0.6), "-|>"), edge((0, 0.6), (0, 1.6), "-|>"),
  edge((0, 1.6), (0, 2.6), "-|>"), edge((0, 2.6), (0, 3.6), "-|>"),
  edge((2.6, -0.5), (2.6, 0.6), "-|>"),
  edge((2.6, 0.6), (2, 1.6), "-|>"), edge((2.6, 0.6), (3.2, 1.6), "-|>"),
))

#fignote(
  [左树:数据 $3$ 由构造子 `succ` 套三层、底端 `zero`——数字就是构造子树],
  [右树:证明 $h$ 由构造子 `Exists.intro` 造出,两个分量分别是 witness $k = 1$ 与等式证明;证明即推理规则的组合],
  [两棵树结构完全同型——这正是 Curry–Howard 对应的直观:命题世界的构造子 = 推理规则],
  [注意 `Even` / `Odd` 本身是 `def` 包装,不是构造子;真正的构造子来自底层的 $exists$、$or$、$and$ 等归纳类型],
)

// ============================================================ 3 记号速查表
= 记号速查表

== 命令层

#dict2(
  (`notation "ℕ" => Nat`, [记号声明命令:`"ℕ"` 是被定义的字面符号,`=>` 读"展开为"。4.7 core 未预定义,缺了这行 `ℕ` 会被静默捕获为自动绑定的隐式变量]),
  (`def`, [定义命令:引入函数/谓词/类型]),
  (`theorem`, [定理命令:体必须是证明项]),
  (`#print axioms X`, [`#` 开头为编译期命令;打印 X 依赖的公理,出现 `sorryAx` 即证明未完成]),
  ([`namespace X` / `end X`], [命名空间:其间声明的全名加前缀 `X.`]),
  ([`/-! ... -/` 与 `--`], [模块文档注释与行注释]),
)

== 表达式层

#dict2(
  ([`(x : T)` / `{x : T}`], [绑定器:名字 + 冒号 + 类型;圆括号显式参数,花括号隐式参数(自动推断)]),
  ([`: Prop`], [结果类型:`Even n` 是命题而非数据]),
  ([`:=` 与 `=`], [`:=` 是"定义为";`=` 是相等谓词,二者不同]),
  (`∃ k, P k`, [$exists k, P(k)$;归纳类型 `Exists`,构造子 `Exists.intro w h`]),
  ([`A ∨ B` / `A ∧ B`], [$or$ 与 $and$;`∧` 右结合,构造子 `Or.inl`/`Or.inr`]),
  ([`¬ A` / `a ≠ b`], [$not A$ 定义为 $A -> "False"$;`Ne` 定义为 $not (a = b)$]),
  (`x ∣ y`, [整除:ℕ 上定义为 $exists c, y = x dot c$]),
  (`2 * q * q`, [`*` 左结合,即 $(2q) dot q = 2q^2$]),
  (`⟨e₁, e₂, …⟩`, [匿名构造子:按期望类型填构造子分量]),
  (`(t : T)`, [类型标注:指导 elaborator]),
  ([`e.symm` / `h₁.trans h₂`], [点记号 = `Eq.symm e`;传递 = $a = b$, $b = c$ 推 $a = c$]),
  (`_hq`, [下划线开头:有意不用的绑定]),
  (`False`, [空命题;能证出即假设矛盾]),
)

== 策略层

#dict2(
  (`by ...`, [开启策略模式]),
  (`intro x h`, [对 `∀/→/¬` 目标引入假设;支持嵌套匿名构造子模式]),
  (`exact e`, [用证明项直接闭合目标]),
  ([`cases h with | intro a ha =>`], [按构造子解构 h]),
  ([`induction n with | zero => | succ n ih =>`], [归纳;`ih` 为归纳假设]),
  (`rw [l₁, l₂]`, [依序重写目标(左端 → 右端),结束自动尝试 `rfl`]),
  ([`rw [← l]` / `rw [l] at h`], [反向重写 / 改写假设]),
  (`refine ⟨_, ?_⟩`, [构造一半,`?_` 留待证子目标]),
  (`have h : P := by ...`, [证明内部声明中间引理]),
  (`calc`, [链式等式,每行 `_ = rhs := 理由`]),
  (`absurd h₁ h₂`, [$a -> not a -> b$:矛盾推出任意命题]),
  (`omega`, [线性算术决策程序(详见第 2 节)]),
  (`decide`, [可判定命题直接计算真值]),
  (`rfl`, [自反:两边可定义归约到同一项]),
)

// ============================================================ 4 奇偶性引理库
= 奇偶性引理库(`IrrationalTwo/Basic.lean`)

== 定义:偶数与奇数

#stmt(
"def Even (n : ℕ) : Prop := ∃ k, n = 2 * k
def Odd  (n : ℕ) : Prop := ∃ k, n = 2 * k + 1",
$ Ev(n) &:= exists k in NN, n = 2k \
    Od(n) &:= exists k in NN, n = 2k + 1 $,
)

*逐符号*:`def` 定义命令;`(n : ℕ)` 显式参数;`: Prop` 说明结果是命题;`:=`
定义为(区别于相等 `=`);`∃ k,` 存在量词绑定 witness。

== 基例:`even_zero` 与 `odd_one`

#align3(
  (lean("theorem even_zero : Even 0 := ⟨0, rfl⟩"), [$Ev(0)$: $0 = 2 dot 0$], [0 是偶数。`⟨0, rfl⟩` 是匿名构造子:期望类型 $exists k, 0 = 2k$ 自动选中构造子 `Exists.intro`,第 1 分量 `0` 是 witness,第 2 分量 `rfl` 是等式 $0 = 2 dot 0$ 的自反证明——完全等价于写全名 `Exists.intro 0 rfl`]),
  (lean("theorem odd_one : Odd 1 := ⟨0, rfl⟩"), [$Od(1)$: $1 = 2 dot 0 + 1$], [1 是奇数,证明同样是 $exists$ 构造子造的:`⟨0, rfl⟩` 给 witness 0 与等式 $1 = 2 dot 0 + 1$;主定理第 5 步要用它]),
)

== 引理 1:每个自然数非奇即偶(`even_or_odd`)

#stmt(
"theorem even_or_odd (n : ℕ) : Even n ∨ Odd n := by ...",
$ forall n in NN, Ev(n) or Od(n) $,
)

*自然语言*:对 $n$ 归纳。基例 $0 = 2 dot 0$;归纳步:若 $n = 2k$ 则
$n+1 = 2k+1$;若 $n = 2k+1$ 则 $n+1 = (2k+1)+1 = 2k+(1+1) = 2k+2 = 2(k+1)$。

#align3(
  (lean("induction n with
| zero => ...
| succ n ih => ..."), [$n = 0$ 及 $n -> n + 1$], [对 n 归纳;`ih` 是归纳假设]),
  (lean("| zero => exact Or.inl even_zero"), $Ev(0)$, [基例:0 是偶数,直接引用已有引理]),
  (lean("cases ih with
| inl he => ...
| inr ho => ..."), $Ev(n) or Od(n)$, [按归纳假设分"偶 / 奇"两种情形。`inl` / `inr` 是 $or$ 的两个构造子(非关键字):`inl` 分支拿到*左边*证明 `he : Ev(n)`,`inr` 分支拿到*右边*证明 `ho : Od(n)`;分支名必须与构造子名一致,分量名可自定]),
  (lean("cases he with | intro k hk =>"), $n = 2k$, [解构存在命题。$exists$ 的构造子叫 `intro`(唯一),`cases` 按名找到它,拆出 witness `k` 与等式 `hk : n = 2 * k`——纸面的"设 n = 2k"即取出现场;每个值必由构造子造出,故按构造子分情形不遗漏]),
  (lean("exact Or.inr ⟨k, by rw [hk]⟩"), $n + 1 = 2k + 1$, [n 偶则 n+1 奇。`Or.inr` 把"奇"装进 $or$ 的*右边*;`⟨k, by rw [hk]⟩` 匿名构造子:witness `k` + 等式证明(`rw [hk]` 代入后两边定义归约相同,自动 `rfl` 收尾)——纸面这句话就是"n+1 = 2k+1,是奇数",说出口即打上"右边"标签]),
  (lean("cases ho with | intro k hk =>"), $n = 2k + 1$, [奇情形]),
  (lean("exact Or.inl ⟨k + 1, by rw [Nat.succ_eq_add_one,
          hk, Nat.mul_add 2 k 1, Nat.mul_one, Nat.add_assoc]⟩"),
    $n + 1 = (2k+1)+1 = 2k+(1+1) = 2k+2 = 2(k+1)$,
    [n 奇则 n+1 偶。这次用*左*构造子 `Or.inl`,witness 换成 $k+1$;重写链依次:后继记法、代入 n = 2k+1、分配律、乘 1 约去、加法移括号——注意 `inl` / `inr` 的选择由结论在 $or$ 中的位置决定,由分量类型自动检查]),
)

此引理不依赖任何公理。

#align(center, diagram(
  spacing: 1.9em,
  node((0, 0), nbox([$Ev(0)$ · $0 = 2 dot 0$,偶], c-blue)),
  node((0, 1), nbox([$Od(1)$ · $2 dot 0 + 1$,奇], c-gray)),
  node((0, 2), nbox([$Ev(2)$ · $2(0+1)$,偶], c-blue)),
  node((0, 3), nbox([$Od(3)$ · $2 dot 1 + 1$,奇], c-gray)),
  node((0, 4), nbox([$dots.h.c$ · 交替延伸], c-gray)),
  edge((0, 0), (0, 1), "->", label: [$+1$ · #text(fill: c-rw)[`rw` 代入]]),
  edge((0, 1), (0, 2), "->", label: [$+1$ · #text(fill: c-rw)[`rw` 代入]]),
  edge((0, 2), (0, 3), "->", label: [$+1$ · #text(fill: c-rw)[`rw` 代入]]),
  edge((0, 3), (0, 4), "->", label: [$+1$ · #text(fill: c-rw)[`rw` 代入]]),
))

#fignote(
  [归纳步的二分循环:沿自然数每 $+1$,偶奇交替——这正是引理 1 归纳步的两个分支],
  [本图是整个证明大厦的"地基节奏":后面所有奇偶推理都建立在这条交替链上],
  [`even_or_odd` 对任意 $n$ 给出归属;基例 $Ev(0)$ 由 `even_zero` 提供],
)

== 逐符号注解:每个符号的作用

=== 片段 1:`theorem even_zero : Even 0 := ⟨0, rfl⟩`

*目标命题*:$Ev(0)$,即 $exists k in NN, 0 = 2k$。

#tok(
  (`theorem`, [关键字], [引入一条定理;其体必须是一个*证明项*(能通过类型检查为该命题的证明)]),
  (`even_zero`, [名字], [本定理的名称;全名 `IrrationalTwo.even_zero`]),
  (`:`, [冒号], [分隔"名字"与"类型"——这里类型就是要证的命题 $Ev(0)$]),
  (`Even`, [谓词名], [定义的谓词:函数 $NN -> "Prop"$]),
  (`0`, [参数], [代入 $n = 0$;命题 $Ev(0)$ 按 `Even` 的定义展开为 $exists k, 0 = 2k$]),
  (`:=`, [定义体分隔], ["定义为";之后是证明项。注意与相等 `=` 的区别]),
  (`⟨`, [匿名构造子·开始], [按*期望类型*填写构造子:期望类型是 `Exists`,等价于写 `Exists.intro _ _`]),
  (`0`, [witness], [第一个分量:存在量词的见证值 $k := 0$]),
  (`,`, [分量分隔], [分隔 witness 与其性质的证明]),
  (`rfl`, [自反性], [第二个分量:$0 = 2 dot 0$ 的证明——右端经计算归约为 $0$,两边定义相等]),
  (`⟩`, [匿名构造子·结束], [与 `⟨` 配对;整个 `⟨0, rfl⟩` #sym.arrow.l.r `Exists.intro 0 rfl`]),
)

=== 片段 2:`| inl he => ...`(引理 1 归纳步)

`cases ih with` 按归纳假设 $Ev(n) or Od(n)$ 分情形:

#tok(
  (`|`, [分支条], [开启一个情形分支;`induction`/`cases` 的 `with` 后逐个列出]),
  (`inl`, [构造子名], [`Or` 的左构造子 `Or.inl`:本情形对应归纳假设的*左半*(n 是偶数)]),
  (`he`, [绑定名], [给该情形携带的证明起名:`he : Ev(n)`(名字任意,`inl h` 亦可)]),
  (`=>`, [箭头], [之后(缩进块)是该情形的证明体]),
  (`...`, [省略], [此处实际是 `cases he with | intro k hk => ...`:继续解构 `he`]),
)

=== 片段 3:`| inr ho => ...`

#tok(
  (`|`, [分支条], [第二个情形分支]),
  (`inr`, [构造子名], [`Or` 的右构造子 `Or.inr`:本情形对应归纳假设的*右半*(n 是奇数)]),
  (`ho`, [绑定名], [`ho : Od(n)`]),
  (`=>`, [箭头], [证明体:本例证 `Ev(n + 1)`,即 $n+1 = 2(k+1)$]),
)

=== 片段 4:`⟨k, by rw [hk]⟩`(嵌在 `exact Or.inr ⟨k, by rw [hk]⟩`)

*期望类型*:`Odd (n + 1)`,按定义展开为 $exists k', n + 1 = 2k' + 1$。

#tok(
  (`⟨`, [匿名构造子·开始], [填 `Exists.intro` 的两个分量]),
  (`k`, [witness], [取 $k' := k$(与解构出的 k 相同)]),
  (`,`, [分量分隔], []),
  (`by`, [策略模式开关], [第二分量不是单个证明项,而是一串*策略*;目标是 $n + 1 = 2k + 1$]),
  (`rw`, [重写策略], [见第 2 节:按等式改写目标,结束后自动尝试 `rfl`]),
  (`[`, [清单开始], [`rw` 的引理清单开始]),
  (`hk`, [清单项], [假设 `hk : n = 2 * k`:把目标中所有 $n$ 替换为 $2k$]),
  (`]`, [清单结束], []),
  (`⟩`, [匿名构造子·结束], []),
)

*整段效果*:目标 $n + 1 = 2k + 1$ 在 `rw [hk]` 后变为 $2k+1+1 = 2k+1$ 的后继形式
$succ(2k) = 2k+1$——两边经定义展开(自然数加法对后继的计算)归约为同一项,
`rw` 的自动 `rfl` 闭合目标。

== 引理 2:奇偶互斥(`even_ne_odd`)

#stmt(
"theorem even_ne_odd {n : ℕ} (h1 : Even n) (h2 : Odd n) : False := by ...",
$ Ev(n) -> Od(n) -> "False" $,
)

*自然语言*:设 $n = 2a$ 且 $n = 2b + 1$,则 $2a = 2b + 1$:左端为偶、右端为奇,矛盾。

#align3(
  (lean("cases h1 with | intro a ha => ..."), $n = 2a$, [解构偶数假设]),
  (lean("cases h2 with | intro b hb => ..."), $n = 2b + 1$, [解构奇数假设]),
  (lean("omega"), $2a = 2b+1 "矛盾"$, [`omega`:线性算术决策程序,机械化"左偶右奇"这一句]),
)

`{n : ℕ}` 花括号 = 隐式参数,调用时自动推断。这是全文唯一真正需要 `omega` 处,
也是 `Classical.choice` 进入公理依赖的唯一来源。

== 引理 3:偶数的平方是偶数(`even_mul_self`)

#stmt(
"theorem even_mul_self {n : ℕ} (h : Even n) : Even (n * n) := by ...",
$ Ev(n) -> Ev(n^2) $,
)

辅助恒等式(先证 `mul_two_mul_self : k * (2 * k) = 2 * (k * k)`,即
$k(2k) = 2(k^2)$:由交换律 $k(2k) = (2k)k$,再由结合律 $= 2(k dot k)$):

#align3(
  (lean("cases h with | intro k hk => ..."), $n = 2k$, [解构]),
  (lean("refine ⟨2 * (k * k), ?_⟩"), $"claim:" n^2 = 2 dot (2k^2)$, [猜出 witness $2k^2$;`?_` 留下待证等式]),
  (lean("rw [hk, Nat.mul_assoc, mul_two_mul_self]"),
    $n^2 = (2k)^2 = 2 dot (k dot 2k) = 2 dot (2 dot k^2)$,
    [代入 n = 2k;结合律;用辅助恒等式 $k(2k) = 2(k^2)$]),
)

== 引理 4:奇数的平方是奇数(`odd_mul_self`)

#stmt(
"theorem odd_mul_self {n : ℕ} (h : Odd n) : Odd (n * n) := by ...",
$ Od(n) -> Od(n^2) $,
)

*自然语言*:设 $n = 2k + 1$。技巧:只把*单独的加项* $n$ 换成 $2k+1$,
保持 $n k$ 不动,避免展开 $k^2$:
$ n^2 = n (2k+1) = 2(n k) + n = 2(n k) + (2k+1) = 2(n k+k) + 1 $.

#align3(
  (lean("calc n * n
    = n * (2 * k + 1) := by rw [hk]"), $n^2 = n(2k+1)$, [`calc` 链首行;代入后两边同形]),
  (lean("  _ = n * (2 * k) + n * 1 := Nat.mul_add n (2 * k) 1"),
    $n(2k+1) = n dot 2k + n dot 1$, [分配律(直接引用引理项)]),
  (lean("  _ = 2 * (n * k) + n := by rw [Nat.mul_one,
          Nat.mul_comm n (2 * k), Nat.mul_assoc 2 k n, Nat.mul_comm k n]"),
    $n dot 2k + n = 2(n k) + n$, [乘 1 约去;交换、结合、再交换:把 $n dot 2k$ 整形为 $2(n k)$]),
  (lean("refine ⟨n * k + k, ?_⟩; rw [key]"), $n^2 = 2(n k) + n$, [witness $n k+k$;用中间等式改写 $n^2$]),
  (lean("have step1 : 2 * (n * k) + n
        = 2 * (n * k) + (2 * k + 1) := by rw [hk]"),
    $2(n k) + n = 2(n k) + (2k+1)$, [只把单独加项 n 换成 2k+1]),
  (lean("rw [step1, ← Nat.add_assoc, ← Nat.mul_add]"),
    $= (2n k + 2k) + 1 = 2(n k+k) + 1$,
    [`←` 反向重写:移括号后按分配律提取公因子 2]),
)

== 引理 5(关键):平方是偶 ⇒ 本身是偶(`even_of_mul_self_even`)

#keybox[*连接奇偶性与无理性的核心接口*:第 5 节主定理的第 1、3 步都靠它。]

#stmt(
"theorem even_of_mul_self_even {n : ℕ} (h : Even (n * n)) : Even n := by ...",
$ Ev(n^2) -> Ev(n) $,
)

*自然语言*:排除法——$n$ 非奇即偶;若 $n$ 奇则 $n^2$ 奇(引理 4),与 $n^2$ 偶矛盾。

#align3(
  (lean("cases even_or_odd n with
| inl he => exact he"), $Ev(n) or Od(n)$, [引理 1 二分;偶情形即所证]),
  (lean("| inr ho => exact absurd (odd_mul_self ho) (even_ne_odd h)"),
    $Od(n) -> Od(n^2) -> "矛盾"$,
    [奇情形:`odd_mul_self ho` 得 $Od(n^2)$,与假设 `h : Ev(n^2)` 相撞。`absurd` 的签名是 $a -> not a -> b$:第 1 参证 $a$、第 2 参证 $not a$、结论取*任意*命题——此处恰为当前目标 $Ev(n)$;纸面:"与矛盾,故 n 偶"]),
)

#align(center, diagram(
  spacing: 3em,
  node((1, 0), nbox([任意 $n in NN$], c-gray)),
  node((0, 1), nbox([$Ev(n)$ \
    $n = 2k$:偶], c-blue)),
  node((2, 1), nbox([$Od(n)$ \
    $n = 2k+1$:奇], c-blue)),
  node((0, 2), nbox([$Ev(n^2)$ \
    $(2k)^2 = 2(2k^2)$:偶² 仍偶], c-gray)),
  node((2, 2), nbox([$Od(n^2)$ \
    $(2k+1)^2 = 2(n k+k)+1$:奇² 仍奇], c-gray)),
  node((1, 3), nbox([$Ev(n^2)$ 与 $Od(n^2)$ 互斥 \
    引理 2:偶 $!= $ 奇], c-gray)),
  node((1, 4), nbox([$Ev(n^2) -> Ev(n)$ \
    平方偶则根偶], c-pink)),
  edge((1, 0), (0, 1), "-|>", label: [#text(fill: c-accent)[引理 1] · #text(fill: c-cases)[`cases`]]),
  edge((1, 0), (2, 1), "-|>", label: [#text(fill: c-accent)[引理 1] · #text(fill: c-cases)[`cases`]]),
  edge((0, 1), (0, 2), "-|>", label: [引理 3]),
  edge((2, 1), (2, 2), "-|>", label: [引理 4]),
  edge((0, 2), (1, 3), "-|>"),
  edge((2, 2), (1, 3), "-|>", label: [互斥]),
  edge((1, 3), (1, 4), "-|>", label: [#text(fill: c-hyp)[排除奇情形] · #text(fill: c-absurd)[`absurd`]]),
))

#fignote(
  [排除法结构:一次二分(`even_or_odd`)得到左右两支;左支(偶)直接是结论],
  [右支(奇)经引理 4 传到平方层,与假设 $Ev(n^2)$ 在引理 2(互斥)处相撞],
  [红粉节点 = 关键引理本身;它正是第 5 节主定理第 1、3 步的引擎],
)

// ============================================================ 5 主定理
= 主定理(`IrrationalTwo.lean`)

== 核心事实:`no_square_is_twice_square`

#keybox[*全文的关键事实*:既约分数的平方不可能是 2。第 1、3 步引用引理 5,第 5 步用引理 2 收尾。]

#stmt(
"theorem no_square_is_twice_square (p q : ℕ)
    (hcop : Nat.gcd p q = 1) (hsq : 2 * q * q = p * p) : False := by",
$ gd(p,q) = 1 -> 2q^2 != p^2 $,
)

*自然语言*(反证):注:假设里不需要 $q != 0$——$gd(p,q) = 1$ 已排除 $q = 0$。

#align3(
  (lean("rw [Nat.mul_assoc] at hsq"), $2q^2 "记为" 2(q dot q)$, [统一结合次序(`at` 改写假设而非目标)]),
  (lean("cases even_of_mul_self_even (⟨q * q, hsq.symm⟩
        : Even (p * p)) with | intro a ha =>"),
    $Ev(p^2) -> p = 2a$,
    [#step[第 1 步]:$p^2 = 2q^2$ 说明 $p^2$ 偶(`hsq.symm` 取对称);引理 5 得 $p = 2a$]),
  (lean("rw [ha, Nat.mul_assoc, Nat.mul_comm 2 a,
        ← Nat.mul_assoc a a 2, Nat.mul_comm (a * a) 2] at hsq"),
    $2q^2 = (2a)^2 = 2(a dot 2a) = 2((a dot a) dot 2) = 2(2(a dot a))$,
    [#step[第 2 步(变形)]:代入 $p = 2a$ 后逐项整形右端]),
  (lean("exact Nat.eq_of_mul_eq_mul_left (by decide : (0 : ℕ) < 2) hsq"),
    $q^2 = 2a^2$,
    [两边除以 2($0 < 2$ 由 `decide` 计算;4.7 core 该引理要求正性假设)]),
  (lean("cases even_of_mul_self_even (⟨a * a, hq2⟩
        : Even (q * q)) with | intro b hb =>"),
    $Ev(q^2) -> q = 2b$, [#step[第 3 步]:与第 1 步同构]),
  (lean("rw [ha, hb] at hcop"), $gd(p,q) = gd(2a, 2b) = 1$, [代入既约性]),
  (lean("have hdvd : 2 ∣ Nat.gcd (2 * a) (2 * b)
      := Nat.dvd_gcd ⟨a, rfl⟩ ⟨b, rfl⟩"),
    $2 divides 2a, 2 divides 2b -> 2 divides gd(2a,2b)$,
    [#step[第 4 步]:整除定义展开 $2 divides x equiv exists c, x = 2c$;`⟨a, rfl⟩` 现场造证明:witness(商)$a$ + 自反等式 $2a = 2 dot a$;`Nat.dvd_gcd` 直接以引理项作实参,不经策略]),
  (lean("rw [hcop] at hdvd"), $2 divides 1$, [代入 $gd(2a,2b) = 1$]),
  (lean("cases hdvd with | intro c hc =>
        exact even_ne_odd (⟨c, hc⟩ : Even 1) odd_one"),
    $1 = 2c "偶,但" 1 = 2 dot 0 + 1 "奇" -> "矛盾"$,
    [#step[第 5 步]:`cases hdvd` 从 $2 divides 1$ *取出*商 $c$ 与等式 $1 = 2c$(造值时塞进去的 witness 被反着读出),即 1 是偶数;与 `odd_one : Od(1)` 相撞——两份证据描述不相容的造值方式,由引理 2(内部 `omega`)判矛盾]),
)

#align(center, diagram(
  spacing: 3.1em,
  node((0, 0), nbox([*假设* $sqrt(2) = p \/ q$ 既约 \
    $q != 0$, $gd(p,q) = 1$ \
    既约 = 分子分母互质], c-pink)),
  node((0, 1), nbox([$p^2 = 2q^2$ \
    平方假设(记作 `hsq`)], c-gray)),
  node((0, 2), nbox([*第 1 步* $p = 2a$ \
    $Ev(p^2) -> Ev(p)$ \
    偶性从平方传到根:p 拆半], c-blue)),
  node((0, 3), nbox([*第 2 步* $q^2 = 2a^2$ \
    代入后两边除以 2], c-gray)),
  node((0, 4), nbox([*第 3 步* $q = 2b$ \
    同构:q 拆半], c-blue)),
  node((0, 5), nbox([*第 4 步* $2 divides gd(2a, 2b)$ \
    2 是两数的公约数], c-gray)),
  node((0, 6), nbox([*第 5 步* $2 divides 1$ 与 $Od(1)$ 矛盾 \
    1 既"偶"又"奇"], c-blue)),
  node((0, 7), nbox([*结论* 不存在这样的 $p, q$ \
    $sqrt(2) in.not QQ$:不是分数], c-pink)),
  edge((0, 0), (0, 1), "-|>", label: [#raw("hsq") · #text(fill: c-rw)[`rw`]]),
  edge((0, 1), (0, 2), "-|>", label: [#raw("ha") · #text(fill: c-accent)[引理 5] · #text(fill: c-cases)[`cases`]]),
  edge((0, 2), (0, 3), "-|>", label: [#raw("hq2") · #text(fill: c-hyp)[消去 2] · #text(fill: c-rw)[`rw`] + #text(fill: c-decide)[`decide`]]),
  edge((0, 3), (0, 4), "-|>", label: [#raw("hb") · #text(fill: c-accent)[引理 5] · #text(fill: c-cases)[`cases`]]),
  edge((0, 4), (0, 5), "-|>", label: [#raw("hcop") · #text(fill: c-have)[`have`] + #text(fill: c-accent)[`Nat.dvd_gcd`]]),
  edge((0, 5), (0, 6), "-|>", label: [#text(fill: c-accent)[引理 2] · #text(fill: c-rw)[`rw`] + #text(fill: c-cases)[`cases`]]),
  edge((0, 6), (0, 7), "-|>", label: [#text(fill: c-hyp)[矛盾] · #text(fill: c-exact)[`exact`]]),
))

#fignote(
  [反证法骨架:粉红节点 = 假设与结论;蓝节点 = 每步产出一个新的奇偶事实;灰节点 = 中间代数变形],
  [边上的等宽标签(`hsq`/`ha`/`hq2`/`hb`/`hcop`)是本节三栏表中对应行的 *Lean 假设名*,图文可互相对照],
  [两条"引理 5"边 = 奇偶信息从平方传到根:`Ev(p^2) -> Ev(p)` 与 `Ev(q^2) -> Ev(q)`],
  ["消去 2" 边 = `Nat.eq_of_mul_eq_mul_left` 除法消去律($0 < 2$ 保证合法)],
  [最后一步 $2 divides 1$ 与 $Od(1)$ 相撞,由引理 2(奇偶互斥)得出矛盾],
)

== 主定理:`sqrt_two_irrational`

#keybox[*最终结论*——√2 是无理数:]

#stmt(
"theorem sqrt_two_irrational :
    ¬ ∃ p q : ℕ, q ≠ 0 ∧ Nat.gcd p q = 1 ∧ 2 * q * q = p * p := by",
text(fill: c-danger)[
  $ not exists p, q in NN: q != 0 and gd(p,q) = 1 and 2q^2 = p^2 $],
)

*自然语言*:$sqrt(2)$ 不能写成既约分数 $p \/ q$,即 $sqrt(2) in.not QQ$
(Lean 4.7 core 无 $QQ$ 类型,故用既约分数形式陈述,二者等价)。

#align3(
  (lean("intro ⟨p, q, _hq, hcop, hsq⟩"), $"假设:" 2q^2 = p^2 "既约"$,
    [证 `¬A` 即"设 A 导出矛盾"(`¬ A` 定义为 `A -> "False"`)。`⟨…⟩` 在此是*解构模式*:平铺穿过 $exists p, exists q, A_0 and A_1 and A_2$ 三层,一次拆出 5 个绑定(两个 witness + 三个证明),等价于连续五次单层解构;`_hq` 下划线 = 有意不用——分母非零被既约性蕴含]),
  (lean("exact no_square_is_twice_square p q hcop hsq"), $"False"$,
    [核心事实当*函数调用*:实参 $p$、$q$ 是数据,(`hcop`、`hsq`)是证明,类型逐一吻合,返回值 `False` 即当前目标——定理即函数、证明即值(Curry–Howard);外壳定理一两行收工,重活都在引理里]),
)

`#print axioms` 的自检在构建时打印依赖:`[propext, Classical.choice, Quot.sound]`。

== 逐层拆解:这两行证明

#align(center, diagram(
  spacing: 2.4em,
  node((0, 0), nbox([*目标* `¬ ∃ p q : ℕ, …`], c-pink)),
  node((0, 1), nbox([*引入的假设* \
    `∃ p, ∃ q, A₀ ∧ A₁ ∧ A₂` \
    ($A₀$: $q != 0$, $A₁$: $gd(p,q) = 1$, $A₂$: $2q^2 = p^2$)], c-blue)),
  node((-2, 2), nbox([`p` · 分子], c-blue)),
  node((-1, 2), nbox([`q` · 分母], c-blue)),
  node((0, 2), nbox([`_hq` \
    $q != 0$ \ 不用], rgb("#dbf0e0"))),
  node((1, 2), nbox([`hcop` \
    既约性], rgb("#dbf0e0"))),
  node((2, 2), nbox([`hsq` \
    平方假设], rgb("#dbf0e0"))),
  edge((0, 0), (0, 1), "-|>", label: [#text(fill: c-intro)[`intro`] · #text(fill: c-hyp)[模式 ⟨…⟩]]),
  edge((0, 1), (-2, 2), "->", stroke: c-accent, label: text(fill: c-accent)[$exists$]),
  edge((0, 1), (-1, 2), "->", stroke: c-accent, label: text(fill: c-accent)[$exists$]),
  edge((0, 1), (0, 2), "->", stroke: c-ok, label: text(fill: c-ok)[$and$]),
  edge((0, 1), (1, 2), "->", stroke: c-ok, label: text(fill: c-ok)[$and$]),
  edge((0, 1), (2, 2), "->", stroke: c-ok, label: text(fill: c-ok)[$and$]),
))

#fignote(
  [`¬ A` 的定义是 $A -> "False"$,所以 `intro` 对它做的事 = "把 A 收进上下文,目标降为 `False`"——这正是反证法在 Lean 里的形态],
  [假设 A 是三层嵌套:两个 $exists$ witness + 三个 $and$ 分量;解构模式 `⟨p, q, _hq, hcop, hsq⟩` 按从外到内平铺,一次拆出全部 5 个绑定,等价于连续五次单层解构],
  [下划线开头的 `_hq` 告诉编译器该绑定有意不用——分母非零其实已被既约性蕴含],
  [拆完后目标变为 `False`:能证出空命题,说明假设自相矛盾],
)

五个绑定与类型:

#table(
  columns: (0.18fr, 0.42fr, 0.4fr),
  align: (left, left, left),
  inset: (x: 6pt, y: 9pt),
  stroke: (x: none, y: 0.4pt + luma(200)),
  table.header(hc[*绑定*], hc[*类型*], hc[*含义*]),
  table.cell(`p`), table.cell($NN$), [分子],
  table.cell(`q`), table.cell($NN$), [分母],
  table.cell(`_hq`), table.cell(`q ≠ 0`), [分母非零(冗余,不用)],
  table.cell(`hcop`), table.cell(`Nat.gcd p q = 1`), [既约性],
  table.cell(`hsq`), table.cell(`2 * q * q = p * p`), [平方假设],
)

第二行是*函数应用*:

#align(center, diagram(
  spacing: 2.2em,
  node((0, 0), nbox([`p` · 分子], c-blue)),
  node((1, 0), nbox([`q` · 分母], c-blue)),
  node((2, 0), nbox([`hcop` · $gd(p,q) = 1$], rgb("#dbf0e0"))),
  node((3, 0), nbox([`hsq` · $2q^2 = p^2$], rgb("#dbf0e0"))),
  node((1.5, 1), nbox([`no_square_is_twice_square` \
    核心事实(第 5.1 节) \
    $NN -> NN -> (gd = 1) -> (2q^2 = p^2) -> "False"$], c-blue)),
  node((1.5, 2), nbox([`False` \
    恰为目标,证明完成], c-pink)),
  edge((0, 0), (1.5, 1), "->", label: [实参 1]),
  edge((1, 0), (1.5, 1), "->", label: [实参 2]),
  edge((2, 0), (1.5, 1), "->", label: [实参 3]),
  edge((3, 0), (1.5, 1), "->", label: [实参 4]),
  edge((1.5, 1), (1.5, 2), "-|>", label: [#text(fill: c-hyp)[返回值] · #text(fill: c-exact)[`exact` 闭合]]),
))

#fignote(
  [`exact e` 要求 e 的类型恰好等于当前目标;当前目标是 `False`,而核心事实的结论恰是 `False`],
  [`no_square_is_twice_square p q hcop hsq` 依次喂入 4 个实参(`_hq` 用不上),返回值类型即 `False`——与目标精确匹配],
  [定理即函数:数据参数($p$, $q$)与证明参数(`hcop`, `hsq`)地位相同,这正是 Curry–Howard 对应],
)

*整体读法*:两行连起来就是一句自然语言——*反证:设*既约分数 $p / q$ 满足
$p^2 = 2q^2$(`intro` 引入假设);*于是*由核心事实,$p$、$q$、互质、平方四个条件
一起导出矛盾(`exact` 调用),*所以*这样的 $p, q$ 不存在。外壳定理一两行收工,
重活都在引理里——这是 Lean 证明的典型分工。

// ============================================================ 7 附录
= 附录 A:core Nat 引理清单

#dict2(
  (`Nat.mul_assoc`, [$ (a b)c = a(b c) $ 结合律;用于 `Basic` 与主定理共 6 处]),
  (`Nat.mul_comm`, [$a b = b a$ 交换律;多处]),
  (`Nat.mul_add`, [$a(b+c) = a b + a c$ 右分配律;正向展开、反向提取公因子]),
  (`Nat.mul_one`, [$a dot 1 = a$ 单位律]),
  (`Nat.add_assoc`, [$(a+b)+c = a+(b+c)$ 加法结合;反向用于移括号]),
  (`Nat.succ_eq_add_one`, [$succ n = n + 1$ 后继记法]),
  (`Nat.dvd_gcd`, [$k divides m -> k divides n -> k divides gd(m,n)$;主定理第 4 步]),
  (`Nat.eq_of_mul_eq_mul_left`, [$0 < m -> m a = m b -> a = b$ 除法消去;主定理第 2 步(4.7 要求正性而非 $m != 0$)]),
  (`Nat.gcd`, [定义含 $gd(p,0) = p$ 等;作为假设出现]),
)

*定义展开两处*:`Even`/`Odd`(项目内定义)与 $2 divides x equiv exists c, x = 2c$ ——
所以 `⟨a, rfl⟩` 能直接构造 $2 divides 2a$,`cases` 能从 $2 divides 1$ 拆出 $1 = 2c$。

= 附录 B:形式工具 ↔ 纸面数学词汇

#dict2(
  (`Nat.mul_assoc`, ["结合律 / 重新加括号":利用结合律,将 $(2q)q$ 写成 $2(q dot q)$]),
  (`Nat.mul_comm`, ["交换律 / 调整次序":$k dot 2k = 2k dot k$]),
  (`Nat.mul_add`, [正向"分配律展开";反向"提公因子"]),
  (`Nat.mul_one`, ["乘 1 不变"——纸面常省略的一步]),
  ([`Nat.add_assoc`(反向)], ["移括号":把最后一项合并进来]),
  (`Nat.succ_eq_add_one`, ["记法转换":纸面不存在此步]),
  (`Nat.dvd_gcd`, [整句取代:"2 同时整除两数,而最大公约数是公约数,故 2 整除 gcd"]),
  (`Nat.eq_of_mul_eq_mul_left`, ["两边同除以 m";$0 < m$ 即"除法合法"]),
  (`rw`, [每次即纸面一句"代入 / 由…改写 / 即";自动 `rfl` = "两边显然相等"]),
  (`omega`, [纸面一带而过的"显然 / 由奇偶性知矛盾 / 简单计算可得"]),
  ([`∣` 的构造/解构], [构造 = "给出这个商 c";解构 = "由整除性取出这个商 c"]),
)

*分工线*:等式变形(展开、交换、提取、代入)归 `rw` + Nat 引理;"两边除以 2" 归
`Nat.eq_of_mul_eq_mul_left`;整除的给出/取出归匿名构造子 / `cases`;一句话的线性
奇偶矛盾归 `omega`。

= 附录 C:如何复核

```bash
cd IrrationalTwo
lake build          # 编译全部;末行打印公理依赖
```

任何一处 `sorry` 或循环论证都会使 `#print axioms` 出现 `sorryAx`。
在文件末尾追加 `#print axioms IrrationalTwo.某引理` 可单独查某条引理的公理;
`even_or_odd` 完全不依赖公理。
