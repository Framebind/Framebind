//! The content sizes a node caches.

use crate::flex::MAX_CACHED_SIZES;
use crate::tree::SizeKey;

type Entry = (SizeKey, (f32, f32));

/// How many sizes a node holds in itself. Nearly every node is asked for one or two.
const INLINE: usize = 2;

/// A node's cached content sizes by query, at most [`MAX_CACHED_SIZES`]. The oldest goes first.
#[derive(Default)]
pub(crate) struct Sizes {
    /// The first `inline_len` of them are in use.
    inline: [Entry; INLINE],
    inline_len: u8,
    /// Later entries, once `inline` is full.
    more: Vec<Entry>,
}

impl Sizes {
    /// Overwrites the sizes too, since they tell how long a text was.
    pub fn clear(&mut self) {
        self.inline = Default::default();
        self.inline_len = 0;
        self.more.fill(Entry::default());
        self.more.clear();
    }

    fn inline(&mut self) -> &mut [Entry] {
        &mut self.inline[..usize::from(self.inline_len)]
    }

    /// The size cached for `key`. A side may be NaN, see `flex::intrinsic`.
    pub fn get_mut(&mut self, key: &SizeKey) -> Option<&mut (f32, f32)> {
        let more_at = self.more.iter().position(|(k, _)| k == key);
        match more_at {
            Some(at) => Some(&mut self.more[at].1),
            None => self
                .inline()
                .iter_mut()
                .find(|(k, _)| k == key)
                .map(|(_, size)| size),
        }
    }

    /// Adds the size of a `key` that is not in the cache.
    pub fn push(&mut self, key: SizeKey, size: (f32, f32)) {
        let used = usize::from(self.inline_len);
        if let Some(free) = self.inline.get_mut(used) {
            *free = (key, size);
            self.inline_len += 1;
            return;
        }
        if INLINE + self.more.len() >= MAX_CACHED_SIZES {
            self.inline.rotate_left(1);
            self.inline[INLINE - 1] = self.more.remove(0);
        }
        self.more.push((key, size));
    }

    #[cfg(test)]
    pub fn len(&self) -> usize {
        usize::from(self.inline_len) + self.more.len()
    }
}

#[cfg(test)]
mod tests;
