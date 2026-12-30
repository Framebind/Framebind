use rune::rune_json::Value;
use rune::{Env, Key, KeyEvent, Mods, Runtime, TouchPhase};

use super::*;

const SIZE: (f32, f32) = (412.0, 915.0);

/// The app after `runetwin://<screen>` has arrived, laid out and at rest.
fn started(screen: Screen) -> Runtime<Twin> {
    let mut rt = app().headless_runtime(SIZE, Env::new(false, 2.625));
    rt.set_touch_controls(true);
    rt.state.screen = screen;
    rest(&mut rt);
    rt
}

fn rest(rt: &mut Runtime<Twin>) {
    rt.frame(1.0 / 60.0);
    for _ in 0..120 {
        rt.frame(1.0 / 60.0);
    }
}

fn names(node: &Value, found: &mut Vec<String>) {
    for field in ["label", "value", "text", "name"] {
        if let Some(words) = node[field].as_str() {
            found.push(words.to_owned());
        }
    }
    for child in node["children"].as_array().into_iter().flatten() {
        names(child, found);
    }
}

fn spoken(rt: &Runtime<Twin>) -> Vec<String> {
    let mut found = Vec::new();
    names(&rt.accessibility_json(), &mut found);
    found
}

fn tap_open(rt: &mut Runtime<Twin>) {
    let button = rt
        .elements()
        .into_iter()
        .find(|e| e.key.as_deref().is_some_and(|key| key.ends_with("open")))
        .expect("a button")
        .rect;
    let (x, y) = (button[0] + button[2] / 2.0, button[1] + button[3] / 2.0);
    rt.touch(1, TouchPhase::Started, x, y, 0.0);
    rt.touch(1, TouchPhase::Ended, x, y, 0.05);
    rest(rt);
}

#[test]
fn every_card_title_and_button_is_a_node_of_its_own() {
    let rt = started(Screen::Feed);
    let spoken = spoken(&rt);
    for number in 1..=feed::CARDS {
        assert!(spoken.contains(&format!("Card {number}")), "Card {number} in {spoken:?}");
    }
    assert_eq!(spoken.iter().filter(|name| *name == "Open").count(), feed::CARDS);
}

#[test]
fn open_does_nothing_on_the_feed() {
    let mut rt = started(Screen::Feed);
    tap_open(&mut rt);
    assert_eq!(*rt.state.pages.top(), Page::Cards);
}

#[test]
fn open_pushes_the_text_page_and_back_returns() {
    let mut rt = started(Screen::Transition);
    tap_open(&mut rt);
    assert_eq!(*rt.state.pages.top(), Page::Text);
    let shown = spoken(&rt);
    assert!(!shown.contains(&"Card 1".to_owned()));
    let first = shown.iter().filter(|name| *name == text_page::PARAGRAPHS[0]).count();
    assert_eq!(first, text_page::REPEATS);

    rt.key(KeyEvent { key: Key::Escape, mods: Mods::default() });
    rest(&mut rt);
    assert_eq!(*rt.state.pages.top(), Page::Cards);
    assert!(spoken(&rt).contains(&"Card 1".to_owned()));
    assert!(rt.state.pages.phase().is_idle(), "the text page is still drawn beside the cards");
}

#[test]
fn only_the_two_known_links_change_the_screen() {
    let mut rt = started(Screen::Feed);
    let mut tx = Tx::default();
    rt.state.open_link("runetwin://transition", &mut tx);
    assert_eq!(rt.state.screen, Screen::Transition);
    rt.state.open_link("runetwin://other", &mut tx);
    assert_eq!(rt.state.screen, Screen::Transition);
    rt.state.open_link("runetwin://feed", &mut tx);
    assert_eq!(rt.state.screen, Screen::Feed);
}

#[test]
fn the_app_asks_for_no_frame_at_rest() {
    let mut rt = started(Screen::Transition);
    assert!(!rt.frame(1.0 / 60.0), "the list is still moving");
    tap_open(&mut rt);
    assert!(!rt.frame(1.0 / 60.0), "the text page is still moving");
}

#[test]
fn the_command_line_chooses_the_first_screen() {
    let first = |words: &[&str]| first_screen(words.iter().map(|word| (*word).to_owned()));
    assert_eq!(first(&["app"]), Screen::Feed);
    assert_eq!(first(&["app", "--open", "feed"]), Screen::Feed);
    assert_eq!(first(&["app", "--open", "transition"]), Screen::Transition);
}
