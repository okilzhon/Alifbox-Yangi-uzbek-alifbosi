//! Convert one complete preedit token. Zero bytes means keep the original.
use alifbox_core::{Profile::*, convert};

fn replacement(input: &[u8]) -> Option<String> {
    let word = std::str::from_utf8(input).ok()?;
    if word.is_empty()
        || word
            .chars()
            .any(|c| c.is_control() || c.is_whitespace() || c.is_numeric() || c == '\u{fffc}')
    {
        return None;
    }
    let result = convert(word, Latin1995, Latin2026, &[]).ok()?;
    (result.text != word && result.warnings.is_empty()).then_some(result.text)
}

/// # Safety
/// Provide disjoint buffers for len readable and capacity writable bytes.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn alifbox_linux_convert(
    input: *const u8,
    len: usize,
    out: *mut u8,
    capacity: usize,
) -> usize {
    if input.is_null() || out.is_null() || !(1..=256).contains(&len) {
        return 0;
    }
    // SAFETY: input is non-null and the caller guarantees len (checked 1..=256) readable bytes.
    let bytes = unsafe { std::slice::from_raw_parts(input, len) };
    let Ok(Some(value)) = std::panic::catch_unwind(|| replacement(bytes)) else {
        return 0;
    };
    if value.len() > capacity {
        return 0;
    }
    // SAFETY: out is non-null, value.len() <= capacity and the caller owns capacity writable bytes.
    unsafe {
        std::ptr::copy_nonoverlapping(value.as_ptr(), out, value.len());
    }
    value.len()
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn words() {
        for (s, t) in [
            ("choy", "çoy"),
            ("shahar", "şahar"),
            ("O‘zbekiston", "Özbekiston"),
            ("G'isht", "Ğişt"),
            ("CHIROYLI!", "ÇIROYLI!"),
        ] {
            assert_eq!(replacement(s.as_bytes()).as_deref(), Some(t));
        }
    }
    #[test]
    fn protected() {
        for s in [
            "",
            "a sh",
            "sH",
            "shahaр",
            "sh123",
            "@shahar",
            "sh@ch.uz",
            "https://sh.uz/ch",
            "s\u{200b}h",
        ] {
            assert_eq!(replacement(s.as_bytes()), None, "{s}");
        }
        assert_eq!(replacement(&[0xff]), None);
    }
    #[test]
    fn bounds() {
        let mut out = [0; 4];
        unsafe {
            assert_eq!(
                alifbox_linux_convert(b"choy".as_ptr(), 4, out.as_mut_ptr(), 3),
                0
            );
            assert_eq!(
                alifbox_linux_convert([97; 257].as_ptr(), 257, out.as_mut_ptr(), 4),
                0
            );
            assert_eq!(
                alifbox_linux_convert(b"choy".as_ptr(), 4, out.as_mut_ptr(), 4),
                4
            );
        }
        assert_eq!(&out, "çoy".as_bytes());
    }
}
