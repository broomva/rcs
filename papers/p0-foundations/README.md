---
title: "Paper 0: RCS Foundations"
tags:
  - rcs
  - paper
  - control-theory
  - category-theory
aliases:
  - P0
  - RCS Foundations Paper
created: "2026-04-16"
updated: "2026-12-27"
status: drafting
linear: BRO-697
target_venue: "Workshop (CDC or NeurIPS, Dec 2026)"
related:
  - "[[RCS Index]]"
  - "[[2026-04-16-rcs-formalization-design]]"
  - "[[eslami-2026-control-theoretic-agentic]]"
---

# Paper 0: Recursive Controlled Systems — A Self-Similar Formalization for Autonomous AI Agents

[Article PDF](main.pdf) · [IEEE PDF](main-ieee.pdf) · [EPUB](main.epub) · [Lean proofs](../../lean/README.md)

## Result

For a finite hierarchy, each level must bound the complete energy change
on the coupled run and satisfy an average dwell-time inequality. Positive
margins then imply a weighted energy bound with exponent $ω=\min_i λ_i$.
For energies comparable to squared distance the guaranteed distance
exponent is $ω/2$.

[The theorem and proof](sections/stability.tex) distinguish flow derivatives
from unit-step differences. A time-scale ratio alone leaves the local
change inequality unproved. The [four-level example](sections/example.tex)
verifies the budget arithmetic under a common clock. Its ideal nominal
flows illustrate the assumptions. Actual runtime traces need independent
validation.

The revision also [separates reward accounting from convergence](sections/drive.tex)
and [checks the quadratic decay rate in the LQR example](sections/lqr.tex).
The two TeX entry points share their mathematical sections. Run
`make build-p0 epub-p0 test-lean` from the repository root.

## Sub-Issues (Linear)

- [x] BRO-702 — Design spec document
- [ ] BRO-703 — LaTeX formal definitions
- [ ] BRO-704 — Life -> RCS mapping table
- [ ] BRO-705 — Framework unification table
- [ ] BRO-706 — `PlantInterface<L>` trait in aios-protocol

## Key References

- Eslami & Yu (2026), arXiv:2603.10779
- Ashby (1952), *Design for a Brain*
- Beer (1972), *Brain of the Firm*
- Baez & Erbele (2015), "Categories in Control"
- Keramati & Gutkin (2014), "Homeostatic reinforcement learning"
- Baltieri & Buckley (2019), "PID Control as Active Inference"
- Zhang et al. (2025), "Agentic Context Engineering" (ICLR 2026) — arXiv:2510.04618
- Shinn et al. (2023), "Reflexion" (NeurIPS)
- Madaan et al. (2023), "Self-Refine" (NeurIPS)
- Wang et al. (2023), "Voyager" — arXiv:2305.16291
- Park et al. (2023), "Generative Agents" (UIST)
