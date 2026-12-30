use super::*;

fn key(n: usize) -> SizeKey {
    [n as u32, 0, 0, 0]
}

fn size(n: usize) -> (f32, f32) {
    (n as f32, n as f32 + 0.5)
}

#[test]
fn every_size_is_found_by_its_query() {
    let mut sizes = Sizes::default();
    for n in 0..MAX_CACHED_SIZES {
        assert_eq!(sizes.get_mut(&key(n)), None);
        sizes.push(key(n), size(n));
        for known in 0..=n {
            assert_eq!(sizes.get_mut(&key(known)), Some(&mut size(known)));
        }
    }
    assert_eq!(sizes.len(), MAX_CACHED_SIZES);
}

#[test]
fn the_oldest_goes_when_the_cache_is_full() {
    let mut sizes = Sizes::default();
    for n in 0..3 * MAX_CACHED_SIZES {
        sizes.push(key(n), size(n));
        let first = (n + 1).saturating_sub(MAX_CACHED_SIZES);
        assert_eq!(sizes.len(), n + 1 - first);
        assert_eq!(sizes.get_mut(&key(first)), Some(&mut size(first)));
        if first > 0 {
            assert_eq!(sizes.get_mut(&key(first - 1)), None);
        }
    }
}

#[test]
fn a_cleared_cache_finds_nothing() {
    let mut sizes = Sizes::default();
    for n in 0..5 {
        sizes.push(key(n), size(n));
    }
    sizes.clear();
    assert_eq!(sizes.len(), 0);
    assert_eq!(sizes.inline, [Entry::default(); INLINE], "nor keeps them");
    for n in 0..5 {
        assert_eq!(sizes.get_mut(&key(n)), None);
    }
    sizes.push(key(3), size(4));
    assert_eq!(sizes.get_mut(&key(3)), Some(&mut size(4)));
}

/// A leaf and a plain box are asked for one or two sizes, so they need no heap block.
#[test]
fn two_sizes_need_no_heap_block() {
    let mut sizes = Sizes::default();
    sizes.push(key(0), size(0));
    sizes.push(key(1), size(1));
    assert_eq!(sizes.more.capacity(), 0);
}
