import RCS.Budget

/-! Paper 0, LQR appendix, sec:app-lqr. An explicit two-dimensional
instance. Matrices are expanded in coordinates so each identity reduces
to polynomial arithmetic. A = [[-3/4, 3/2], [0, -3/4]], B = I/2,
R = P = I, K = I/2, C = I, Q = [[7/4, -3/2], [-3/2, 7/4]].
Full input rank and full state observation avoid hidden or unreachable modes. -/
noncomputable section
namespace RCS.LQR

def A₁ (x y : ℝ) := -3/4 * x + 3/2 * y
def A₂ (y : ℝ) := -3/4 * y
def B (u : ℝ) := u / 2
def K (x : ℝ) := x / 2
def V (x y : ℝ) := x^2 + y^2
def Q (x y : ℝ) := 7/4 * (x^2 + y^2) - 3 * x * y
def f₁ (x y : ℝ) := A₁ x y - B (K x)
def f₂ (y : ℝ) := A₂ y - B (K y)
def Vdot (x y : ℝ) := 2 * x * f₁ x y + 2 * y * f₂ y

theorem input_onto (x y : ℝ) : ∃ u v : ℝ, B u = x ∧ B v = y :=
  ⟨2*x, 2*y, by unfold B; ring, by unfold B; ring⟩

theorem Q_positive (x y : ℝ) (h : 0 < V x y) : 0 < Q x y := by
  unfold Q
  unfold V at h
  nlinarith [sq_nonneg (x-y)]

/-- The symmetric CARE residual vanishes as a quadratic form on every vector. -/
theorem riccati (x y : ℝ) :
    2 * (x * A₁ x y + y * A₂ y) - V (B x) (B y) + Q x y = 0 := by
  unfold A₁ A₂ V B Q
  ring

theorem closed_loop (x y : ℝ) :
    f₁ x y = -x + 3/2 * y ∧ f₂ y = -y := by
  unfold f₁ f₂ A₁ A₂ B K
  constructor <;> ring

/-- det(z I - A_cl) for the triangular matrix just computed. -/
theorem spectrum (z : ℂ) :
    (z - (-1)) * (z - (-1)) - (-3/2) * 0 = 0 ↔ z = -1 := by
  rw [mul_zero, sub_zero, mul_eq_zero, or_self, sub_eq_zero]

theorem derivative (x y : ℝ) :
    Vdot x y = -(Q x y + V (K x) (K y)) := by
  unfold Vdot f₁ f₂ A₁ A₂ B K V Q
  ring

/-- The spectral abscissa is -1, but V'(1,1) = -1 > -V(1,1) = -2. -/
theorem spectral_bound_fails : ¬ (Vdot 1 1 ≤ -1 * V 1 1) := by
  norm_num [Vdot, f₁, f₂, A₁, A₂, B, K, V]

/-- A valid uniform instantaneous rate for this same P is one half. -/
theorem repaired_bound (x y : ℝ) : Vdot x y ≤ -(1/2) * V x y := by
  rw [derivative]
  unfold V K Q
  nlinarith [sq_nonneg (x-y)]

end RCS.LQR
