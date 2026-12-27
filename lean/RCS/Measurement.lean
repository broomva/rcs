import RCS.Canonical

/-! Paper 1. Real arithmetic for Life's L1 estimator at a 30 s hold.
The inputs are the two normalized activity signals and the running
maximum inter-event gap in milliseconds. Rust and floating-point
agreement are checked separately by the Paper 1 replay. -/
noncomputable section
namespace RCS.Measurement
open Canonical Finset

def clip (g : ℝ) : ℝ := min 1000 (max 50 g)

def estimate (a d g : ℝ) : Budget :=
  { L1 with
    ρ := L1.ρ * (1/2 + a)
    η := L1.η * (1/2 + d)
    delay := clip g / 1000 }

def cutoff (a d : ℝ) : ℝ :=
  2000 * (L1.margin + 0.0625 - 0.020 * a - 0.005 * d)

/-- The prior is reproduced by the midpoint activities with a 100 ms gap. -/
theorem midpoint : estimate (1/2) (1/2) 100 = L1 := by
  norm_num [estimate, clip, L1]

/-- The gauge cannot distinguish larger pauses once the delay cap is hit. -/
theorem saturation (a d : ℝ) {g : ℝ} (hg : 1000 ≤ g) :
    estimate a d g = estimate a d 1000 := by
  have h : clip g = clip 1000 := by
    rw [clip, min_eq_left (le_max_of_le_right hg)]
    norm_num [clip]
  simp only [estimate, h]

theorem margin_eq (a d g : ℝ) :
    (estimate a d g).margin = (cutoff a d - clip g) / 2000 := by
  norm_num [cutoff, estimate, Budget.margin, Budget.flow, L1]
  ring

theorem cutoff_bounds {a d : ℝ} (ha : a ∈ Set.Icc (0 : ℝ) 1) (hd : d ∈ Set.Icc (0 : ℝ) 1) :
    897.967 < cutoff a d ∧ cutoff a d < 947.969 := by
  have h := abs_lt.mp rounded_L1
  unfold cutoff
  constructor <;> linarith only [h.1, h.2, ha.1, ha.2, hd.1, hd.2]

/-- Clipping outside the transition band leaves the sign test unchanged. -/
theorem positive_iff {a d : ℝ} (ha : a ∈ Set.Icc (0 : ℝ) 1) (hd : d ∈ Set.Icc (0 : ℝ) 1)
    (g : ℝ) : 0 < (estimate a d g).margin ↔ g < cutoff a d := by
  obtain ⟨lo, hi⟩ := cutoff_bounds ha hd
  have lower : 50 < cutoff a d := by linarith
  have upper : ¬ (1000 : ℝ) < cutoff a d := by linarith
  rw [margin_eq, lt_div_iff₀ (by norm_num : (0 : ℝ) < 2000), zero_mul, sub_pos]
  simp [clip, lower, upper]

/-- A strict gap on both sides of zero, even for the closest grid points. -/
theorem grid_sign (i j g : ℕ) (hi : i ≤ 2) (hj : j ≤ 2) :
    let m := (estimate (i/2 : ℝ) (j/2 : ℝ) g).margin
    (g + 20*i + 5*j < 948 → 0.00001 < m) ∧
    (948 ≤ g + 20*i + 5*j → m < -0.00001) := by
  have h := abs_lt.mp rounded_L1
  have hi' : (i : ℝ) ≤ 2 := by exact_mod_cast hi
  have hj' : (j : ℝ) ≤ 2 := by exact_mod_cast hj
  dsimp only
  rw [margin_eq]
  unfold cutoff clip
  constructor
  · intro hpos
    have hsum : (g : ℝ) + 20*i + 5*j ≤ 947 := by
      exact_mod_cast (show g + 20*i + 5*j ≤ 947 by omega)
    have hclip : min (1000 : ℝ) (max 50 g) + 20*i + 5*j ≤ 947 := by
      have : max (50 : ℝ) g ≤ 947 - 20*i - 5*j :=
        max_le (by linarith) (by linarith)
      linarith [min_le_of_right_le this (a := (1000 : ℝ))]
    linarith
  · intro hneg
    have hsum : (948 : ℝ) ≤ g + 20*(i : ℝ) + 5*(j : ℝ) := by exact_mod_cast hneg
    have hclip : 948 - 20*(i : ℝ) - 5*j ≤ min (1000 : ℝ) (max 50 g) := by
      apply le_min
      · linarith [Nat.cast_nonneg (α := ℝ) i, Nat.cast_nonneg (α := ℝ) j]
      · exact le_max_of_le_right (by linarith)
    linarith

