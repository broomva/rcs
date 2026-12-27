import RCS.Budget

/-! Sufficient trajectory conditions for the recursive estimate in Paper 0.
A rate is per unit time. A discrete update consumes one unit, a continuous
flow its actual duration, and a mode switch consumes zero time. -/
noncomputable section
namespace RCS
open Real Set

/-- Explicit extra hypothesis relating the *actual* change to its components. -/
def Local (b : Budget) (v change : ℝ) : Prop :=
  ∃ nominal adapt design lag : ℝ,
    change ≤ nominal + adapt + design + lag ∧ nominal ≤ -b.γ * v ∧
    |adapt| ≤ b.Lθ * b.ρ * v ∧ |design| ≤ b.Ld * b.η * v ∧
    lag ≤ b.β * b.delay * v

theorem Local.bound {b : Budget} {v change : ℝ} (h : Local b v change) :
    change ≤ -b.flow * v := by
  obtain ⟨_, _, _, _, split, nom, a, d, l⟩ := h
  exact b.absorb split nom a d l

/-- One-step comparison, without identifying a finite difference with a derivative. -/
theorem step_bound {b : Budget} {v w : ℝ} (hv : 0 ≤ v) (h : Local b v (w - v)) :
    w ≤ exp (-b.flow) * v := by
  have hm := mul_le_mul_of_nonneg_right (Real.one_sub_le_exp_neg b.flow) hv
  linarith only [h.bound, hm]

/-- Integrating factor proof on a single closed flow interval. -/
theorem flow_bound {b : Budget} {T : ℝ} (hT : 0 ≤ T) (V D : ℝ → ℝ)
    (hc : ContinuousOn V (Icc 0 T))
    (hd : ∀ s ∈ Ioo 0 T, HasDerivAt V (D s) s)
    (hl : ∀ s ∈ Ioo 0 T, Local b (V s) (D s)) :
    V T ≤ exp (-(b.flow * T)) * V 0 := by
  have mon : AntitoneOn (fun s => exp (b.flow * s) * V s) (Icc 0 T) := by
    apply antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc (0 : ℝ) T)
      (f' := fun s => exp (b.flow * s) * b.flow * V s + exp (b.flow * s) * D s)
    · exact (Real.continuous_exp.comp (continuous_const.mul continuous_id)).continuousOn.mul hc
    · intro s hs
      rw [interior_Icc] at hs
      have e := ((hasDerivAt_id' s).const_mul b.flow).exp
      rw [mul_one] at e
      exact (e.mul (hd s hs)).hasDerivWithinAt
    · intro s hs
      rw [interior_Icc] at hs
      have h := mul_le_mul_of_nonneg_left (hl s hs).bound (exp_pos (b.flow * s)).le
      linarith only [h]
  have h := mon (left_mem_Icc.mpr hT) (right_mem_Icc.mpr hT) hT
  simp only [mul_zero, exp_zero, one_mul] at h
  rw [Real.exp_neg, le_inv_mul_iff₀ (exp_pos _)]
  exact h

/-- A finite prefix, indexed by elapsed time, number of jumps and final energy.
Each level of a coupled system must supply such a prefix along the same run. -/
inductive Trace (b : Budget) (v₀ : ℝ) : ℝ → ℕ → ℝ → Prop
  | start : Trace b v₀ 0 0 v₀
  | step {t : ℝ} {j : ℕ} {v w : ℝ} (prev : Trace b v₀ t j v)
      (hv : 0 ≤ v) (hw : 0 ≤ w) (h : Local b v (w - v)) :
      Trace b v₀ (t + 1) j w
  | flow {t T : ℝ} {j : ℕ} (V D : ℝ → ℝ) (prev : Trace b v₀ t j (V 0))
      (hT : 0 ≤ T) (hv : ∀ s ∈ Icc 0 T, 0 ≤ V s)
      (hc : ContinuousOn V (Icc 0 T))
      (hd : ∀ s ∈ Ioo 0 T, HasDerivAt V (D s) s)
      (hl : ∀ s ∈ Ioo 0 T, Local b (V s) (D s)) :
      Trace b v₀ (t + T) j (V T)
  | jump {t : ℝ} {j : ℕ} {v w : ℝ} (prev : Trace b v₀ t j v)
      (hw : 0 ≤ w) (h : w ≤ b.ν * v) : Trace b v₀ t (j + 1) w

/-- Accumulate before using the average dwell constraint. -/
theorem Trace.envelope {b : Budget} {v₀ t v : ℝ} {j : ℕ}
    (tr : Trace b v₀ t j v) (hν : 1 ≤ b.ν) :
    v ≤ exp (j * log b.ν - b.flow * t) * v₀ := by
  induction tr with
  | start => simp
  | step prev hv hw h ih =>
    refine (step_bound hv h).trans ?_
    refine (mul_le_mul_of_nonneg_left ih (exp_pos _).le).trans_eq ?_
    rw [← mul_assoc, ← Real.exp_add]
    congr 2
    ring
  | flow V D prev hT hv hc hd hl ih =>
    refine (flow_bound hT V D hc hd hl).trans ?_
    refine (mul_le_mul_of_nonneg_left ih (exp_pos _).le).trans_eq ?_
    rw [← mul_assoc, ← Real.exp_add]
    congr 2
    ring
  | jump prev hw h ih =>
    refine h.trans ((mul_le_mul_of_nonneg_left ih (by linarith : 0 ≤ b.ν)).trans_eq ?_)
    rw [← mul_assoc, ← Real.exp_log (by linarith : 0 < b.ν)] -- expand the jump multiplier
    simp only [Real.log_exp, ← Real.exp_add, Nat.cast_add, Nat.cast_one]
    congr 2
    ring

/-- The dwell-time hypothesis is an inequality on actual switch counts.
The burst allowance contributes a prefactor, not a decay rate. -/
theorem Trace.dwell_bound {b : Budget} {v₀ t v : ℝ} {j N : ℕ}
    (tr : Trace b v₀ t j v) (hv : 0 ≤ v₀) (hν : 1 ≤ b.ν)
    (hd : 0 < b.dwell) (count : (j : ℝ) ≤ N + t / b.dwell) :
    v ≤ b.ν ^ N * exp (-(b.margin * t)) * v₀ := by
  have jump := mul_le_mul_of_nonneg_right count (Real.log_nonneg hν)
  have hpow : b.ν ^ N = exp (N * log b.ν) := by
    rw [Real.exp_nat_mul, Real.exp_log (by linarith : 0 < b.ν)]
  refine (tr.envelope hν).trans (mul_le_mul_of_nonneg_right ?_ hv)
  rw [hpow, ← Real.exp_add, Real.exp_le_exp]
  unfold Budget.margin
  calc
    _ ≤ ((N : ℝ) + t / b.dwell) * log b.ν - b.flow * t := by linarith only [jump]
    _ = _ := by field_simp; ring

end RCS
