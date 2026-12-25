/-
符号与配对：Nat 上的奇偶性定义。

这一层只依赖 Lean 4 核心库，不引入 Mathlib。
-/

namespace IrrationalTwo

/-- `Even n` 表示存在 `k`，使 `n = 2 * k`。 -/
def Even (n : Nat) : Prop := ∃ k, n = 2 * k

/-- `Odd n` 表示存在 `k`，使 `n = 2 * k + 1`。 -/
def Odd (n : Nat) : Prop := ∃ k, n = 2 * k + 1

end IrrationalTwo
