//! An engine kept across predictions against fresh ones: whatever it
//! replayed before, its output is that of a replay from a fresh state, and
//! an input that only adds answers costs just the added ones.
//!
//! Needs RWKV_WEIGHTS, the weights.bin of tools/build-rwkv-artifact.

mod fixtures;

use std::sync::OnceLock;
use std::thread;

use rwkv_engine::seer;
use rwkv_engine::Engine;
use serde_json::json;
use serde_json::Value;

const MINUTE: i64 = 60_000;

fn fresh() -> seer::Replay {
    seer::Replay::new(Engine::load(fixtures::weights_bytes()).expect("load weights"))
}

/// The fixture revlog's events, in answer order.
fn events() -> &'static [Value] {
    #[derive(serde::Deserialize)]
    struct Revlog {
        events: Vec<Value>,
    }
    static EVENTS: OnceLock<Vec<Value>> = OnceLock::new();
    EVENTS.get_or_init(|| {
        serde_json::from_str::<Revlog>(include_str!("fixtures/revlog.json"))
            .expect("revlog json")
            .events
    })
}

/// Engine input: `events`, queried `after` ms past the newest answer.
fn input_at(events: &[Value], after: i64) -> Vec<u8> {
    let newest = events
        .iter()
        .map(|event| event["answered_at"].as_i64().expect("answered_at"))
        .max()
        .expect("an answer");
    #[derive(serde::Serialize)]
    struct Input<'a> {
        events: &'a [Value],
        now_ms: i64,
    }
    serde_json::to_vec(&Input {
        events,
        now_ms: newest + after,
    })
    .expect("json")
}

fn input(events: &[Value]) -> Vec<u8> {
    input_at(events, MINUTE)
}

/// The engine output for `input`, as text.
fn scores(replay: &mut seer::Replay, input: &[u8]) -> String {
    String::from_utf8(replay.predict(input).expect("predict")).expect("utf-8")
}

fn planned_answers(input: &[u8]) -> Vec<rwkv_engine::ReviewInput> {
    let input: seer::Input = serde_json::from_slice(input).expect("input");
    seer::plan(&input).expect("plan").answers
}

/// How many answers `replay` adds to reach the replay of `input`; it adds
/// them.
fn needs(replay: &mut seer::Replay, input: &[u8]) -> usize {
    replay.replay(planned_answers(input))
}

#[test]
fn an_engine_fed_review_after_review_predicts_what_a_fresh_one_does() {
    let events = events();
    let inputs = [200, 201, 202, 230, events.len()].map(|n| (n, input(&events[..n])));
    thread::scope(|scope| {
        let references = inputs
            .each_ref()
            .map(|(_, input)| scope.spawn(move || scores(&mut fresh(), input)));
        let mut kept = fresh();
        let actual = inputs
            .each_ref()
            .map(|(n, input)| (*n, scores(&mut kept, input)));
        for ((n, actual), reference) in actual.into_iter().zip(references) {
            assert_eq!(actual, reference.join().unwrap(), "{n} answers");
        }
    });
}

#[test]
fn a_fresh_replay_needs_every_planned_answer() {
    let input = input(&events()[..5]);
    assert_eq!(needs(&mut fresh(), &input), planned_answers(&input).len());
}

#[test]
fn a_new_answer_replays_only_itself() {
    let events = events();
    let mut kept = fresh();
    scores(&mut kept, &input(&events[..200]));
    assert_eq!(needs(&mut kept, &input(&events[..201])), 1);
    scores(&mut kept, &input(&events[..230]));
    assert_eq!(needs(&mut kept, &input(events)), events.len() - 230);
}

#[test]
fn a_later_query_with_no_new_answer_replays_none() {
    let events = events();
    let later = input_at(events, 15 * MINUTE);
    let mut kept = fresh();
    let first = scores(&mut kept, &input(events));
    assert_eq!(scores(&mut kept, &input(events)), first);
    assert_eq!(scores(&mut kept, &later), scores(&mut fresh(), &later));
    assert_eq!(needs(&mut kept, &later), 0);
}

fn assert_replays_from_a_fresh_state(before: &[Value], after: &[Value]) {
    let before = input(before);
    let after = input(after);
    let actual = {
        let mut kept = fresh();
        scores(&mut kept, &before);
        scores(&mut kept, &after)
    };
    assert_eq!(actual, scores(&mut fresh(), &after));

    let mut kept = fresh();
    scores(&mut kept, &before);
    let answers = planned_answers(&after);
    let planned_len = answers.len();
    assert_eq!(kept.replay(answers), planned_len);
}

#[test]
fn deleting_a_card_replays_from_a_fresh_state() {
    let events = events();
    let card = |event: &Value| ["owner", "stack", "item"].map(|key| event[key].clone());
    let deleted: Vec<Value> = events
        .iter()
        .filter(|event| card(event) != card(&events[0]))
        .cloned()
        .collect();
    assert_replays_from_a_fresh_state(events, &deleted);
}

#[test]
fn inserting_an_earlier_answer_replays_from_a_fresh_state() {
    let events = events();
    let gap = [&events[..100], &events[101..]].concat();
    assert_replays_from_a_fresh_state(&gap, events);
}

#[test]
fn regrading_an_earlier_answer_replays_from_a_fresh_state() {
    let events = events();
    let mut regraded = events.to_vec();
    regraded[5]["grade"] = json!(match events[5]["grade"].as_str() {
        Some("easy") => "hard",
        _ => "easy",
    });
    assert_replays_from_a_fresh_state(events, &regraded);
}

#[test]
fn fewer_answers_than_held_replay_from_a_fresh_state() {
    let events = events();
    assert_replays_from_a_fresh_state(events, &events[..events.len() - 5]);
}

#[test]
fn a_rejected_input_leaves_the_last_replay() {
    let events = events();
    let n = events.len() - 1;
    let mut kept = fresh();
    scores(&mut kept, &input(&events[..n]));
    // a second learning start for a card, which `plan` rejects
    let at = events[n - 1]["answered_at"].as_i64().expect("answered_at") + MINUTE;
    let mut restart = events[0].clone();
    restart["id"] = json!(10_000);
    restart["kind"] = json!("learn");
    restart["shown_at"] = json!(at - 5_000);
    restart["answered_at"] = json!(at);
    let rejected = [&events[..n], std::slice::from_ref(&restart)].concat();
    assert!(kept.predict(&input(&rejected)).is_err());
    let resumed = input(events);
    assert_eq!(needs(&mut kept, &resumed), 1);
    assert_eq!(
        scores(&mut kept, &resumed),
        scores(&mut fresh(), &resumed),
        "a rejected restart must not change recall after the next valid answer"
    );
}

#[test]
fn prediction_rejects_nonfinite_recall_instead_of_emitting_null() {
    let mut weights = fixtures::weights_bytes().to_vec();
    // The int8 projection has four row scales followed by 128 codes per row.
    // All weights are finite, but summing the first logit overflows.
    let name = b"p_linear.weight";
    let start = weights.windows(name.len()).position(|w| w == name).unwrap();
    let scales = start + name.len() + 2 + 2 * 4; // encoding, rank, dimensions
    weights[scales..scales + 4].copy_from_slice(&f32::MAX.to_le_bytes());
    let codes = scales + 4 * 4;
    weights[codes..codes + 128].fill(1);
    let mut replay = seer::Replay::new(Engine::load(&weights).expect("finite weights"));
    if let Ok(output) = replay.predict(&input(&events()[..1])) {
        panic!("invalid prediction: {}", String::from_utf8_lossy(&output));
    }
}
