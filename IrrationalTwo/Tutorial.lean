import IrrationalTwo.SqrtTwo

/-!
教程正文里出现的示例，集中放在这里，保证每一段都能编译。
-/

namespace IrrationalTwo

/-- 「若 A 则 A」的证明就是一个恒等函数。 -/
theorem identity (A : Prop) : A → A :=
  fun a => a

/-- 类型的第一作用：约束输入与输出。 -/
def double (n : Nat) : Nat := 2 * n

/-- 「且」的交换律：交换的是证明的顺序。 -/
theorem and_swap (A B : Prop) : A ∧ B → B ∧ A :=
  fun h => ⟨h.2, h.1⟩

/-- 偶数加偶数还是偶数：拆开两个存在，再造一个新的。 -/
theorem even_add {m n : Nat} (hm : Even m) (hn : Even n) : Even (m + n) := by
  obtain ⟨a, ha⟩ := hm
  obtain ⟨b, hb⟩ := hn
  exact ⟨a + b, by rw [ha, hb]; omega⟩

/-- 奇数不可能是偶数。 -/
theorem odd_not_even {n : Nat} (h : Odd n) : ¬ Even n :=
  fun he => even_ne_odd he h

/-- rfl：两边算出来是同一个项。 -/
example : 2 + 2 = 4 := rfl

/-- 证明状态随命令变化：假设变多，目标变小。 -/
example (p q r : Prop) (h : p → q) (g : q → r) : p → r := by
  intro hp
  apply g
  apply h
  exact hp

/-- constructor：把合取目标拆成两个子目标。 -/
example (A B : Prop) (ha : A) (hb : B) : A ∧ B := by
  constructor
  · exact ha
  · exact hb

/-- rw：按等式改写目标，结束时自动试 rfl。 -/
example (a b c : Nat) (h : a = b) : a + c = b + c := by
  rw [h]

/-- intro：把「若 B 则 A」的前提搬进假设区，再原样交出 A。 -/
example (A B : Prop) (ha : A) : B → A := by
  intro _
  exact ha

/-- intro：要证 ¬A，先设 A，再导出 False。 -/
example (A : Prop) (h : A → False) : ¬ A := by
  intro ha
  exact h ha

/-- exact：手上正好是目标的证明，直接交卷。 -/
example (A B : Prop) (h : A → B) (ha : A) : B := by
  exact h ha

/-- cases：析取的两个分支各处理一次。 -/
example (A B : Prop) (h : A ∨ B) : B ∨ A := by
  cases h with
  | inl ha => exact Or.inr ha
  | inr hb => exact Or.inl hb

/-- obtain：拆开两个存在，合出一个新的见证。 -/
example (m n : Nat) (hm : ∃ a, m = 2 * a) (hn : ∃ b, n = 2 * b) :
    ∃ c, m + n = 2 * c := by
  obtain ⟨a, ha⟩ := hm
  obtain ⟨b, hb⟩ := hn
  exact ⟨a + b, by rw [ha, hb, Nat.mul_add]⟩

/-- induction：基例 rfl，归纳步用归纳假设改写。 -/
example (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [Nat.add_succ, ih]

/-- 不存在既偶又奇的数：拆开存在，再交给互斥引理。 -/
example : ¬ (∃ n, Even n ∧ Odd n) := by
  intro h
  obtain ⟨n, hn, ho⟩ := h
  exact odd_not_even ho hn

#check even_or_odd

end IrrationalTwo

#check IrrationalTwo.even_or_odd
