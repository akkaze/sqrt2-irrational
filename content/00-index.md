# √2 是无理数

<p class="lede">一个可以自己动手验证的证明教程：从「类型即命题」讲到「无限递降」，最后落到一个能真的编译通过的 Lean 4 工程。</p>

两千多年前，毕达哥拉斯学派发现正方形的对角线与边长不可公度——找不到两个整数，使它们的比恰好等于 $sqrt(2)$。这个发现让「一切皆数」的信念第一次破裂。

今天要做的事情多了一层：不仅把证明写出来，还要写得让==计算机逐行检查==。检查器不会因为「显然」而放行，也不会因为「同理」而跳过。

## 这个教程怎么读

全书分**上下两篇**。上篇讲语言——类型、命题、构造子、策略，这些不涉及具体数学；下篇讲这道题——把 √2 的无理性一步一步拆成可以检查的步骤。

- **上篇（1–10 章）**只关心一件事：==看懂 Lean 在说什么==。这里出现的例子都是玩具例子，目的不是证明，而是建立直觉。
- **下篇（11–20 章）**才动真格：定义奇偶、证明分类与互斥、算出平方守恒、最后用强归纳堵死「更小的解」。
- 两篇之间没有硬门槛，但==跳过上篇直接看下篇会处处卡住==——那些 `rw`、`obtain`、`omega` 在上篇都拆开讲过。

<div class="part"><span class="tag">上篇</span><h2>基础：先学会这门语言</h2></div>
<p class="part-desc">十章，从「证明是一个项」讲到「凭什么相信这份证明」。不涉及 √2。

<h3 class="subgrp">语言：命题与类型</h3>
<div class="cards"><a href="01-curry-howard.html"><span class="num">01</span><span class="tt">类型即命题</span><span class="dd">Curry–Howard 同构：为什么证明就是一项</span></a><a href="02-types.html"><span class="num">02</span><span class="tt">Pi 与 Sigma</span><span class="dd">依赖类型的两大构造：对偶表、Subtype 与 Exists、Sort 层级</span></a><a href="03-tactics.html"><span class="num">03</span><span class="tt">形式化证明与策略</span><span class="dd">证明状态、三类动作、招式地图</span></a></div>

<h3 class="subgrp">证明工具：策略与记号</h3>
<div class="cards"><a href="04-tactics-basic.html"><span class="num">04</span><span class="tt">拆与收</span><span class="dd">七个基本招式：rw / rfl / intro / exact / cases / obtain / induction</span></a><a href="05-tactics-structure.html"><span class="num">05</span><span class="tt">构造与判定</span><span class="dd">refine / have / calc / decide / absurd / omega</span></a><a href="06-mathlib.html"><span class="num">06</span><span class="tt">Mathlib 生态写法</span><span class="dd">rcases / rintro 与 core 的对照</span></a><a href="07-notation.html"><span class="num">07</span><span class="tt">构造子与记号</span><span class="dd">「设」和「取」背后的机制，外加三张速查表</span></a></div>

<h3 class="subgrp">工程与可信</h3>
<div class="cards"><a href="08-inductive.html"><span class="num">08</span><span class="tt">归纳类型与递归</span><span class="dd">inductive、match、终止性，以及归纳证明的同源性</span></a><a href="09-lean-basics.html"><span class="num">09</span><span class="tt">认清代码骨架</span><span class="dd">一段定理的四个部件、报错怎么读、三个查询命令</span></a><a href="10-trust.html"><span class="num">10</span><span class="tt">证明为什么可信</span><span class="dd">三条标准与三条公理，以及自己查一遍</span></a></div>





</p>





<div class="part"><span class="tag alt">下篇</span><h2>应用：证明 √2 是无理数</h2></div>
<p class="part-desc">十章，从翻译命题开始，逐条建立引理，最后收在主定理。

<h3 class="subgrp">翻译命题</h3>
<div class="cards apply"><a href="11-goal.html"><span class="num">11</span><span class="tt">把无理翻译成方程</span><span class="dd">从「不是分数」到 $p^2 = 2q^2$</span></a><a href="12-def.html"><span class="num">12</span><span class="tt">用「存在」工作</span><span class="dd">构造与解构一个见证</span></a></div>

<h3 class="subgrp">奇偶层：三个引理</h3>
<div class="cards apply"><a href="13-parity.html"><span class="num">13</span><span class="tt">非奇即偶</span><span class="dd">第一个归纳证明，拿到分类许可证</span></a><a href="14-exclusive.html"><span class="num">14</span><span class="tt">奇偶互斥</span><span class="dd">一条线性算术矛盾，给分类上锁</span></a><a href="15-square.html"><span class="num">15</span><span class="tt">平方不改变奇偶</span><span class="dd">唯一需要真正做代数的一章</span></a></div>

<h3 class="subgrp">收尾：从关键引理到主定理</h3>
<div class="cards apply"><a href="16-key.html"><span class="num">16</span><span class="tt">关键的一步</span><span class="dd">平方是偶数，底数就是偶数</span></a><a href="17-descent.html"><span class="num">17</span><span class="tt">无限递降</span><span class="dd">强归纳、约去因子、更小的一对解</span></a><a href="18-theorem.html"><span class="num">18</span><span class="tt">主定理</span><span class="dd">两行代码收尾，以及它用到的公理</span></a></div>

<h3 class="subgrp">复盘与验证</h3>
<div class="cards apply"><a href="19-map.html"><span class="num">19</span><span class="tt">回头看</span><span class="dd">整条链路与一张招式表</span></a><a href="20-verify.html"><span class="num">20</span><span class="tt">自己验证</span><span class="dd">跑一遍，再故意把它改坏</span></a></div>





</p>





## 终点长什么样

先看最后要建立的那句话：

```lean
theorem sqrt_two_irrational (p q : Nat) (hq : q ≠ 0) : p * p ≠ 2 * (q * q)
```

- 读法：对任意自然数 $p, q$，只要 $q$ 不为零，$p^2$ 就不可能等于 $2q^2$。
- 为什么这就够了：如果 $sqrt(2)$ 是有理数，它就能写成 $p/q$；两边平方去分母，正好得到 $p^2 = 2q^2$。
- 注意结论是一条==否定命题==。否定命题的证明几乎总是从「假设它成立」开始。

## 关于这门语言

Lean 4 既是编程语言，也是证明助手。你在里面写的东西，一部分是数据与函数，一部分是命题与证明——而这两者在类型论里是同一件事。第一章会专门讲这件事，不必现在就想通。

::: note 阅读建议
代码可以直接粘进编辑器跑。第一遍不必逐字记语法，先抓住「这句代码在数学上说了什么」；语法见多了自然会熟。
:::
