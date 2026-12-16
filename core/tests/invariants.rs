use alifbox_core::{Error, Profile::*, RULES_VERSION, convert, indices};
use std::slice::from_ref;

#[test]
fn invalid_offsets_are_never_rounded() {
    let s = "🙂sh";
    assert_eq!(
        convert(s, Latin1995, Latin1995, &[]),
        Err(Error::UnsupportedPair)
    );
    for bad in [1..4, 0..3, 0..7, std::ops::Range { start: 5, end: 4 }] {
        assert_eq!(
            convert(s, Latin1995, Latin2026, from_ref(&bad)),
            Err(Error::InvalidRange)
        );
        assert_eq!(
            indices::to_utf16(s, from_ref(&bad)),
            Err(Error::InvalidRange)
        );
    }
    assert_eq!(
        indices::from_utf16(s, from_ref(&(1..2))),
        Err(Error::InvalidRange)
    );
    assert_eq!(
        indices::from_utf16(s, &[2..4, 0..2, 2..2]).unwrap(),
        [4..6, 0..4, 4..4]
    );
}
#[test]
fn protection_is_opaque() {
    let s = "sh ch sh sh";
    let result = convert(s, Latin1995, Latin2026, &[6..8, 3..7, 0..1, 9..9]).unwrap();
    assert_eq!(result.text, "sh ch sh ş");
    assert!(result.warnings.is_empty());
    assert_eq!(result.rules_version, RULES_VERSION);
    let reverse = convert("Şahar Ishoq", Latin2026, Latin1995, from_ref(&(7..12))).unwrap();
    assert_eq!(reverse.text, "Shahar Ishoq");
    assert!(reverse.warnings.is_empty());
}
#[test]
fn canonical_words_round_trip() {
    for a in [
        "Gʻisht",
        "bogʻ",
        "Toshkent",
        "Choy",
        "chegara",
        "Oʻzbekiston",
        "SHAHAR",
        "tong",
        "maʼno",
    ] {
        for b in ["choy", "shahar", "Gʻisht", "bogʻ"] {
            let input = format!("{a} 🙂\r\n{b}");
            let f = convert(&input, Latin1995, Latin2026, &[]).unwrap();
            assert!(f.warnings.is_empty());
            assert_eq!(
                convert(&f.text, Latin1995, Latin2026, &[]).unwrap().text,
                f.text
            );
            let r = convert(&f.text, Latin2026, Latin1995, &[]).unwrap();
            assert_eq!(r.text, input);
            assert!(r.warnings.is_empty());
        }
    }
}
#[test]
fn quote_reset() {
    for (input, expected) in [
        ("'tog' va tog'", "'tog' va toğ"),
        ("‘tog’ va tog’", "‘tog’ va toğ"),
        ("'O' o'z", "'O' öz"),
        ("'G'isht' va tog'", "'Ğişt' va toğ"),
        ("'ochiq\rtog'", "'oçiq\rtoğ"),
        ("('tog') tog'", "('tog') toğ"),
    ] {
        assert_eq!(
            convert(input, Latin1995, Latin2026, &[]).unwrap().text,
            expected
        );
    }
}
#[test]
fn contacts_and_control_characters() {
    let input = "sh (HTTPS://sh.uz/cho‘l) @shahar, sh@ch.uz\0";
    assert_eq!(
        convert(input, Latin1995, Latin2026, &[]).unwrap().text,
        "ş (HTTPS://sh.uz/cho‘l) @shahar, sh@ch.uz\0"
    );
}
#[test]
fn quoted_and_bracketed_links_stay_intact() {
    for input in [
        "“https://shahar.uz”",
        "'@shahar'",
        "‘@shahar’",
        "„www.choy.uz“",
        "https://uz.wikipedia.org/wiki/Choy_(ichimlik)",
        "https://x.uz/?q=a,shahar;choy",
    ] {
        assert_eq!(
            convert(input, Latin1995, Latin2026, &[]).unwrap().text,
            input
        );
    }
    assert_eq!(
        convert(
            "(https://sh.uz/ch), “https://sh.uz”. sh",
            Latin1995,
            Latin2026,
            &[]
        )
        .unwrap()
        .text,
        "(https://sh.uz/ch), “https://sh.uz”. ş"
    );
}
#[test]
fn unicode_ranges_are_valid_and_reversible() {
    let alphabet: Vec<_> = "sShHcCoOgGʼʻ´’‘'🙂ьрŞÇÖĞǦ\u{200b}\u{308}\u{327}1 \r\n"
        .chars()
        .collect();
    let mut seed = 42u32;
    for n in 0..500 {
        let input: String = (0..n % 80)
            .map(|_| {
                seed = seed.wrapping_mul(1664525).wrapping_add(1013904223);
                alphabet[seed as usize % alphabet.len()]
            })
            .collect();
        for (from, to) in [(Latin1995, Latin2026), (Latin2026, Latin1995)] {
            let result = convert(&input, from, to, &[]).unwrap();
            let mut last = 0;
            for w in result.warnings {
                assert!(w.source.start >= last);
                last = w.source.start;
                for (text, range) in [(&input, w.source), (&result.text, w.output)] {
                    assert!(!text[range.clone()].is_empty());
                    let utf16 = indices::to_utf16(text, from_ref(&range)).unwrap();
                    assert_eq!(indices::from_utf16(text, &utf16).unwrap(), [range]);
                }
            }
        }
    }
}

#[test]
fn internal_nonstandard_accents_preserve_the_word() {
    let input = "shog´isht go\u{60}sh g´og´ish ch";
    let r = convert(input, Latin1995, Latin2026, &[]).unwrap();
    assert_eq!(r.text, "shog´isht go\u{60}sh g´og´ish ç");
    assert_eq!(r.warnings.len(), 4);
    for w in r.warnings {
        assert_eq!(w.code, "APOSTROPHE_AMBIGUOUS");
        assert_eq!(input[w.source], r.text[w.output]);
    }
}
