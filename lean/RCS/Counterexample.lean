import RCS.Budget

/-! A one-level plant with no delay, jumps, adaptation or design changes.
Unit initial state, equilibrium zero, x ↦ 3x/4, V(x) = x². -/
noncomputable section
namespace RCS.Example
open Real

def plant : Budget := ⟨7/16, 0, 0, 0, 0, 0, 0, 1, 1⟩
def x (k : ℕ) : ℝ := (3 / 4 : ℝ) ^ k

theorem parameters : plant.valid ∧ plant.margin = 7 / 16 ∧ 0 < plant.margin := by
  norm_num [plant, Budget.valid, Budget.margin, Budget.flow]

theorem frozen (u : ℝ) : (3 / 4 * u) ^ 2 - u ^ 2 = -plant.γ * u ^ 2 := by
  unfold plant
  dsimp
  ring

theorem energy_bound (k : ℕ) : (x k) ^ 2 ≤ exp (-(k * plant.margin)) := by
  rw [parameters.2.1, ← mul_neg, Real.exp_nat_mul]
  unfold x
  rw [← pow_mul, Nat.mul_comm, pow_mul]
  exact pow_le_pow_left₀ (sq_nonneg _) (by linarith [Real.one_sub_le_exp_neg (7/16)]) k

/-- K may be arbitrarily large. The ratio still grows without bound. -/
theorem state_counterexample (K : ℝ) :
    ∃ k : ℕ, K * exp (-(k * plant.margin)) * |x 0| < |x k| := by
  have h : 1 < (3/4 : ℝ) * exp plant.margin := by
    rw [parameters.2.1]
    linarith [Real.add_one_le_exp (7/16)]
  obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt K h
  refine ⟨k, ?_⟩
  rw [mul_pow, ← Real.exp_nat_mul] at hk
  unfold x
  rw [pow_zero, abs_one, mul_one, abs_of_pos (by positivity : 0 < (3/4 : ℝ)^k),
      Real.exp_neg, ← div_eq_mul_inv, div_lt_iff₀ (exp_pos _)]
  exact hk

/-- If a step lasts two seconds, even the energy exponent cannot just be
copied from "per step" to "per second". -/
theorem clock_counterexample (K : ℝ) :
    ∃ k : ℕ, K * exp (-(2 * k * plant.margin)) < (x k) ^ 2 := by
  have h : 1 < (3/4 : ℝ)^2 * exp (2 * plant.margin) := by
    rw [parameters.2.1]
    linarith [Real.add_one_le_exp (2 * (7/16))]
  obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt K h
  refine ⟨k, ?_⟩
  rw [mul_pow, ← Real.exp_nat_mul, ← pow_mul, Nat.mul_comm, pow_mul] at hk
  rw [Real.exp_neg, ← div_eq_mul_inv, div_lt_iff₀ (exp_pos _),
      show 2 * (k : ℝ) * plant.margin = k * (2 * plant.margin) by ring]
  exact hk

end RCS.Example
