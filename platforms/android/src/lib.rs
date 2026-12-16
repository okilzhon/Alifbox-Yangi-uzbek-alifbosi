//! Android IME adapter. Only the current composition is passed across JNI.
use alifbox_core::{Profile::*, convert};

fn replacement(input: &[u16]) -> Option<Vec<u16>> {
    let word = String::from_utf16(input).ok()?;
    if word.is_empty()
        || word
            .chars()
            .any(|c| c.is_control() || c.is_whitespace() || c.is_numeric() || c == '\u{fffc}')
    {
        return None;
    }
    let result = convert(&word, Latin1995, Latin2026, &[]).ok()?;
    (result.text != word && result.warnings.is_empty())
        .then(|| result.text.encode_utf16().collect())
}

/// Returns zero to keep the original word.
///
/// # Safety
/// Pass disjoint buffers with len readable and capacity writable UTF-16 units.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn alifbox_android_word(
    input: *const u16,
    len: usize,
    out: *mut u16,
    capacity: usize,
) -> usize {
    if input.is_null() || out.is_null() || !(1..=256).contains(&len) {
        return 0;
    }
    // SAFETY: the JNI bridge owns both arrays for this synchronous call.
    let units = unsafe { std::slice::from_raw_parts(input, len) };
    let Ok(Some(value)) = std::panic::catch_unwind(|| replacement(units)) else {
        return 0;
    };
    if value.len() > capacity {
        return 0;
    }
    unsafe {
        std::ptr::copy_nonoverlapping(value.as_ptr(), out, value.len());
    }
    value.len()
}

#[cfg(test)]
mod tests {
    use super::*;
    fn run(s: &str) -> String {
        let src: Vec<_> = s.encode_utf16().collect();
        let mut dest = [0; 512];
        let n =
            unsafe { alifbox_android_word(src.as_ptr(), src.len(), dest.as_mut_ptr(), dest.len()) };
        if n == 0 {
            s.to_string()
        } else {
            String::from_utf16(&dest[..n]).unwrap()
        }
    }
    #[test]
    fn words() {
        for (s, t) in [
            ("choy", "çoy"),
            ("shahar", "şahar"),
            ("G'isht", "Ğişt"),
            ("O‘zbekiston", "Özbekiston"),
            ("🙂sh", "🙂ş"),
            ("CHIROYLI!", "ÇIROYLI!"),
        ] {
            assert_eq!(run(s), t);
        }
    }
    #[test]
    fn unchanged() {
        for s in [
            "",
            "sH",
            "shahaр",
            "sh123",
            "@shahar",
            "sh@ch.uz",
            "https://sh.uz/ch",
            "s\u{200b}h",
            "a sh",
        ] {
            assert_eq!(run(s), s);
        }
        assert_eq!(replacement(&[0xd800, 115, 104]), None);
        assert_eq!(run(&"sh".repeat(129)), "sh".repeat(129));
    }
    #[test]
    fn short_output() {
        let mut dest = [0; 1];
        assert_eq!(
            unsafe { alifbox_android_word([99, 104, 111, 121].as_ptr(), 4, dest.as_mut_ptr(), 1) },
            0
        );
        assert_eq!(dest, [0]);
    }
}
