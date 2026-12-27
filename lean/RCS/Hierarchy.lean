import RCS.Trajectory

/-! Paper 0, thm:recursive, with the coupling obligation stated on each
actual trajectory. Any finite nonempty index type includes Fin (N + 1). -/
noncomputable section
namespace RCS
open Real Finset

variable {ι : Type} [Fintype ι] [Nonempty ι]

def rate (b : ι → Budget) : ℝ :=
  univ.inf' univ_nonempty (fun i => (b i).margin)

def factor (b : ι → Budget) (N : ℕ) : ℝ :=
  univ.sup' univ_nonempty (fun i => (b i).ν ^ N)

def energy (a v : ι → ℝ) : ℝ := ∑ i, a i * v i

/-- Finite composition. The maximum transient factor suffices for any
positive weights, and the exponent is exactly the minimum margin.
Each trace must include the perturbations experienced in the coupled run. -/
theorem hierarchy (b : ι → Budget) (a v₀ v : ι → ℝ) (t : ℝ) (N : ℕ)
    (valid : ∀ i, (b i).valid) (positive : ∀ i, 0 < (b i).margin)
    (ha : ∀ i, 0 < a i) (hv : ∀ i, 0 ≤ v₀ i) (ht : 0 ≤ t)
    (prefixes : ∀ i, ∃ j : ℕ, Trace (b i) (v₀ i) t j (v i) ∧
        (j : ℝ) ≤ N + t / (b i).dwell) :
    0 < rate b ∧ 0 < factor b N ∧
    energy a v ≤ factor b N * exp (-(rate b * t)) * energy a v₀ := by
  have switches (i : ι) : 1 ≤ (b i).ν ∧ 0 < (b i).dwell := by
    obtain ⟨_, _, _, _, _, _, _, hν, hd⟩ := valid i
    exact ⟨hν, hd⟩
  have hf (i : ι) : (b i).ν ^ N ≤ factor b N :=
    le_sup' (fun k => (b k).ν ^ N) (mem_univ i)
  have hK : 0 < factor b N := by
    obtain ⟨i⟩ := ‹Nonempty ι›
    exact lt_of_lt_of_le (pow_pos (lt_of_lt_of_le zero_lt_one (switches i).1) _) (hf i)
  refine ⟨(lt_inf'_iff _).mpr (fun i _ => positive i), hK, ?_⟩
  unfold energy
  rw [Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i _
  obtain ⟨j, tr, count⟩ := prefixes i
  obtain ⟨nu, dwell⟩ := switches i
  have hr : rate b ≤ (b i).margin := inf'_le (fun k => (b k).margin) (mem_univ i)
  have he : exp (-((b i).margin * t)) ≤ exp (-(rate b * t)) :=
    Real.exp_le_exp.mpr (neg_le_neg (mul_le_mul_of_nonneg_right hr ht))
  have hm := mul_le_mul (hf i) he (exp_pos _).le hK.le
  rw [mul_left_comm (factor b N * _)]
  exact mul_le_mul_of_nonneg_left
    ((tr.dwell_bound (hv i) nu dwell count).trans (mul_le_mul_of_nonneg_right hm (hv i)))
    (ha i).le

/-- Quadratic comparison converts the energy estimate to a state norm
estimate. Here r and r₀ stand for distances to the chosen equilibrium. -/
theorem state_rate {r r₀ V V₀ c C K ω t : ℝ} (hr : 0 ≤ r) (hr₀ : 0 ≤ r₀)
    (hc : 0 < c) (hC : 0 < C) (hK : 0 < K)
    (lower : c * r^2 ≤ V) (upper : V₀ ≤ C * r₀^2)
    (bound : V ≤ K * exp (-(ω * t)) * V₀) :
    r ≤ √(K * C / c) * exp (-(ω / 2 * t)) * r₀ := by
  have h : c * r^2 ≤ K * exp (-(ω * t)) * (C * r₀^2) :=
    lower.trans (bound.trans (mul_le_mul_of_nonneg_left upper (by positivity)))
  apply (sq_le_sq₀ hr (by positivity)).mp
  rw [mul_pow, mul_pow, Real.sq_sqrt (by positivity), sq (exp _), ← Real.exp_add,
      show -(ω / 2 * t) + -(ω / 2 * t) = -(ω * t) by ring]
  apply le_of_mul_le_mul_left _ hc
  exact h.trans_eq (by field_simp)

end RCS
