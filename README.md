# Recursive Controlled Systems (RCS)

A self-similar control-theoretic formalization for autonomous AI agents.

## Abstract

We introduce the **Recursive Controlled System** (RCS), a 7-tuple
$\Sigma = (\mathcal{X}, \mathcal{Y}, \mathcal{U}, f, h, S, \Pi)$ whose
controller $\Pi$ is itself an RCS at the next hierarchical level. This
produces a self-similar hierarchy where the same state-space structure —
state, observation, control, dynamics, safety shield, controller — applies at
every level, from external plant control through internal homeostasis through
meta-optimization through governance.

[Paper 0](papers/p0-foundations/README.md) proves a conditional stability
estimate for finite hierarchies. Given bounds on energy changes along the
coupled execution and on actual switching, positive margins imply energy
decay at the smallest margin. Quadratic comparison gives half that exponent
for the state norm.

The [Lean 4 proofs](lean/README.md) cover flows, unit updates, jumps,
finite composition and counterexamples. They also check the four numerical
margins and identify L3 as the minimum. Applying the estimate to a live
agent requires separate evidence for its trajectories and time units.

[Paper 1](papers/p1-stability/README.md) tests the Life L1 estimator
on controlled state histories. Its running maximum can keep the estimate
negative after a pause. The Lean model proves the sign thresholds and
shows why one level cannot determine the sign of the hierarchy minimum.

## Paper Series

| # | Title | Status | Target |
|---|-------|--------|--------|
| P0 | RCS Foundations | Drafting | Workshop, Dec 2026 |
| P1 | [When Does the Stability Gauge Change Sign?](papers/p1-stability/main.pdf) | Controlled replay | CDC/L4DC, May 2027 |
| P2 | EGRI as Meta-Controller | Planned | ICML/AAMAS, May 2027 |
| P3 | Self-Referential Observers | Planned | AAAI, Sep 2027 |
| P4 | Fleet Cooperative Resilience | Planned | IEEE TAI, Mar 2028 |

## Building & testing

Use Python 3.11+, [Tectonic](https://tectonic-typesetting.github.io/) for
PDFs and [elan](https://github.com/leanprover/elan) for the pinned Lean
toolchain. The microRCS suite uses pytest, numpy, matplotlib and anthropic.
Pandoc 3 is needed only for EPUB.

```sh
make lean-cache      # first run, download the required mathlib modules
make test-lean       # check generated inputs, build proofs and audit axioms
make test-p1         # validate the archived Paper 1 measurements
make test            # Lean, Paper 1, microRCS and Python numerical tests
make build-p0        # Paper 0 article and IEEE PDFs
make build-p1 epub-p1 # Paper 1 article, IEEE and EPUB editions
make epub-p0         # reflowable edition of Paper 0
```

## Canonical parameters

Edit the budget inputs and derived caches in [data/parameters.toml](data/parameters.toml).
Run `make params` to regenerate both [LaTeX macros](latex/parameters.tex) and
[Lean inputs](lean/RCS/Numbers.lean), then run `make test` and rebuild the paper.
CI checks both generated files. The numerical tests check the margin formula.
The dynamical conditions are stated in [the theorem](papers/p0-foundations/sections/stability.tex).

## Structure

```
rcs/
├── data/             # CANONICAL numeric data — language-agnostic source of truth
│   └── parameters.toml   # (γ, ρ, L_θ, L_d, η, β, τ̄, ν, τ_a) per level
├── latex/            # SHARED LaTeX infrastructure (preamble, refs, generated params)
│   ├── preamble.tex
│   ├── references.bib
│   └── parameters.tex    # GENERATED — do not edit by hand
├── lean/             # Lean 4 proofs, counterexamples and axiom checks
├── papers/           # one self-contained build target per paper
│   ├── p0-foundations/   # main.tex + main-ieee.tex + PDFs
│   ├── p1-stability/     # controlled replay, protocol and paper
│   ├── p2-egri/
│   ├── p3-observers/
│   └── p4-fleet/
├── scripts/          # build tooling (TOML → LaTeX and Lean)
├── tests/            # numerical checks and simulations
├── specs/            # design specifications
├── refs/             # reading notes for cited works (PDFs gitignored)
└── docs/             # working documents, mapping tables
```

## Key References

- Eslami & Yu (2026). "A Control-Theoretic Foundation for Agentic Systems." arXiv:2603.10779
- Keramati & Gutkin (2014). "Homeostatic reinforcement learning." eLife.
- Ashby (1952). *Design for a Brain.* Chapman & Hall.
- Beer (1972). *Brain of the Firm.* Allen Lane.
- Quijano et al. (2017). "Population Games in Distributed Control." IEEE CSM.
- Chacon-Chamorro et al. (2025). "Cooperative Resilience in AI MAS." IEEE TAI.

## License

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) — cite as:

> Escobar-Valbuena, C. D. (2026). Recursive Controlled Systems: A Self-Similar
> Control-Theoretic Foundation for Autonomous AI Agents. Working draft.
