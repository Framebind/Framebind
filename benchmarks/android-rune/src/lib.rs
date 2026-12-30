//! The Feed and Transition screens of the Flutter twin in Rune, with the components of rune-kit.

#![forbid(unsafe_code)]

mod feed;
#[cfg(test)]
mod tests;
mod text_page;
mod theme;

use rune::{App, AppSpec, Cx, El, Tx, col};
use rune_kit::{NavigationPage, NavigationStack, NavigationStackState};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Screen {
    Feed,
    Transition,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Page {
    Cards,
    Text,
}

struct Twin {
    screen: Screen,
    pages: NavigationStackState<Page>,
}

/// `--open transition` on the command line, which is how an iPhone test starts the app.
fn first_screen(arguments: impl Iterator<Item = String>) -> Screen {
    match arguments.skip_while(|word| word != "--open").nth(1).as_deref() {
        Some("transition") => Screen::Transition,
        _ => Screen::Feed,
    }
}

impl Twin {
    fn new() -> Self {
        Self { screen: first_screen(std::env::args()), pages: NavigationStackState::new(Page::Cards) }
    }

    /// `Open` on a card: only the transition screen has a page behind it.
    fn open_card(&mut self, tx: &mut Tx) {
        if self.screen == Screen::Transition {
            NavigationStack::push(&mut self.pages, Page::Text, tx);
        }
    }

    /// Without this the page that was left stays in the tree.
    fn end_page_change(&mut self, now: f64, _: &mut Tx) -> bool {
        self.pages.poll(now)
    }

    fn open_link(&mut self, url: &str, _: &mut Tx) {
        match url {
            "runetwin://feed" => self.screen = Screen::Feed,
            "runetwin://transition" => self.screen = Screen::Transition,
            _ => {}
        }
    }
}

fn view(twin: &Twin, cx: &mut Cx<Twin>) -> El {
    let kit = theme::kit(cx.system_dark());
    let [top, right, bottom, left] = cx.safe_area();
    let pages = NavigationStack::new("pages", &twin.pages)
        .reduced_motion(cx.is_reduced_motion())
        .page(|page| match page {
            Page::Cards => NavigationPage::new("cards", "Cards", feed::cards(&kit)).hide_bar(true),
            Page::Text => NavigationPage::new("text", "Text", text_page::text_page(&kit)).hide_bar(true),
        })
        .bind(|twin: &mut Twin| &mut twin.pages)
        .build(&kit);
    col()
        .w_full()
        .h_full()
        .pt(top)
        .pr(right)
        .pb(bottom)
        .pl(left)
        .fill(kit.c.page)
        .child(pages)
}

fn app() -> App<Twin> {
    let spec = AppSpec {
        families: ("system-ui", "ui-monospace"),
        poll: Some(Twin::end_page_change),
        ..AppSpec::new("Framebind Rune Twin", (412.0, 915.0), Twin::new, view)
    };
    App::new(spec).on_open_url(Twin::open_link)
}

pub fn start() {
    app().run();
}

rune::android_main!(start);
