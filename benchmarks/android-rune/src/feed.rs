//! The list of 12 cards.

use rune::{El, ScrollSpec, col, row, text};
use rune_kit::{Button, Kit};

use crate::Twin;
use crate::theme::{self, BUTTON_MIN_WIDTH, RADIUS_L, SPACE_L, SPACE_M, SPACE_S};

pub const CARDS: usize = 12;
pub const VIEWPORT: &str = "card-list";

const FIRST_LINE: &str = "A first line of fixed fixture text, long enough to wrap once.";
const SECOND_LINE: &str = "A second line, shorter.";

pub fn cards(k: &Kit) -> El {
    let list = col()
        .w_full()
        .padding(SPACE_L)
        .gap(SPACE_M)
        .children((1..=CARDS).map(|number| card(number, k)));
    col()
        .key(VIEWPORT)
        .w_full()
        .grow(1.0)
        .min_h(0.0)
        .scroll(ScrollSpec { stick_bottom: false })
        .child(list)
}

fn card(number: usize, k: &Kit) -> El {
    col()
        .key(format!("card-{number}"))
        .w_full()
        .padding(SPACE_L)
        .gap(SPACE_S)
        .radius(RADIUS_L)
        .fill(k.c.surface_raised)
        .border(1.0, k.c.border_base)
        .child(text(format!("Card {number}")).font(theme::headline()).color(k.c.text_base))
        .child(text(FIRST_LINE).font(k.ty.body).color(k.c.text_base).wrap().w_full())
        .child(text(SECOND_LINE).font(k.ty.body).color(k.c.text_muted).wrap().w_full())
        .child(row().child(open_button(k)))
}

/// The kit's button in the twins' tonal look: a fill, a thin line and no shadow.
fn open_button(k: &Kit) -> El {
    let (ink, line) = (k.c.text_accent, k.c.border_strong);
    Button::new("Open")
        .skin_with(move |skin| skin.ink(ink).shadows(Vec::new()).ring(Some((1.0, line))))
        .on_press(Twin::open_card)
        .build(k)
        .key("open")
        .min_w(BUTTON_MIN_WIDTH)
}
