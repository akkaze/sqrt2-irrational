# 归纳类型与递归：类型是怎么被定义出来的

<p class="lede">前两章讲了命题、类型与量词。这一章往回退一步：类型本身是怎么被定义出来的？答案只有一句——列举它的所有造法。</p>

## 一个类型 = 一组构造子

Lean 里定义新类型的标准方式是 `inductive`：

```lean
inductive Nat where
  | zero : Nat
  | succ : Nat → Nat
```

- 这句话说的是：`Nat` 的值只有两种来源——要么是 `zero`，要么是某个 `Nat` 的 `succ`。
- ==没有第三条来源==。这就是「归纳」的全部含义：把造法列举穷尽。
- `0` 是 `zero`，`1` 是 `succ zero`，`2` 是 `succ (succ zero)`——每个自然数都是一串有限次的 `succ`。

- 由此得到一条铁律：==对归纳类型做证明，只要覆盖所有构造子就够了==。
- 纸面上说「这个类型只有这几种造法」；Lean 里就是 `inductive Nat where` 加上 `zero`、`succ` 两条——归纳类型的每个值都由某个构造子造出，没有第三条来源。

## 本项目会用到的归纳类型

| 类型 | 构造子 | 直觉 |
|---|---|---|
| `Nat` | `zero`、`succ n` | $0$、$n+1$ |
| `Or P Q` | `Or.inl h`、`Or.inr h` | 左成立、右成立 |
| `And P Q` | `And.intro hp hq` | 两条一起成立 |
| `Exists P` | `Exists.intro x hx` | 见证 $x$ 加证据 `hx` |
| `Eq a b` | `Eq.refl a` | 只有 $a = a$ 这一种 |
| `False` | *无* | 无法构造 |

- 前四行应该很眼熟：`Or`、`And`、`Exists` 就是 `∨`、`∧`、`∃` 的真身。
- `Eq` 只有一个构造子 `refl`：==能证明的相等，都是「同一个东西」==。这正是 `rfl` 威力的来源。
- `False` 一个构造子都没有——所以它永远造不出来，也所以「证出 `False`」等于「出事」。
- 纸面上说「两边算出来是同一个东西」；Lean 里就是 `rfl`——`Eq` 只有 `Eq.refl` 一个构造子。
- 纸面上说「从不可能的事推出任何结论」；Lean 里就是 `False.elim h` 或 `absurd`——`False` 没有构造子，零种情形讨论自动闭合。

::: note 为什么 `False` 能推出一切
`False` 没有构造子，意味着不存在它的值。而「从 `False` 推出 `P`」需要对 `False` 做分情形讨论——零种情形，==自动完成==。这就是 `absurd` 与 `False.elim` 的机制。
:::

## 递归定义：按构造子分派

有了类型的构造方式，就能定义「作用于这个类型的函数」：

```lean
def halfOfEven (n : Nat) (h : Even n) : Nat :=
  match h with
  | ⟨k, _⟩ => k
```

- `match` 是 `inductive` 的对偶：定义时列举构造子，使用时按构造子分派。
- 这里 `Even` 的定义是 `∃ k, n = 2*k`，只有一个构造子 `Exists.intro`，所以只有一个分支 `⟨k, _⟩`。
- ==分支数永远等于构造子数==——`Or` 两个分支，`False` 零个分支。
- 纸面上说「按情形讨论」；Lean 里就是 `cases h` 或 `match h with`——分支数等于构造子数，`False` 是零支，自动完成。

## 递归必须终止

如果函数调用自己，Lean 会检查一件事：**每次递归，参数必须严格变小**。

```lean
def double (n : Nat) : Nat :=
  match n with
  | 0 => 0
  | k + 1 => 2 + double k
```

- `double k` 的实参 `k` 比原来的 `k + 1` 小，检查通过。
- 如果写成 `double (k + 1)` 就报错：==Lean 不接受可能永不停止的定义==。
- 这条规则保证了每个函数都能算出结果，也保证了证明不会无限循环。

- 本项目的递降证明用的是**强归纳**，它不是递归函数，但检查的性质相同：每一轮处理的数都比上一轮小。

## 归纳证明就是递归函数

把上面的事搬到证明层，就是 `induction`：

```lean
theorem zero_or_succ (n : Nat) : n = 0 ∨ ∃ k, n = k + 1 := by
  induction n with
  | zero => exact Or.inl rfl
  | succ k ih => exact Or.inr ⟨k, rfl⟩
```

- `| zero` 对应构造子 `zero`，`| succ k ih` 对应构造函数 `succ`。
- `ih` 是**归纳假设**——它就是「在这个更小的参数上，命题已经成立」。
- ==`induction` 与 `match` 是同一个东西的两个面==：一个用来算，一个用来证。

- 这也解释了为什么 `induction` 只在归纳类型上有意义：对 `Prop` 里靠公理得来的东西，没有构造子可列举。
- 纸面上说「对 $n$ 归纳：基例……，归纳步设……成立」；Lean 里就是 `induction n with` 的 `zero` 与 `succ k ih` 两支——归纳就是递归函数，`ih` 是更小参数上的命题。

![一个归纳类型的三副面孔：造值、定义函数、证明命题](assets/d03-inductive.svg)

- 上层是唯一入口：`Nat` 只有 `zero` 和 `succ` 两种造法，没有第三条来源。
- 左下 `match` 按构造子分派：`zero` 一支，`succ k` 一支。
- 右下 `induction` 是同一件事的证明版：`succ` 分支多一个归纳假设 `ih`。
- 底部是共同规则：==分支数等于构造子数==；`False` 零支，所以自动闭合。

## 小结

- 定义类型：列举构造子。
- 定义函数：按构造子分派，递归必须变小。
- 证明定理：按构造子分情形，递归分支拿归纳假设。

- 三条规则同源，==都是「把构造方式穷尽」这一件事==。

<a href="04-notation.html">下一章</a>把「设」和「取」这类纸面说法翻译成机制；再往后（<a href="05-tactics.html">第 5 章</a>）就正式讲策略——拿到一个目标之后，怎么一步步把它拆开、变形、收掉。
