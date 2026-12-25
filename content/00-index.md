# √2 是无理数

<p class="lede">一个可以自己动手验证的证明教程：从「类型即命题」讲到「无限递降」，最后落到一个能真的编译通过的 Lean 4 工程。</p>

两千多年前，毕达哥拉斯学派发现正方形的对角线与边长不可公度——找不到两个整数，使它们的比恰好等于 $sqrt(2)$。这个发现让「一切皆数」的信念第一次破裂。

今天要做的事情多了一层：不仅把证明写出来，还要写得让==计算机逐行检查==。检查器不会因为「显然」而放行，也不会因为「同理」而跳过。

## 这个教程怎么读

全书分**五个部分**。前两部分讲语言与证明方法，不涉及具体数学；后两部分才动真格——把 √2 的无理性一步一步拆成可以检查的步骤，最后回头复盘。

- **第一部分（<a href="01-curry-howard.html">1–4 章</a>）语言**：命题、类型、归纳类型、联结词，==看懂 Lean 在说什么==。
- **第二部分（<a href="05-tactics.html">5–9 章</a>）证明**：策略、记号、生态、骨架，==学会怎么把目标拆掉==。
- **第三部分（<a href="10-engineering.html">10–11 章</a>）工程**：文件怎么放，以及**凭什么相信**。
- **第四部分（<a href="12-roadmap.html">12–20 章</a>）应用**：路线图、翻译、奇偶层、递降、主定理。
- **第五部分（<a href="21-map.html">21–22 章</a>）复盘**：链条重走一遍，工程亲手跑一遍。
- 部分之间没有硬门槛，但==跳过第二部分直接看第三部分会处处卡住==——那些 `rw`、`obtain`、`omega` 都拆开讲过。

<div class="part"><span class="tag">I</span><h2>语言：命题、类型、构造子</h2></div>
<p class="part-desc">四章。立住四句话：命题即类型，类型由构造子穷举，量词是依赖函数与依赖对，联结词的造与拆严格对称。</p>

<div class="cards"><a href="01-curry-howard.html"><span class="num">01</span><span class="tt">类型即命题</span><span class="dd">Curry–Howard：为什么证明就是一项</span></a><a href="02-types.html"><span class="num">02</span><span class="tt">Pi 与 Sigma</span><span class="dd">依赖函数与依赖对：对偶表、Subtype、Sort 层级</span></a><a href="03-inductive.html"><span class="num">03</span><span class="tt">归纳类型与递归</span><span class="dd">类型由构造子穷举，证明按构造子分情形</span></a><a href="04-notation.html"><span class="num">04</span><span class="tt">联结词、构造子与记号</span><span class="dd">六个联结词的造与拆，符号速查十六行</span></a></div>

<div class="part"><span class="tag alt">II</span><h2>证明：从目标到内核</h2></div>
<p class="part-desc">五章。证明状态怎么看，十五个招式怎么用，Mathlib 怎么写，代码骨架与报错怎么读。</p>

<div class="cards"><a href="05-tactics.html"><span class="num">05</span><span class="tt">证明状态与策略</span><span class="dd">两栏状态、三类动作、十五个招式的地图</span></a><a href="06-tactics-basic.html"><span class="num">06</span><span class="tt">拆与收</span><span class="dd">rw / rfl / intro / exact / cases / obtain / induction</span></a><a href="07-tactics-structure.html"><span class="num">07</span><span class="tt">构造与判定</span><span class="dd">refine / have / calc / decide / absurd / omega</span></a><a href="08-mathlib.html"><span class="num">08</span><span class="tt">Mathlib 生态写法</span><span class="dd">rcases / rintro 与 core 的对照</span></a><a href="09-lean-basics.html"><span class="num">09</span><span class="tt">认清代码骨架</span><span class="dd">四个部件、报错怎么读、三个查询命令</span></a></div>

<div class="part"><span class="tag alt">III</span><h2>工程与可信</h2></div>
<p class="part-desc">两章。工程怎么组织、文件怎么分；以及凭什么相信编译通过就等于证完了。</p>

<div class="cards"><a href="10-engineering.html"><span class="num">10</span><span class="tt">工程结构</span><span class="dd">lakefile、文件分工、import 链、命名约定</span></a><a href="11-trust.html"><span class="num">11</span><span class="tt">证明为什么可信</span><span class="dd">三条标准与三条公理，以及自己查一遍</span></a></div>

<div class="part"><span class="tag">IV</span><h2>应用：证明 √2 是无理数</h2></div>
<p class="part-desc">九章。先看路线图，再翻译命题、搭奇偶层、用递降堵死更小的解，收在主定理。</p>

<div class="cards apply"><a href="12-roadmap.html"><span class="num">12</span><span class="tt">路线图</span><span class="dd">依赖全景、每层对应哪章、三种读法</span></a><a href="13-goal.html"><span class="num">13</span><span class="tt">把无理翻译成方程</span><span class="dd">从「不是分数」到 $p^2 = 2q^2$</span></a><a href="14-def.html"><span class="num">14</span><span class="tt">用「存在」工作</span><span class="dd">定义奇偶，构造与解构一个见证</span></a><a href="15-parity.html"><span class="num">15</span><span class="tt">非奇即偶</span><span class="dd">第一个归纳证明，拿到分类许可证</span></a><a href="16-exclusive.html"><span class="num">16</span><span class="tt">奇偶互斥</span><span class="dd">一条线性算术矛盾，给分类上锁</span></a><a href="17-square.html"><span class="num">17</span><span class="tt">平方不改变奇偶</span><span class="dd">唯一需要真正做代数的一章</span></a><a href="18-key.html"><span class="num">18</span><span class="tt">关键的一步</span><span class="dd">平方是偶数，底数就是偶数</span></a><a href="19-descent.html"><span class="num">19</span><span class="tt">无限递降</span><span class="dd">强归纳、约去因子、更小的一对解</span></a><a href="20-theorem.html"><span class="num">20</span><span class="tt">主定理</span><span class="dd">两行代码收尾，以及它用到的公理</span></a></div>

<div class="part"><span class="tag alt">V</span><h2>复盘：再走一遍，亲手验证</h2></div>
<p class="part-desc">两章。一条链路复盘加一张招式表，然后把工程真的跑一遍，再故意把它改坏。</p>

<div class="cards apply"><a href="21-map.html"><span class="num">21</span><span class="tt">回头看</span><span class="dd">整条链路与一张招式表</span></a><a href="22-verify.html"><span class="num">22</span><span class="tt">自己验证</span><span class="dd">跑一遍，再故意把它改坏</span></a></div>

## 终点长什么样

先看最后要建立的那句话：

```lean
theorem sqrt_two_irrational (p q : Nat) (hq : q ≠ 0) : p * p ≠ 2 * (q * q)
```

- 读法：对任意自然数 $p, q$，只要 $q$ 不为零，$p^2$ 就不可能等于 $2q^2$。
- 为什么这就够了：如果 $sqrt(2)$ 是有理数，它就能写成 $p/q$；两边平方去分母，正好得到 $p^2 = 2q^2$。
- 注意结论是一条==否定命题==。否定命题的证明几乎总是从「假设它成立」开始。

## 关于这门语言

Lean 4 既是编程语言，也是证明助手。你在里面写的东西，一部分是数据与函数，一部分是命题与证明——而这两者在类型论里是同一件事。<a href="01-curry-howard.html">第一章</a>会专门讲这件事，不必现在就想通。

::: note 阅读建议
代码可以直接粘进编辑器跑。第一遍不必逐字记语法，先抓住「这句代码在数学上说了什么」；语法见多了自然会熟。
:::
