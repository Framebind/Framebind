//! The storage of an arena's slots, in blocks. A `Vec` that doubles copies all its slots as it grows
//! and can hold twice the room it needs, which is megabytes for a list of a thousand rows.

/// The bytes of a block: one page of an Apple device, four of most others. A block that does not
/// fill its pages wastes the rest in every block: up to an eighth of the list for slots of up to
/// 2 KiB, up to half of it for larger ones.
const BLOCK_BYTES: usize = 16 * 1024;

/// A list that only grows, and never moves what it holds. Every block but the last is full.
///
/// A `T` without a size does not compile, since no number of them fills a block.
pub struct Blocks<T>(Vec<Vec<T>>);

impl<T> std::fmt::Debug for Blocks<T> {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "Blocks({})", self.len())
    }
}

impl<T> Default for Blocks<T> {
    fn default() -> Self {
        Blocks(Vec::new())
    }
}

impl<T> Blocks<T> {
    /// The slots of one block.
    pub(crate) const PER_BLOCK: usize = {
        let fit = BLOCK_BYTES / size_of::<T>();
        if fit == 0 { 1 } else { fit }
    };

    /// The number of values.
    pub fn len(&self) -> usize {
        self.0
            .last()
            .map_or(0, |last| (self.0.len() - 1) * Self::PER_BLOCK + last.len())
    }

    /// Whether it holds no value.
    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
    }

    /// The value at `index`.
    pub fn get(&self, index: usize) -> Option<&T> {
        self.0
            .get(index / Self::PER_BLOCK)?
            .get(index % Self::PER_BLOCK)
    }

    /// The value at `index`, to change.
    pub fn get_mut(&mut self, index: usize) -> Option<&mut T> {
        self.0
            .get_mut(index / Self::PER_BLOCK)?
            .get_mut(index % Self::PER_BLOCK)
    }

    /// Appends `value`.
    pub fn push(&mut self, value: T) {
        match self.0.last_mut() {
            Some(last) if last.len() < Self::PER_BLOCK => last.push(value),
            _ => {
                let mut block = Vec::with_capacity(Self::PER_BLOCK);
                block.push(value);
                self.0.push(block);
            }
        }
    }

    /// The values in order.
    pub fn iter(&self) -> impl Iterator<Item = &T> {
        self.0.iter().flatten()
    }

    /// The values in order, to change.
    pub fn iter_mut(&mut self) -> impl Iterator<Item = &mut T> {
        self.0.iter_mut().flatten()
    }
}

#[cfg(test)]
mod tests;
