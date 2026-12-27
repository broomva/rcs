import RCS
import Lean.Util.CollectAxioms

/- Keep the paper's proof obligations explicit. Removing a declaration breaks
its resolved name here. Check transitive dependencies, including helpers. -/
open Lean in
run_cmd do
  let claims := #[
    ``RCS.Budget.mutation_iff,
    ``RCS.Budget.mutation_zero,
    ``RCS.Budget.absorb,
    ``RCS.Budget.frozen_requires_at_most_one,
    ``RCS.fold_sufficient,
    ``RCS.Local.bound,
    ``RCS.step_bound,
    ``RCS.flow_bound,
    ``RCS.Trace.envelope,
    ``RCS.Trace.dwell_bound,
    ``RCS.hierarchy,
    ``RCS.state_rate,
    ``RCS.Canonical.valid_L0,
    ``RCS.Canonical.valid_L1,
    ``RCS.Canonical.valid_L2,
    ``RCS.Canonical.valid_L3,
    ``RCS.Canonical.rounded_L0,
    ``RCS.Canonical.rounded_L1,
    ``RCS.Canonical.rounded_L2,
    ``RCS.Canonical.rounded_L3,
    ``RCS.Canonical.margins,
    ``RCS.Canonical.incompatible_L0,
    ``RCS.Canonical.governance_share,
    ``RCS.Canonical.autonomic_share,
    ``RCS.Canonical.all_valid,
    ``RCS.Canonical.narrowest,
    ``RCS.Canonical.rate_eq,
    ``RCS.Canonical.four_levels,
    ``RCS.Canonical.nominal_run,
    ``RCS.Example.parameters,
    ``RCS.Example.frozen,
    ``RCS.Example.energy_bound,
    ``RCS.Example.state_counterexample,
    ``RCS.Example.clock_counterexample,
    ``RCS.Drive.rewards,
    ``RCS.Drive.riccati_counterexample,
    ``RCS.Drive.edge_pos,
    ``RCS.Drive.edge_lt,
    ``RCS.Drive.strict_decrease,
    ``RCS.Drive.trapped,
    ``RCS.Drive.no_local_attraction,
    ``RCS.LQR.input_onto,
    ``RCS.LQR.Q_positive,
    ``RCS.LQR.riccati,
    ``RCS.LQR.closed_loop,
    ``RCS.LQR.spectrum,
    ``RCS.LQR.derivative,
    ``RCS.LQR.spectral_bound_fails,
    ``RCS.LQR.repaired_bound,
    ``RCS.Measurement.midpoint,
    ``RCS.Measurement.saturation,
    ``RCS.Measurement.margin_eq,
    ``RCS.Measurement.cutoff_bounds,
    ``RCS.Measurement.positive_iff,
    ``RCS.Measurement.grid_sign,
    ``RCS.Measurement.max_persists,
    ``RCS.Measurement.stays_negative,
    ``RCS.Measurement.history_pair,
    ``RCS.Measurement.partial_observation,
    ``RCS.Measurement.calibrated_lower]
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for claim in claims do
    let some (.thmInfo _) := (← getEnv).find? claim
      | throwError "{claim} must be a theorem"
    for dep in ← collectAxioms claim do
      unless allowed.contains dep do
        throwError "{claim} depends on unexpected axiom {dep}"
  logInfo m!"Checked {claims.size} RCS theorems against the standard axiom list."
