import IrrationalTwo.Parity

/-!
无限递降：不存在两个自然数 `p q`（`q ≠ 0`）满足 `p * p = 2 * (q * q)`。
-/

namespace IrrationalTwo

/-- 平方是偶数，则底数也是偶数。 -/
theorem even_of_mul_self_even {n : Nat} (h : Even (n * n)) : Even n := by
  rcases even_or_odd n with hn | hn
  · exact hn
  · exact (even_ne_odd h (odd_mul_self hn)).elim

/-- 核心事实：`p * p = 2 * (q * q)` 只可能发生在 `q = 0` 时。

证明是无限递降：由 `p` 偶得 `p = 2a`，代入后 `2 * (a * a) = q * q`，
于是 `q` 也偶，写作 `q = 2b`；再代回得到 `a * a = 2 * (b * b)`。
新的一对 `(a, b)` 里 `b = q / 2 < q`，与 `q` 的最小性冲突。 -/
theorem no_square_is_twice_square (q : Nat) : ∀ p : Nat, p * p = 2 * (q * q) → q = 0 := by
  induction q using Nat.strongRecOn with
  | ind q ih =>
    intro p hp
    by_cases hq : q = 0
    · exact hq
    · exfalso
      have hsq : Even (p * p) := ⟨q * q, hp⟩
      obtain ⟨a, ha⟩ := even_of_mul_self_even hsq
      -- p = 2a，代入并约去一个因子 2
      have h1 : 2 * (a * (2 * a)) = 2 * (q * q) := by
        rw [← Nat.mul_assoc, ← ha]
        exact hp
      have h2 : a * (2 * a) = q * q := Nat.mul_left_cancel (by decide) h1
      have h3 : 2 * (a * a) = q * q := (Nat.mul_left_comm 2 a a).trans h2
      -- 于是 q 也是偶数
      obtain ⟨b, hb⟩ := even_of_mul_self_even (n := q) ⟨a * a, h3.symm⟩
      -- 把 q = 2b 代回，再约去 2，得到更小的一对解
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

/-- `√2` 不是有理数：任何分数 `p / q`（`q ≠ 0`）的平方都不等于 2。 -/
theorem sqrt_two_irrational (p q : Nat) (hq : q ≠ 0) : p * p ≠ 2 * (q * q) := by
  intro hp
  exact hq (no_square_is_twice_square q p hp)

end IrrationalTwo
