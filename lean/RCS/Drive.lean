import RCS.Budget

/-! Paper 0, prop:reward. Separate the algebraic reward identity from
additional conditions needed for stability and optimal control. -/
noncomputable section
namespace RCS.Drive

/-- A finite sum of undiscounted drive reductions telescopes for any drive. -/
theorem rewards (D : ℕ → ℝ) (n : ℕ) :
    ∑ k ∈ Finset.range n, (D k - D (k+1)) = D 0 - D n := by
  induction n with
  | zero => simp
  | succ n ih => rw [Finset.sum_range_succ, ih]; ring

/-- Scalar continuous-time algebraic Riccati equation. -/
def CARE (A B Q R P : ℝ) : Prop := 2 * A * P - (P * B)^2 / R + Q = 0

/-- Fixed setpoint 0, A = B = 0, Q = R = 1. The dynamics are identically
zero for every input. A fixed setpoint and quadratic cost allow this uncontrollable mode. -/
theorem riccati_counterexample :
    (0 : ℝ) ≤ 1 ∧ (0 : ℝ) < 1 ∧
    (∀ x u : ℝ, 0 * x + 0 * u = 0) ∧ ¬ ∃ P : ℝ, CARE 0 0 1 1 P := by
  norm_num [CARE]

/-- The lower endpoint of the interval between consecutive reciprocal
integers containing x (for x > 0). -/
def edge (x : ℝ) : ℝ := 1 / ((⌊1 / x⌋₊ : ℝ) + 1)

theorem edge_pos (x : ℝ) : 0 < edge x := by unfold edge; positivity

theorem edge_lt {x : ℝ} (h : 0 < x) : edge x < x := by
  exact (one_div_lt (by positivity) h).mpr (Nat.lt_floor_add_one (1 / x))

/-- A discontinuous transition fixing zero. Positive states move halfway
to a positive lower endpoint but never cross it. -/
def F (x : ℝ) : ℝ := if 0 < x then (x + edge x) / 2 else 0

theorem strict_decrease : F 0 = 0 ∧ ∀ x : ℝ, x ≠ 0 → F x ^ 2 < x ^ 2 := by
  refine ⟨by norm_num [F], ?_⟩
  intro x hx
  unfold F
  split
  · next h =>
      have hp := edge_pos x
      exact (sq_lt_sq₀ (by positivity) h.le).mpr (by linarith [edge_lt h])
  · simpa using sq_pos_of_ne_zero hx

theorem trapped (u : ℝ) (hu : 0 < u) (k : ℕ) : edge u < F^[k] u := by
  induction k with
  | zero => exact edge_lt hu
  | succ k ih =>
    let y := F^[k] u
    have hy : 0 < y := (edge_pos u).trans ih
    have hi : 1 / y < (⌊1 / u⌋₊ : ℝ) + 1 := (one_div_lt (by positivity) hy).mp ih
    have hh : ⌊1 / y⌋₊ < ⌊1 / u⌋₊ + 1 := by
      apply (Nat.floor_lt (by positivity : 0 ≤ 1 / y)).mpr
      push_cast
      exact hi
    have le : (⌊1 / y⌋₊ : ℝ) ≤ ⌊1 / u⌋₊ := by exact_mod_cast Nat.le_of_lt_succ hh
    have he : edge u ≤ edge y :=
      one_div_le_one_div_of_le (by positivity) (add_le_add_right le 1)
    rw [Function.iterate_succ_apply']
    change edge u < F y
    rw [F, if_pos hy]
    change edge u < y at ih
    linarith

/-- Even arbitrarily close to zero, some orbits stay away from zero. -/
theorem no_local_attraction (δ : ℝ) (h : 0 < δ) :
    ∃ x ε : ℝ, |x| < δ ∧ 0 < ε ∧ ∀ k : ℕ, ε < |F^[k] x| := by
  have pos : 0 < δ / 2 := by positivity
  exact ⟨δ/2, edge (δ/2), by rw [abs_of_pos pos]; linarith, edge_pos _,
    fun k => (trapped _ pos k).trans_le (le_abs_self _)⟩

end RCS.Drive
