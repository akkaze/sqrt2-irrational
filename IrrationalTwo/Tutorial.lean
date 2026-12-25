import IrrationalTwo.SqrtTwo

/-!
教程正文里出现的示例，集中放在这里，保证每一段都能编译。
-/

namespace IrrationalTwo

/-- 「若 A 则 A」的证明就是一个恒等函数。 -/
theorem identity (A : Prop) : A → A :=
  fun a => a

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

end IrrationalTwo
