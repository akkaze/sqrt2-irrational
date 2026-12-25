# 无限递降：为什么「更小的解」不可能存在

<p class="lede">主证明的核心。它要说明的不是「找不到解」，而是「就算找到一个，也能造出更小的一个」——于是永远没有尽头。</p>

## 命题

$$forall q, forall p, p^2 = 2 q^2 => q = 0$$

- 强弱刚好合适：==它不假设 $p, q$ 既约，也不需要任何额外条件==，只断言「除非分母是零，否则等式不成立」。
- 分母为零的情形被单独放出来，是因为后面主定理会直接说「$q != 0$ 时不行」。
- 这是一条关于所有自然数的命题，所以要用归纳。但它不是普通归纳。

## 普通归纳不够用

普通归纳只能「从 $n$ 推到 $n+1$」。而我们的推理是：

$$(p, q) "是解" => (a, b) "是解" and b < q$$

- 新的 $q$ 直接跳到原来的一半，==中间并不经过每一个数==。
- 所以需要**强归纳**：假设「所有小于 $q$ 的数都已经成立」，再来证 $q$。

形式上就是：

$$forall q, (forall m, m < q => P m) => P q$$

- 这条规则强在「$m < q$ 全部可用」，而不是只有 $q - 1$。
- 它正好匹配「解一定会变小」这种推理。
- 纸面上说「假设所有更小的数都成立，再来证这个数」；Lean 里就是 `induction q using Nat.strongRecOn with`——强归纳一次给出全部 $m < q$ 的结论，而不只是 $q - 1$。

## 证明骨架

![无限递降：每一步都造出更小的一对，永远停不下来](assets/04-descent.svg)

- ①–③：从解 $(p,q)$ 出发，用「平方偶 ⇒ 底数偶」拿到 $p = 2a$，代入并约去一个 2。
- ④–⑤：对 $q$ 重复同样的动作，得到 $q = 2b$，再约一次，得到 $a^2 = 2b^2$。
- ⑥：新的一对 $(a, b)$ 比原来小（$b < q$），于是可以对它递归；而自然数不能无限变小，矛盾。
- 纸面上说「手上已经有一组解」；Lean 里就是 `intro p hp`——把 $p$ 与那条等式假设搬进上下文。
- 纸面上说「再小一点的那对解也满足同一个方程」；Lean 里就是 `ih b hlt a h5`——把更小的 $b$、它确实更小的证据、新等式一起喂回归纳假设。

## 写成 Lean

```lean
theorem no_square_is_twice_square (q : Nat) : ∀ p : Nat, p * p = 2 * (q * q) → q = 0 := by
  induction q using Nat.strongRecOn with
  | ind q ih =>
    intro p hp
    by_cases hq : q = 0
    · exact hq
    · exfalso
      have hsq : Even (p * p) := ⟨q * q, hp⟩
      obtain ⟨a, ha⟩ := even_of_mul_self_even hsq
      have h1 : 2 * (a * (2 * a)) = 2 * (q * q) := by
        rw [← Nat.mul_assoc, ← ha]
        exact hp
      have h2 : a * (2 * a) = q * q := Nat.mul_left_cancel (by decide) h1
      have h3 : 2 * (a * a) = q * q := (Nat.mul_left_comm 2 a a).trans h2
      obtain ⟨b, hb⟩ := even_of_mul_self_even (n := q) ⟨a * a, h3.symm⟩
      have h4 : 2 * (a * a) = 2 * (b * (2 * b)) := by
        rw [h3, hb]
        exact Nat.mul_assoc 2 b (2 * b)
      have h5 : a * a = 2 * (b * b) :=
        (Nat.mul_left_cancel (by decide) h4).trans (Nat.mul_left_comm b 2 b)
      have hb0 : b ≠ 0 := by
        rintro rfl
        rw [Nat.mul_zero] at hb
        exact hq hb
      have hlt : b < q := by
        rw [hb]
        omega
      exact hb0 (ih b hlt a h5)
```

整个过程四步，一步一个新事实：

![从假设到结论共七步，边上的标签是每步用到的假设名与策略](assets/fig-22.svg)

