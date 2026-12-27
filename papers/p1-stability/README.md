---
title: "Paper 1 — When Does the Stability Gauge Change Sign?"
tags: [rcs, paper, control-theory, stability, empirical]
aliases: [P1, RCS Stability Paper]
created: "2026-04-23"
updated: "2026-12-27"
status: drafting
linear: BRO-698
target_venue: "CDC/L4DC"
related:
  - "[[RCS Index]]"
  - "[[p0-foundations/README]]"
---

# When Does the Stability Gauge Change Sign?

**A Controlled Replay in Life Agent OS**

[Article PDF](main.pdf) · [IEEE PDF](main-ieee.pdf) · [EPUB](main.epub) · [Protocol](PROTOCOL.md) · [Lean](../../lean/RCS/Measurement.lean)

The Life L1 estimator remembers the largest gap since it was created.
With the default 30-second hold, two four-event histories with the same
duration, final gap and workload give opposite signs.

| Successive gaps (ms) | Maximum (ms) | Final reading |
|---|---:|---:|
| 500, 600, 100 | 600 | 0.173984 |
| 1000, 100, 100 | 1000 | −0.026016 |

We ran [the Rust estimator](https://github.com/broomva/life/blob/45418888a64c51615c318c30f1ce8c2ad739a960/crates/autonomic/autonomic-core/src/rcs_budget.rs)
on these histories and 10,809 controlled inputs. The [compressed CSV](experiment/measurements.csv.gz)
contains the outputs. The [sign rule](sections/measurement.tex) covers all
nonnegative integer gaps on the nine activity profiles. A maximum of at
least 948 ms keeps the real-valued estimate negative for all subsequent
normalized activity at the same hold. A new estimator starts a new maximum.

![Three Rust response curves. At high, midpoint and zero activity the first negative samples occur at 898, 923 and 948 ms.](experiment/gap-response.png)

The replay uses constructed states and timestamps. It does not measure
production incidence or validate Life's coupled dynamics. The [field
protocol](PROTOCOL.md#proposed-field-study) describes the additional
observations needed to test [Paper 0](../p0-foundations/README.md).

## Reproduce

From the RCS root, with Python 3.11+, elan, Tectonic and Pandoc 3 installed, run

```sh
make test-p1
make lean-cache
make test-lean
make build-p1 epub-p1
```

To execute the Rust implementation, use a Life repository containing the
[pinned commit](https://github.com/broomva/life/commit/45418888a64c51615c318c30f1ce8c2ad739a960),
Rust 1.99.0 and `protoc`. The command works in a temporary archive and leaves
the Life checkout untouched.

```sh
make replay-p1 LIFE_REPO=/path/to/life
```

See the [replay procedure](PROTOCOL.md#controlled-replay) for the complete
input design, checks, figure generation and limits on interpretation.
