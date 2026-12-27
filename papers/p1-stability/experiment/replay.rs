// Compile as an example of the pinned Life autonomic-core crate.
// Every row starts with an independent estimator. No daemon or wall clock.
use autonomic_core::gating::HomeostaticState;
use autonomic_core::rcs_budget::MarginEstimator;

fn measure(i: u32, j: u32, gaps: &[u64]) {
    let mut state = HomeostaticState::for_agent("p1-replay");
    assert_eq!(state.last_event_ms, 0);
    assert_eq!(state.economic.mode_gate.min_hold_ms, 30_000);
    assert_eq!(state.cognitive.tool_density, 0.0);
    assert_eq!(state.cognitive.compaction_count, 0);
    let mut estimator = MarginEstimator::for_l1(state.clone());
    state.cognitive.context_pressure = i as f32 / 2.0;
    state.cognitive.memory_commit_count = 10 * j;
    state.last_event_ms = 1000;
    estimator.observe(&state);
    for gap in gaps {
        state.last_event_ms += gap;
        estimator.observe(&state);
    }
    let b = estimator.estimate();
    let history = gaps
        .iter()
        .map(u64::to_string)
        .collect::<Vec<_>>()
        .join("+");
    println!(
        "{i},{j},{history},{},{},{},{},{},{},{}",
        estimator.event_count(),
        estimator.window_ms(),
        b.rho,
        b.eta,
        b.tau_bar,
        b.tau_a,
        b.margin()
    );
}

fn main() {
    println!("i,j,gaps_ms,events,window_ms,rho,eta,tau_bar,tau_a,margin");
    for i in 0..=2 {
        for j in 0..=2 {
            for gap in 0..=1200 {
                measure(i, j, &[gap]);
            }
        }
    }
    measure(0, 0, &[500, 600, 100]);
    measure(0, 0, &[1000, 100, 100]);
}
