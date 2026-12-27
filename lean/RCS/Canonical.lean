import RCS.Numbers
import RCS.Hierarchy
import Mathlib.Tactic.FinCases

noncomputable section
namespace RCS.Canonical

theorem margins :
    0 < L3.margin ∧ L3.margin < L2.margin ∧
    L2.margin < L1.margin ∧ L1.margin < L0.margin := by
  have a := abs_lt.mp rounded_L0
  have b := abs_lt.mp rounded_L1
  have c := abs_lt.mp rounded_L2
  have d := abs_lt.mp rounded_L3
  refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith

theorem incompatible_L0 {v w : ℝ} (hv : 0 < v) (hw : 0 ≤ w) :
    ¬ (w - v ≤ -L0.γ * v) := by
  intro h
  have := Budget.frozen_requires_at_most_one hv hw h
  norm_num [L0] at this

def delayFraction (b : Budget) := b.β * b.delay / (b.γ - b.margin)

theorem governance_share : 0.9994 < delayFraction L3 ∧ delayFraction L3 < 0.9995 := by
  have hlog := Real.log_le_sub_one_of_pos (show 0 < L3.ν by norm_num [L3])
  have llog := Real.one_sub_inv_le_log_of_pos (show 0 < L3.ν by norm_num [L3])
  have pos : 0 < L3.γ - L3.margin := by
    unfold Budget.margin Budget.flow
    norm_num [L3] at llog ⊢
    linarith
  unfold delayFraction
  rw [lt_div_iff₀ pos, div_lt_iff₀ pos]
  norm_num [L3, Budget.margin, Budget.flow] at hlog llog ⊢
  constructor <;> linarith

theorem autonomic_share : 0.5648 < delayFraction L1 ∧ delayFraction L1 < 0.5649 := by
  have h := abs_lt.mp rounded_L1
  have pos : 0 < L1.γ - L1.margin := by
    norm_num [L1] at h ⊢
    linarith
  unfold delayFraction
  rw [lt_div_iff₀ pos, div_lt_iff₀ pos]
  norm_num [L1] at h ⊢
  constructor <;> linarith

def levels : Fin 4 → Budget
  | 0 => L0
  | 1 => L1
  | 2 => L2
  | 3 => L3

theorem all_valid (i : Fin 4) : (levels i).valid := by
  fin_cases i
  · exact valid_L0
  · exact valid_L1
  · exact valid_L2
  · exact valid_L3

theorem narrowest (i : Fin 4) : L3.margin ≤ (levels i).margin := by
  obtain ⟨_, a, b, c⟩ := margins
  fin_cases i
  · exact (a.trans (b.trans c)).le
  · exact (a.trans b).le
  · exact a.le
  · exact le_rfl

theorem rate_eq : rate levels = L3.margin := by
  apply le_antisymm
  · exact Finset.inf'_le (fun i => (levels i).margin) (Finset.mem_univ (3 : Fin 4))
  · exact (Finset.le_inf'_iff _ _).mpr (fun i _ => narrowest i)

/-- This implication needs a witness for the dynamics and jumps on each
level. The four rows in the parameter file establish only the static part. -/
theorem four_levels (a v₀ v : Fin 4 → ℝ) (t : ℝ) (N : ℕ)
    (ha : ∀ i, 0 < a i) (hv : ∀ i, 0 ≤ v₀ i) (ht : 0 ≤ t)
    (runs : ∀ i, ∃ j : ℕ, Trace (levels i) (v₀ i) t j (v i) ∧
      (j : ℝ) ≤ N + t / (levels i).dwell) :
    0 < L3.margin ∧ 0 < factor levels N ∧
    energy a v ≤ factor levels N * Real.exp (-(L3.margin * t)) * energy a v₀ := by
  have h := hierarchy levels a v₀ v t N all_valid
    (fun i => margins.1.trans_le (narrowest i)) ha hv ht runs
  rwa [rate_eq] at h

/-- Explicit realization of the assumptions on the common continuous
clock, with no jumps and no perturbations. This is a model example. -/
theorem nominal_run (i : Fin 4) {t : ℝ} (ht : 0 ≤ t) :
    Trace (levels i) 1 t 0 (Real.exp (-(levels i).γ * t)) := by
  let b := levels i
  let V (s : ℝ) := Real.exp (-b.γ * s)
  have initial : Trace b 1 0 0 (V 0) := by
    simpa [V] using (Trace.start : Trace b 1 0 0 1)
  have hd (s : ℝ) : HasDerivAt V (V s * -b.γ) s := by
    simpa [V] using ((hasDerivAt_id' s).const_mul (-b.γ)).exp
  have localBound (s : ℝ) : Local b (V s) (V s * -b.γ) := by
    have valid : b.valid := all_valid i
    obtain ⟨_, hθ, hρ, hd, hη, hβ, hτ, _, _⟩ := valid
    have hv : 0 < V s := Real.exp_pos _
    refine ⟨-b.γ * V s, 0, 0, 0, ?_, le_rfl, ?_, ?_, ?_⟩
    · simp [mul_comm]
    · rw [abs_zero]; positivity
    · rw [abs_zero]; positivity
    · positivity
  have tr := Trace.flow V (fun s => V s * -b.γ) initial ht
    (fun _ _ => (Real.exp_pos _).le) (fun s _ => (hd s).continuousAt.continuousWithinAt)
    (fun s _ => hd s) (fun s _ => localBound s)
  simpa only [zero_add] using tr

end RCS.Canonical