theorem max_persists (g : ℕ) (tail : List ℕ) : g ≤ tail.foldl max g := by
  induction tail generalizing g with
  | nil => exact le_rfl
  | cons x xs ih => exact (le_max_left g x).trans (ih (max g x))

/-- The delay proxy has no expiry in this estimator. Activity can vary. -/
theorem stays_negative {g : ℕ} (h : 948 ≤ g) (tail : List ℕ)
    {a d : ℝ} (ha : a ∈ Set.Icc (0 : ℝ) 1) (hd : d ∈ Set.Icc (0 : ℝ) 1) :
    (estimate a d (↑(tail.foldl max g) : ℝ)).margin < 0 := by
  have hg : (948 : ℝ) ≤ ↑(tail.foldl max g) := by exact_mod_cast h.trans (max_persists g tail)
  have hc : (948 : ℝ) ≤ clip (↑(tail.foldl max g) : ℝ) :=
    le_min (by norm_num) (le_max_of_le_right hg)
  rw [margin_eq]
  linarith [(cutoff_bounds ha hd).2]

/-- Four observations in 1.2 s, same last gap and final activity. -/
theorem history_pair :
    0 < (estimate 0 0 (↑([500, 600, 100].foldl max (0 : ℕ) : ℕ) : ℝ)).margin ∧
    (estimate 0 0 (↑([1000, 100, 100].foldl max (0 : ℕ) : ℕ) : ℝ)).margin < 0 := by
  change 0 < (estimate 0 0 ((600 : ℕ) : ℝ)).margin ∧
    (estimate 0 0 ((1000 : ℕ) : ℝ)).margin < 0
  have hz : (0 : ℝ) ∈ Set.Icc (0 : ℝ) 1 := ⟨le_rfl, by norm_num⟩
  exact ⟨(positive_iff hz hz _).mpr (by norm_num; linarith [(cutoff_bounds hz hz).1]),
    stays_negative (g := 1000) (by decide) [] hz hz⟩

/-- An L1 reading cannot identify even the sign of the four-level minimum.
Increasing only the unobserved L3 delay gives a second valid budget. -/
theorem partial_observation :
    ∃ b : Fin 4 → Budget, (∀ i, (b i).valid) ∧ b 1 = levels 1 ∧
      rate b < 0 ∧ 0 < rate levels := by
  let b : Fin 4 → Budget := fun i =>
    if i = 3 then { L3 with delay := L3.delay + 10000 } else levels i
  refine ⟨b, ?_, by simp [b], ?_, rate_eq.symm ▸ margins.1⟩
  · intro i
    by_cases hi : i = 3
    · norm_num [b, hi, Budget.valid, L3]
    · simpa [b, hi] using all_valid i
  · have h : rate b ≤ (b 3).margin := inf'_le (fun i => (b i).margin) (mem_univ 3)
    have loss : (b 3).margin = L3.margin - 10000 * L3.β := by
      simp [b, Budget.margin, Budget.flow]
      ring
    rw [loss] at h
    have upper := (abs_lt.mp rounded_L3).2
    norm_num [L3] at h upper
    linarith

/-- With simultaneous per-level error bounds, the minimum of the lower
endpoints is a lower bound on the true minimum. Calibration is a premise. -/
theorem calibrated_lower {ι : Type} [Fintype ι] [Nonempty ι] (b : ι → Budget)
    (m ε : ι → ℝ) (cal : ∀ i, |m i - (b i).margin| ≤ ε i) :
    univ.inf' univ_nonempty (fun i => m i - ε i) ≤ rate b := by
  apply le_inf' _ _
  intro i hi
  exact (inf'_le (fun k => m k - ε k) hi).trans (by linarith [(abs_le.mp (cal i)).2])

end RCS.Measurement
