---
title: "Paper 1 — Experimental Protocol"
tags: [rcs, paper, protocol, experimental-design]
aliases: [P1-PROTOCOL]
created: "2026-04-23"
updated: "2026-12-27"
status: draft
related:
  - "[[p1-stability/README]]"
  - "[[p0-foundations/README]]"
---

# Paper 1 experimental protocol

Only the controlled replay contributes results to this edition. The
five-condition field study remains a proposal. Keep the two data sources separate.

## Controlled replay

### Implementation and inputs

The [driver](experiment/replay.rs) calls the public methods of
`autonomic-core` in Life commit `45418888a64c51615c318c30f1ce8c2ad739a960`.
The [checker](experiment/check.py) archives that commit, compares its parsed
TOML mirror with [the RCS parameters](../../data/parameters.toml), adds the driver
as a Cargo example and runs it with the original lockfile. The experiment
does not run an agent, send requests or read a user's session history.

| Source at the pinned revision | What to check |
|---|---|
| [Budget and estimator](https://github.com/broomva/life/blob/45418888a64c51615c318c30f1ce8c2ad739a960/crates/autonomic/autonomic-core/src/rcs_budget.rs) | The prior, signal normalization, gap accumulation, clipping, hold and margin formula |
| [Economic state](https://github.com/broomva/life/blob/45418888a64c51615c318c30f1ce8c2ad739a960/crates/autonomic/autonomic-core/src/economic.rs) | Default 30,000 ms minimum hold |
| [Daemon](https://github.com/broomva/life/blob/45418888a64c51615c318c30f1ce8c2ad739a960/crates/arcan/arcand/src/canonical.rs) | The observation after a completed run in `evaluate_after_run` |
| [Vigil metrics](https://github.com/broomva/life/blob/45418888a64c51615c318c30f1ce8c2ad739a960/crates/vigil/life-vigil/src/metrics.rs) | `life.control_margin_l1` and label `life.rcs.level` |

Each CSV row starts from a fresh `HomeostaticState::for_agent` and
`MarginEstimator::for_l1`. The initial timestamp is zero. The first observation
at 1000 ms starts the clock. All following gaps are nonnegative integers.
The inputs remain fixed within each history.

- Let `i,j` range independently over 0, 1 and 2. Set context pressure to
  `i/2` and memory commits to `10*j`. Keep tool density and compactions at
  zero. These choices realize adaptation activity `a=i/2` and design
  activity `d=j/2`. Some inputs deliberately exercise states beyond those
  that the daemon writes on each cycle.
- For each pair supply one gap from 0 through 1200 ms inclusive, giving
  9 × 1201 independent cases. The equal-timestamp case adds no elapsed time.
- Finally, with `i=j=0`, use gaps `500+600+100` and `1000+100+100` in two
  separate estimators. Each receives four observations over 1200 ms.
  No warm-up, fitting, randomization or censoring is applied.

The [CSV](experiment/measurements.csv.gz) stores `i,j,gaps_ms` in that order,
then `events,window_ms`, then the returned `rho,eta,tau_bar,tau_a,margin`.
The plus sign separates consecutive gaps. The two tau columns are in
seconds. The exported numerical values use Rust's decimal formatting for
binary floating-point results.

### Analysis and reproduction

Run from the RCS root. The offline check uses Python 3.11+ and its standard
library. Replaying Rust requires Git, tar, Cargo with the Life toolchain
(1.99.0), a C linker, the Protocol Buffers compiler and access to the locked
Cargo dependencies. A clone of [Life](https://github.com/broomva/life)
must contain the pinned commit. Its checked-out branch is irrelevant.

```sh
make params-check test-p1
make replay-p1 LIFE_REPO=/path/to/life
make lean-cache
make test-lean
make build-p1 epub-p1
```

For both the stored and fresh data, the checker enumerates every expected
case, checks the event count and clock exactly and compares the numerical
fields to a 50-digit decimal reconstruction. The absolute difference must
be less than 1e-12 for each field. Each margin must have magnitude above
1e-5 and the sign predicted by `g + 20*i + 5*j < 948` for positivity, where
`g` is the largest gap. The first negative gaps and the two rounded history
readings must match [the generated paper values](sections/readings.tex).
The [Lean model](../../lean/RCS/Measurement.lean) proves this sign rule
over the reals. The decimal tolerance is an implementation check, with no
claim about the error between a proxy and plant dynamics.

To intentionally regenerate the archived data and render the figure,
install Matplotlib (tested with 3.11.2) and run

```sh
python3 papers/p1-stability/experiment/check.py --life /path/to/life --record
python3 papers/p1-stability/experiment/plot.py
make test-p1 build-p1 epub-p1
```

Review changes to the CSV, table and figure together. The plot uses only
the diagonal profiles from the single-gap sweep. The lower panel enlarges
880–970 ms. The dots identify actual grid samples, without interpolation.

## Proposed field study

No production observations are included here. This study asks whether
estimator outputs track independent measurements of energy change. It
requires additional instrumentation and a capture harness. In particular,
the pinned L1 code records on completed runs. A 500 ms scrape interval
does not create two independent observations per second. Inspect each
level's update path and verify actual metric names and units before use.

### Run matrix

Use a single host, 30 minutes per trial, three seeds (0, 1, 2) per row.
Discard the first 60 seconds for analysis, retaining that history for
estimator reconstruction. Record daemon versions, hardware, clock source,
tick and scrape periods, economic mode, hold settings, journal flush policy,
perturbation schedule and both repository revisions. An estimator reset
must have a distinct lifetime identifier.

| Row | Label | Intervention | Comparison |
|---|---|---|---|
| A | baseline | Idle, no prompts | Identify missing observations and idle gaps |
| B | steady-task | One benign task per 30 seconds | Measure completion cadence and activity |
| C | adaptation | Vary context load | Separate adaptation pressure from timing |
| D | delay-injected | Vary tool latency at matched load | Compare measured latency with inter-event gaps |
| E | mode-sweep | Cycle through the four economic modes | Compare actual switches with the configured hold |

### Required evidence

1. Capture raw input states and timestamps at each estimator update. Record
   the lifetime, level, current margin, four costs, nominal decay and running
   maximum. Log resets, missing observations and clock reversals explicitly.
2. Independently measure path delay, energy before and after each event,
   changes to the controller, switch times, jump ratios and elapsed time on
   a common clock. Keep an independent reference for energy and equilibrium.
   Verify the local inequalities and jump-count bounds from Paper 0.
3. Report nonpositive samples separately from transitions into a nonpositive
   interval. Attribute a component only with a specified comparison. A
   gauge crossing alone cannot identify a cause or an unstable execution.
4. Compute a four-level minimum only for synchronized, complete data with
   explicit calibration bounds. A stale or missing level leaves it unknown.
   A fitted recovery exponent requires a declared fit window, energy
   definition and treatment of jumps. A state-norm rate and an energy
   exponent have different interpretations under quadratic comparison.

### Proposed data and analysis

Keep field captures under `data/p1-runs/` separately from the replay.
Use an append-only `manifest.ndjson` with run ID, row, seed, start and
end timestamps, Life and RCS revisions, anonymized host ID and notes.
For each `runs/<run-id>/`, retain `config.toml`, `git-sha.txt`, the actual
`rcs-parameters.toml` mirror, `metrics.ndjson`, `events.ndjson` and a README.
Metric records need a UTC timestamp, monotonic elapsed time, run ID, lifetime,
level, metric name, unit and value. Event records need the same identifiers,
event kind and relevant numeric details. Exclude user content, secrets and
identifying host data from any publication.

Report per-level traces, the minimum by regime where identifiable, median
cost components, the frequency and duration of nonpositive episodes, and
delay sensitivity. Keep seeds separate and display missingness. These
analyses require field data and cannot be inferred from the grid frequencies.
