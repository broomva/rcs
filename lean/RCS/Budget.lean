import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Paper 0, eq:budget and prop:egri-coupling. All rates in a budget
use the same time unit. The numeric instances are generated separately. -/
noncomputable section
namespace RCS

structure Budget where
  γ : ℝ
  Lθ : ℝ
  ρ : ℝ
  Ld : ℝ
  η : ℝ
  β : ℝ
  delay : ℝ
  ν : ℝ
  dwell : ℝ

namespace Budget

def flow (b : Budget) : ℝ := b.γ - b.Lθ * b.ρ - b.Ld * b.η - b.β * b.delay
def margin (b : Budget) : ℝ := b.flow - Real.log b.ν / b.dwell

def valid (b : Budget) : Prop :=
  0 < b.γ ∧ 0 ≤ b.Lθ ∧ 0 ≤ b.ρ ∧ 0 ≤ b.Ld ∧ 0 ≤ b.η ∧
  0 ≤ b.β ∧ 0 ≤ b.delay ∧ 1 ≤ b.ν ∧ 0 < b.dwell

theorem mutation_iff (b : Budget) (h : 0 < b.Ld) :
    0 < b.margin ↔ b.η <
      (b.γ - b.Lθ * b.ρ - b.β * b.delay - Real.log b.ν / b.dwell) / b.Ld := by
  rw [lt_div_iff₀ h, mul_comm b.η]
  unfold margin flow
  constructor <;> intro <;> linarith

theorem mutation_zero (b : Budget) (h : b.Ld = 0) (m : ℝ) :
    ({ b with η := m } : Budget).margin = b.margin := by
  simp [margin, flow, h]

/-- Combine the four local terms. The decomposition has to hold on the
actual trajectory. Bounds only for a frozen plant do not supply it. -/
theorem absorb (b : Budget) {v change nominal adapt design lag : ℝ}
    (split : change ≤ nominal + adapt + design + lag)
    (decay : nominal ≤ -b.γ * v)
    (a : |adapt| ≤ b.Lθ * b.ρ * v) (d : |design| ≤ b.Ld * b.η * v)
    (l : lag ≤ b.β * b.delay * v) :
    change ≤ -b.flow * v := by
  unfold flow
  linarith only [split, decay, (abs_le.mp a).2, (abs_le.mp d).2, l]

/-- An unscaled nominal one-step bound constrains the rate. -/
theorem frozen_requires_at_most_one {γ v w : ℝ}
    (hv : 0 < v) (hw : 0 ≤ w) (h : w - v ≤ -γ * v) : γ ≤ 1 := by
  exact le_of_mul_le_mul_right (by linarith) hv

end Budget

/-- Paper 0, prop:sufficient, in the decision-only sense of sufficiency.
The state here includes all events in the supplied history. -/
theorem fold_sufficient {Y S U : Type} (initial : S) (step : S → Y → S)
    (policy : List Y → U) (decideFrom : S → U)
    (factor : ∀ xs, policy xs = decideFrom (xs.foldl step initial))
    {xs ys : List Y} (same : xs.foldl step initial = ys.foldl step initial) :
    policy xs = policy ys := by
  rw [factor, factor, same]

end RCS
