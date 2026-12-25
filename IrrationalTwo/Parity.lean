import IrrationalTwo.Basic

/-!
奇偶性的基本引理。全部只用 Lean 4 核心库与 `omega`。
-/

namespace IrrationalTwo

theorem even_zero : Even 0 := ⟨0, rfl⟩

theorem even_two_mul (k : Nat) : Even (2 * k) := ⟨k, rfl⟩

theorem odd_two_mul_add_one (k : Nat) : Odd (2 * k + 1) := ⟨k, rfl⟩

/-- 自然数非奇即偶。 -/
theorem even_or_odd : ∀ n : Nat, Even n ∨ Odd n
  | 0 => Or.inl even_zero
  | n + 1 =>
    (even_or_odd n).elim
      (fun ⟨k, hk⟩ => Or.inr ⟨k, by rw [hk]⟩)
      (fun ⟨k, hk⟩ => Or.inl ⟨k + 1, by rw [hk, Nat.mul_succ]⟩)

/-- 一个数不可能既奇又偶。 -/
theorem even_ne_odd {n : Nat} (he : Even n) (ho : Odd n) : False := by
  obtain ⟨a, ha⟩ := he
  obtain ⟨b, hb⟩ := ho
  omega

/-- 偶数的平方仍是偶数。 -/
theorem even_mul_self {n : Nat} (h : Even n) : Even (n * n) := by
  obtain ⟨k, hk⟩ := h
  refine ⟨2 * k * k, ?_⟩
  rw [hk]
  simp [Nat.mul_comm, Nat.mul_left_comm]

/-- 奇数的平方仍是奇数。 -/
theorem odd_mul_self {n : Nat} (h : Odd n) : Odd (n * n) := by
  obtain ⟨k, hk⟩ := h
  refine ⟨2 * k * k + 2 * k, ?_⟩
  rw [hk]
  simp [Nat.mul_add, Nat.mul_comm, Nat.mul_left_comm]
  omega

end IrrationalTwo