- 粉红头尾是**反证法的两个锚点**：假设与结论；蓝卡是每步产出的新奇偶事实；灰卡是代数变形。
- 边上的 `hsq`、`ha`、`hq2`、`hb`、`hcop` 就是下面代码里的==假设名==，图文可以逐行对照。
- 第 1 步与第 3 步都是「平方偶 ⇒ 根偶」，同一个引理用两次：一次给 $p$，一次给 $q$。
- 「消去 2」那一步靠 `Nat.eq_of_mul_eq_mul_left`，前提是 $0 < 2$——==消去律不是免费的==。
- 最后 $2 \mid 1$ 与 $1$ 是奇数相撞，由引理 2（奇偶互斥）给出 `False`。

- **假设**：分数形式 $sqrt(2) = p \/ q$，既约且 $q 
eq 0$。
- **平方假设**：两边平方得 `hsq : p * p = 2 * (q * q)`。
- **第 1 步**：$p^2$ 是偶数，所以 $p$ 是偶数，写出 $p = 2a$。
- **第 2 步**：代入后两边除以 2，得到 $q^2 = 2a^2$——==与假设同形，但数字变小了==。

- 第 4 步是递降的燃料：它让「再走一轮」成为可能。

## 逐段读

- `induction q using Nat.strongRecOn` 明确要求==强归纳==。`ih` 就是那条「所有更小的数都成立」的假设。
- `intro p hp` 把 $p$ 和等式假设搬进来；后面所有内容都在证 $q = 0$。
- `by_cases hq : q = 0` 把平凡情形立刻解决，剩下的是 $q != 0$ 的硬骨头。
- `exfalso` 表示==目标从「$q = 0$」切换成 `False`==：既然这一支不可能，就干脆证矛盾。
- `hsq` 把等式包装成 `Even (p*p)`，好喂给<a href="18-key.html">上一章</a>的引理。
- `h1` 把 $p = 2a$ 代进去，并把右边整理成「$2$ 乘某个东西」的形状，为下一步约去做准备。
- `h2` 用 `Nat.mul_left_cancel` ==两边同时约去因子 2==。这一步在纸上是一句话，在 Lean 里要显式调用引理。
- `h3` 把 $a(2a)$ 重排成 $2(a^2)$，用的是乘法交换的引理 `Nat.mul_left_comm`。
- 接下来对 $q$ 重复同样的三步：取偶、代入、约去，得到 `h5 : a*a = 2*(b*b)`。
- `hb0` 说明 $b != 0$：如果 $b = 0$，那么 $q = 2b = 0$，与 `hq` 冲突。
- `hlt` 给出关键不等式 $b < q$，因为 $q = 2b$ 且 $b != 0$。
- 最后一行 `ih b hlt a h5` ==调用归纳假设==：把「更小的一对数」喂回去，得到 $b = 0$，与 `hb0` 矛盾。
- 纸面上说「先分清 $q = 0$ 与 $q != 0$ 两种情形」；Lean 里就是 `by_cases hq : q = 0`——平凡情形立刻解决，剩下的才走反证。
- 纸面上说「这一支不可能，改去证矛盾」；Lean 里就是 `exfalso`——目标从 `q = 0` 换成 `False`。

## 三个值得注意的细节

1. **约去因子需要显式引理**。`Nat.mul_left_cancel` 要求先给出「因子不为零」的证据，所以有 `(by decide)` 这个小尾巴，它在自动判定 $2 != 0$。
2. **重排乘法不是自动的**。$a(2a) = 2a^2$ 这种「显然」的变形，在 Lean 里要么用重写引理，要么交给 `simp` 的交换律集合。
3. **强归纳的调用形态**。`ih b hlt` 先给「更小的数」和「它确实更小」的证据，再给其余参数，顺序不能乱。

- 纸面上说「两边同时约去因子 2」；Lean 里就是 `Nat.mul_left_cancel (by decide) h1`——约去律要求先给出「$2 != 0$」的证据，`decide` 当场判定。

::: warn 这一章最容易被卡住的地方
不是逻辑，而是**代数整理**。`2 * (a * (2 * a))` 里的括号位置决定了能不能约去 2。写的时候先想清楚「我要把等式整理成 $2$ 乘某物 = $2$ 乘某物」，再决定重写顺序。
:::

核心事实到手，剩下的只是把它翻译成一句关于 $sqrt(2)$ 的话。
