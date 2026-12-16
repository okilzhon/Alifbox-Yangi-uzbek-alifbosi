//! Bounded UTF-16 adapter for the Windows TSF service.
//! There is no keyboard history or cross-document state.
use alifbox_core::{Profile::*, convert};

const LIMIT: usize = 256;

fn proposal(before: &[u16], after: Option<u16>, truncated: bool) -> Option<(usize, Vec<u16>)> {
    let whitespace = |u: u16| char::from_u32(u.into()).is_some_and(char::is_whitespace);
    if after.is_some_and(|u| !whitespace(u)) {
        return None;
    }
    let boundary = before.iter().rposition(|&u| whitespace(u));
    if truncated && boundary.is_none() {
        return None;
    }
    let start = boundary.map_or(0, |i| i + 1);
    let token = &before[start..];
    if token.is_empty() || token.len() > LIMIT {
        return None;
    }
    let word = String::from_utf16(token).ok()?;
    if word
        .chars()
        .any(|c| c.is_control() || c.is_numeric() || c == '\u{fffc}')
    {
        return None;
    }
    let output = convert(&word, Latin1995, Latin2026, &[]).ok()?;
    if output.text == word || !output.warnings.is_empty() {
        return None;
    }
    let mut replacement: Vec<u16> = output.text.encode_utf16().collect();
    replacement.push(32);
    Some((token.len(), replacement))
}

/// Returns replacement length including Space, or zero to delegate to the host.
///
/// # Safety
/// Input must reference len initialized UTF-16 units. The output must hold
/// capacity writable units. The three buffers must be valid and disjoint.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn alifbox_word(
    input: *const u16,
    len: usize,
    after: i32,
    truncated: bool,
    output: *mut u16,
    capacity: usize,
    remove: *mut usize,
) -> usize {
    if input.is_null()
        || output.is_null()
        || remove.is_null()
        || len == 0
        || len > LIMIT + 1
        || !(-1..=65535).contains(&after)
    {
        return 0;
    }
    // SAFETY: the TSF edit session owns these buffers throughout the call.
    let before = unsafe { std::slice::from_raw_parts(input, len) };
    let Ok(Some((count, replacement))) =
        std::panic::catch_unwind(|| proposal(before, u16::try_from(after).ok(), truncated))
    else {
        return 0;
    };
    if replacement.len() > capacity {
        return 0;
    }
    // SAFETY: checked size and the non-overlap contract above.
    unsafe {
        std::ptr::copy_nonoverlapping(replacement.as_ptr(), output, replacement.len());
        *remove = count;
    }
    replacement.len()
}

#[cfg(test)]
mod tests {
    use super::*;
    fn check(s: &str) -> Option<(usize, String)> {
        let before: Vec<_> = s.encode_utf16().collect();
        proposal(&before, None, false).map(|(n, v)| (n, String::from_utf16(&v).unwrap()))
    }
    #[test]
    fn converts_only_last_token() {
        for (s, n, t) in [
            ("🙂 shahar", 6, "şahar "),
            ("choy", 4, "çoy "),
            ("G'isht", 6, "Ğişt "),
            ("O‘zbekiston", 11, "Özbekiston "),
            ("🙂sh", 4, "🙂ş "),
            ("CHIROYLI!", 9, "ÇIROYLI! "),
        ] {
            assert_eq!(check(s), Some((n, t.into())));
        }
    }
    #[test]
    fn leaves_ambiguous_and_protected_tokens_alone() {
        for s in [
            "",
            "a ",
            "'tog'",
            "sH",
            "shahaр",
            "1234",
            "CH4",
            "@shahar",
            "sh@ch.uz",
            "https://sh.uz/ch",
            "sh\u{fffc}",
            "s\u{200b}h",
        ] {
            assert_eq!(check(s), None, "{s}");
        }
    }
    #[test]
    fn rejects_incomplete_and_malformed_tokens() {
        let units: Vec<_> = "choy".encode_utf16().collect();
        assert_eq!(proposal(&units, None, true), None);
        assert_eq!(proposal(&units, Some(97), false), None);
        assert!(proposal(&units, Some(32), false).is_some());
        assert_eq!(proposal(&[0xd800, 115, 104], None, false), None);
        assert_eq!(check(&"sh".repeat(129)), None);
    }
    #[test]
    fn checks_buffer_capacity() {
        let src = [115, 104];
        let mut out = [0u16; 2];
        let mut n = 0;
        // SAFETY: fixed disjoint stack storage matches the requested sizes.
        unsafe {
            assert_eq!(
                alifbox_word(src.as_ptr(), 2, -1, false, out.as_mut_ptr(), 1, &mut n),
                0
            );
            assert_eq!(n, 0);
            assert_eq!(
                alifbox_word(src.as_ptr(), 2, -1, false, out.as_mut_ptr(), 2, &mut n),
                2
            );
        }
        assert_eq!(out, [351, 32]);
        assert_eq!(n, 2);
    }
}
