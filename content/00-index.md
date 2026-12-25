# √2 是无理数

<p class="lede">一个可以自己动手验证的证明教程：从「类型即命题」讲到「无限递降」，最后落到一个能真的编译通过的 Lean 4 工程。</p>

两千多年前，毕达哥拉斯学派发现正方形的对角线与边长不可公度——找不到两个整数，使它们的比恰好等于 $sqrt(2)$。这个发现让「一切皆数」的信念第一次破裂。

今天要做的事情多了一层：不仅把证明写出来，还要写得让==计算机逐行检查==。检查器不会因为「显然」而放行，也不会因为「同理」而跳过。

## 这个教程的路线

它不打算一上来就扔出一段形式化代码，而是分三段走：

1. **先建立语言直觉**：类型和命题为什么是一回事，形式化证明在做什么，策略怎么把目标拆小。
2. **再搭数学地基**：奇偶性的定义、分类、互斥、平方守恒，一条一条证过去。
3. **最后收网**：用强归纳证明「更小的解不存在」，把主定理接上。

## 章节

<div class="cards"><a href="01-curry-howard.html"><span class="num">01</span><span class="tt">类型即命题</span><span class="dd">Curry–Howard 同构：为什么证明就是一项</span></a><a href="02-tactics.html"><span class="num">02</span><span class="tt">形式化证明与策略</span><span class="dd">证明状态、目标的拆解、三类动作</span></a><a href="03-lean-basics.html"><span class="num">03</span><span class="tt">认清代码骨架</span><span class="dd">一段定理的四个部件与报错怎么读</span></a><a href="04-goal.html"><span class="num">04</span><span class="tt">把无理翻译成方程</span><span class="dd">从「不是分数」到 $p^2 = 2q^2$</span></a><a href="05-def.html"><span class="num">05</span><span class="tt">用「存在」工作</span><span class="dd">构造与解构一个见证</span></a><a href="06-parity.html"><span class="num">06</span><span class="tt">非奇即偶</span><span class="dd">第一个归纳证明，拿到分类许可证</span></a><a href="07-exclusive.html"><span class="num">07</span><span class="tt">奇偶互斥</span><span class="dd">一条线性算术矛盾，给分类上锁</span></a><a href="08-square.html"><span class="num">08</span><span class="tt">平方不改变奇偶</span><span class="dd">唯一需要真正做代数的一章</span></a><a href="09-key.html"><span class="num">09</span><span class="tt">关键的一步</span><span class="dd">平方是偶数，底数就是偶数</span></a><a href="10-descent.html"><span class="num">10</span><span class="tt">无限递降</span><span class="dd">强归纳、约去因子、更小的一对解</span></a><a href="11-theorem.html"><span class="num">11</span><span class="tt">主定理</span><span class="dd">两行代码收尾，以及它用到的公理</span></a><a href="12-map.html"><span class="num">12</span><span class="tt">回头看</span><span class="dd">整条链路与一张招式表</span></a><a href="13-verify.html"><span class="num">13</span><span class="tt">自己验证</span><span class="dd">跑一遍，再故意把它改坏</span></a></div>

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
