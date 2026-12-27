---
title: Lean verification of RCS Papers 0 and 1
related:
  - "[[RCS Index]]"
  - "[[p0-foundations/README]]"
  - "[[p1-stability/README]]"
---

# Lean verification of Papers 0 and 1

Use Python 3.11+ and [elan](https://github.com/leanprover/elan). The
[toolchain](lean-toolchain) and [manifest](lake-manifest.json) pin Lean
4.24.0, mathlib and its transitive dependencies. From the repository root run

```sh
make lean-cache
make test-lean
```

The first command downloads the mathlib modules used here. Repeat it after
changing imports or dependencies. The second checks the generated input,
builds the library with warnings treated as errors, and runs [Audit.lean](Audit.lean).
The audit resolves each named theorem and checks its transitive dependencies
against `propext`, `Classical.choice` and `Quot.sound`. A missing theorem,
a placeholder or a new axiom in those proofs fails the check. When adding
a result, import its module through [RCS.lean](RCS.lean) and include the
theorem in the audit. The same check runs in `make test` and in CI.

## Paper 0 stability estimates

| Paper 0 | Module and result |
|---|---|
| [Budget and mutation allowance](../papers/p0-foundations/sections/mutation.tex) | [Budget](RCS/Budget.lean) defines the margin and separates positive design sensitivity from the zero case. |
| [Local changes](../papers/p0-foundations/sections/stability.tex) | [Trajectory](RCS/Trajectory.lean) defines `Local` and `Trace`. The flow proof uses an integrating factor. A discrete update consumes one time unit. Jumps consume zero time. |
| [Finite hierarchy](../papers/p0-foundations/sections/stability.tex) | [Hierarchy](RCS/Hierarchy.lean) proves `hierarchy` for any finite nonempty index type. The maximum jump prefactor suffices. The theorem `state_rate` uses a separate quadratic comparison. |
| [Four-level example](../papers/p0-foundations/sections/example.tex) | [Numbers](RCS/Numbers.lean) bounds each rounding error. [Canonical](RCS/Canonical.lean) proves the ordering, cost shares, `four_levels` and a continuous `nominal_run` without jumps or perturbations. |
| [Checks on the exponent](../papers/p0-foundations/sections/stability.tex) | [Counterexample](RCS/Counterexample.lean) exhibits the failure of the full state exponent and of an unconverted change of clock. |
| [Drive](../papers/p0-foundations/sections/drive.tex) and [observer](../papers/p0-foundations/sections/observer.tex) | [Drive](RCS/Drive.lean) proves the telescoping identity and two counterexamples. [Budget](RCS/Budget.lean) contains `fold_sufficient` for decisions. |
| [LQR appendix](../papers/p0-foundations/sections/lqr.tex) | [LQR](RCS/LQR.lean) checks a two-dimensional example in coordinates. The energy derivative admits rate one half and fails the proposed rate one. |

For a concrete controller, supply traces for the **same coupled run**
and time, with bounds on all energy changes and the observed jump counts.
The library works at the level of scalar energy histories. It does not
derive these witnesses from a controller, a time-scale ratio or the
numerical budget. The correspondence between LaTeX statements and Lean
declarations is reviewed manually.

## Paper 1 measurement checks

[Measurement.lean](RCS/Measurement.lean) uses the same canonical L1
budget with normalized activity signals and the maximum gap in milliseconds.
The configured hold stays at 30 seconds.

| Claim in the [paper](../papers/p1-stability/README.md) | Declarations in `RCS.Measurement` |
|---|---|
| Reproducing the prior and clipping long gaps | `midpoint`, `saturation` |
| Exact margin, range of thresholds and sign test | `margin_eq`, `cutoff_bounds`, `positive_iff` |
| Strict separation from zero for every integer gap on the nine profiles | `grid_sign` |
| Persistence of the peak and the negative reading, and the two matched histories | `max_persists`, `stays_negative`, `history_pair` |
| Missing levels and the minimum with simultaneous calibration bounds | `partial_observation`, `calibrated_lower` |

The model starts after normalization of the signals. It assumes that each
new gap updates the running maximum. The [Rust replay](../papers/p1-stability/PROTOCOL.md)
exercises the implementation on concrete states. Run `make test-p1` to
check its archived outputs. Neither the floating-point implementation nor
the translation from a controller to scalar histories is formally verified.

## Changing the example

Edit [parameters.toml](../data/parameters.toml) and the derived caches there.
Run `make params` to regenerate both representations and `make test` to
check them. [The generator](../scripts/gen_parameters_lean.py) reads decimals
exactly. Lean checks a real logarithm using a finite series with a rigorous
tail bound. If different inputs need more terms, adjust the truncation
orders in the generator. Changes to the minimum level, the ordering or
the cost shares require reviewing the handwritten claims and the paper.
