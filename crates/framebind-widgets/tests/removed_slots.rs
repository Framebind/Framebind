//! The element tree, the layout tree and the reactive graph keep the slot of what they remove for
//! the next one. No slot may hold a text: texts are in heap blocks of their own, where the wipe of a
//! secret and the wiping allocator reach them. The layout tree holds sizes and the element tree
//! lengths, which both tell how long a text was, so they overwrite them.
//!
//! Counts blocks freed with a marker in them, through a global allocator, so this is a test binary
//! of its own.

use framebind_core::{Align, Dimension, EditBuffer, LayoutStyle, Signal, View, signal};
use framebind_layout::{LayoutTree, Measure, NodeId};
use framebind_test::TestApp;
use framebind_test::free_spy::{FreeSpy, watch};
use framebind_widgets::{column, secret_field, show_when, text, text_field};

#[global_allocator]
static SPY: FreeSpy = FreeSpy;

/// A `'static` literal, so every heap copy is the app's.
const MARKER: &str = "marker-4242";

/// The four bytes of [`WIDTH`].
const WIDTH_MARKER: &str = "abcD";
/// 909.5 dp.
const WIDTH: f32 = f32::from_le_bytes(*b"abcD");

/// The bytes of [`LENGTH`] as a string keeps it.
const LENGTH_MARKER: &str = "AA\0\0\0\0\0\0";
const LENGTH: usize = usize::from_le_bytes(*b"AA\0\0\0\0\0\0");

/// Builds what `make` makes, removes it if `removes`, and drops the app. Returns how many of the
/// blocks the app still had then, all its slots among them, hold `marker`.
fn blocks_left<V: View + 'static>(
    marker: &'static str,
    removes: bool,
    make: impl Fn() -> V + 'static,
) -> u32 {
    let mut shown: Option<Signal<bool>> = None;
    let mut app = TestApp::new(|| {
        let on = *shown.insert(signal(true));
        column((show_when(move || on.get(), make),))
    });
    let on = shown.expect("built");
    app.settle();
    if removes {
        let before = app.counts();
        app.update(|| on.set(false));
        app.settle();
        let after = app.counts();
        assert!(after.live_elements < before.live_elements);
        assert!(after.layout_nodes < before.layout_nodes);
        assert!(after.live_reactive_nodes < before.live_reactive_nodes);
    }
    watch(marker, || drop(app)).1
}

#[test]
fn a_removed_secret_is_in_no_slot() {
    let left = blocks_left(MARKER, true, || {
        let buffer = signal(EditBuffer::new(MARKER));
        column((secret_field(buffer), text(MARKER).sensitive()))
    });
    assert_eq!(left, 0, "a slot or another kept block still held the text");
}

#[test]
fn a_removed_text_is_in_no_slot() {
    let plain = || {
        let buffer = signal(EditBuffer::new(MARKER));
        column((text_field(buffer), text(MARKER)))
    };
    assert_eq!(blocks_left(MARKER, true, plain), 0);
    let kept = blocks_left(MARKER, false, plain);
    assert!(kept > 0, "the control: it is found");
}

/// Without optimisation the slot's `None` is a copy of a whole element from the stack, with whatever
/// bytes the stack held.
#[test]
#[cfg_attr(
    debug_assertions,
    ignore = "needs an optimised build; run with --release"
)]
fn the_length_of_a_removed_text_is_in_no_element_slot() {
    let long = || text("x".repeat(LENGTH)).sensitive();
    assert_eq!(blocks_left(LENGTH_MARKER, true, long), 0);
    let kept = blocks_left(LENGTH_MARKER, false, long);
    assert!(kept > 0, "the control: it is found");
}

/// A text that is as wide as [`WIDTH`].
struct WideText;

impl Measure for WideText {
    fn measure(&mut self, _: NodeId, _: Option<f32>, _: Option<f32>) -> (f32, f32) {
        (WIDTH, 10.0)
    }
}

/// The page is wider than the text and does not stretch it, so the text's box has [`WIDTH`] too.
///
/// Fails without the overwrite only in an optimised build (`--release`). Without optimisation the
/// node's move out of the slot overwrites it by itself.
#[test]
fn the_size_of_a_removed_text_is_in_no_layout_slot() {
    let left = |removes: bool| {
        let mut tree = LayoutTree::new();
        let page = LayoutStyle {
            width: Dimension::Dp(2_000.0),
            height: Dimension::Dp(100.0),
            align_items: Align::Start,
            ..LayoutStyle::default()
        };
        let page = tree.new_node(page, false);
        let leaf = tree.new_node(LayoutStyle::default(), true);
        tree.set_children(page, &[leaf]);
        tree.compute(page, (2_000.0, 100.0), &mut WideText);
        assert_eq!(tree.frame(leaf).w, WIDTH);
        if removes {
            tree.remove(leaf);
        }
        watch(WIDTH_MARKER, || drop(tree)).1
    };
    assert_eq!(left(true), 0);
    assert!(left(false) > 0, "the control: it is found");
}
