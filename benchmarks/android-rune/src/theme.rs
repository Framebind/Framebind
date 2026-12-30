//! The Flutter twin's colours, spaces and type (`lib/theme.dart`) as a kit.

use rune::{Color, TextStyle};
use rune_kit::{ButtonMetrics, BySize, Kit};

pub const SPACE_S: f32 = 8.0;
pub const SPACE_M: f32 = 12.0;
pub const SPACE_L: f32 = 16.0;
pub const RADIUS_M: f32 = 12.0;
pub const RADIUS_L: f32 = 16.0;
pub const BUTTON_MIN_WIDTH: f32 = 64.0;
const BUTTON_HEIGHT: f32 = 48.0;

fn style(size: f32, line: f32, weight: f32) -> TextStyle {
    TextStyle::new(size, weight).lh(line)
}

pub fn headline() -> TextStyle {
    style(16.0, 22.0, 600.0)
}

pub fn kit(dark: bool) -> Kit {
    let pick = |light: u32, dark_colour: u32| Color::srgb(if dark { dark_colour } else { light });
    let mut k = Kit::neutral(dark);
    k.c.page = pick(0xfafafa, 0x09090b);
    k.c.surface_raised = pick(0xffffff, 0x18181b);
    k.c.text_base = pick(0x18181b, 0xfafafa);
    k.c.text_muted = pick(0x71717a, 0xa1a1aa);
    k.c.text_accent = pick(0x4f46e5, 0x818cf8);
    k.c.bg_button_neutral = pick(0xffffff, 0x27272a);
    k.c.border_base = pick(0xe4e4e7, 0x27272a);
    k.c.border_strong = pick(0xd4d4d8, 0x3f3f46);
    k.ty.body = style(16.0, 24.0, 400.0);
    k.ty.ui_medium = style(15.0, 20.0, 500.0);
    let button =
        ButtonMetrics { height: BUTTON_HEIGHT, padding_x: SPACE_L, radius: RADIUS_M, icon: 16.0 };
    k.metrics.button = Some(BySize {
        mini: button,
        small: button,
        regular: button,
        large: button,
        extra_large: button,
    });
    k
}
