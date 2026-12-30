//! The page behind `Open`: three paragraphs, six times.

use rune::{El, ScrollSpec, col, text};
use rune_kit::Kit;

use crate::theme::{SPACE_L, SPACE_M};

pub const PARAGRAPHS: [&str; 3] = [
    "The first paragraph of the fixture page holds plain sentences of ordinary length. They \
     wrap at the edge of the column and break only between words, as body text does.",
    "A second paragraph follows with different words, so the atlas holds more than one set of \
     shapes: numbers such as 1234567890, punctuation, and a few longer words like \
     configuration and measurement.",
    "The third paragraph is short.",
];
pub const REPEATS: usize = 6;

pub fn text_page(k: &Kit) -> El {
    let paragraphs = (0..REPEATS)
        .flat_map(|_| PARAGRAPHS)
        .map(|words| text(words).font(k.ty.body).color(k.c.text_base).wrap().w_full());
    let article = col().w_full().padding(SPACE_L).gap(SPACE_M).children(paragraphs);
    col()
        .key("text-scroll")
        .w_full()
        .grow(1.0)
        .min_h(0.0)
        .scroll(ScrollSpec { stick_bottom: false })
        .child(article)
}
