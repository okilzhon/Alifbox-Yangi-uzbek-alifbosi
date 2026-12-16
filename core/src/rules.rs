use super::{Conversion, Profile, String};
use unicode_general_category::{GeneralCategory::*, get_general_category};
use unicode_script::{Script, UnicodeScript};

fn mark(c: char) -> bool {
    matches!(
        get_general_category(c),
        NonspacingMark | SpacingMark | EnclosingMark
    )
}
fn hidden(c: char) -> bool {
    matches!(
        c,
        '\u{ad}' | '\u{200b}'..='\u{200d}' | '\u{2060}' | '\u{feff}'
    )
}
fn apostrophe(c: char) -> bool {
    "ʻʼ‘’'`´".contains(c)
}
fn letter(c: char) -> bool {
    c.is_alphabetic() && !apostrophe(c) && !mark(c)
}
fn og(c: char) -> bool {
    "oOgG".contains(c)
}
fn pair(a: char, b: char) -> bool {
    ("sScC".contains(a) && matches!(b, 'H' | 'h')) || (og(a) && apostrophe(b))
}
fn word_char(c: char) -> bool {
    c.is_alphanumeric() || mark(c) || hidden(c) || apostrophe(c)
}
fn opener(c: char) -> Option<char> {
    match c {
        '‘' => Some('’'),
        '\'' | '`' => Some(c),
        _ => None,
    }
}

pub(super) fn segment(
    mut s: &str,
    mut base: usize,
    to: Profile,
    quote: &mut Option<char>,
    out: &mut Conversion,
) {
    let mut can_open = true;
    while let Some(c) = s.chars().next() {
        let mut len = c.len_utf8();
        if c.is_alphanumeric() && !apostrophe(c) {
            len = s.find(|x| !word_char(x)).unwrap_or(s.len());
            let word = &s[..len];
            let before = *quote;
            // Resolve closing punctuation before applying any word-level veto.
            let last = word.chars().next_back().unwrap();
            let closed = Some(last) == before;
            if closed {
                *quote = None
            }
            let start = out.text.len();
            let mut latin = false;
            let mut cyrillic = false;
            let mut digit = false;
            for x in word.chars() {
                match x.script() {
                    Script::Latin => latin = true,
                    Script::Cyrillic => cyrillic = true,
                    _ => {}
                }
                digit |= x.is_numeric();
            }
            let veto = if latin && cyrillic {
                Some("MIXED_SCRIPT")
            } else if digit
                && word
                    .as_bytes()
                    .windows(2)
                    .any(|w| w.eq_ignore_ascii_case(b"sh") || w.eq_ignore_ascii_case(b"ch"))
            {
                Some("CODE_LIKE")
            } else {
                None
            };
            if let Some(code) = veto {
                out.text.push_str(word);
                out.warn(code, base..base + len, start);
            } else if to == Profile::Latin2026 {
                forward(word, base, before, out);
            } else {
                reverse(word, base, out);
                // Check only the converted word, preserving its original quote context.
                let converted = &out.text[start..];
                let mut check = Conversion::new(converted.len());
                forward(converted, 0, before, &mut check);
                if check.text != word && check.text != canonical(word) {
                    out.warn("ROUNDTRIP_MISMATCH", base..base + len, start);
                }
            }
        } else {
            if matches!(c, '\r' | '\n') {
                *quote = None
            } else if can_open && quote.is_none() && s[len..].starts_with(letter) {
                *quote = opener(c)
            } else if *quote == Some(c) && !s[len..].starts_with(letter) {
                *quote = None
            }
            out.text.push(c);
        }
        can_open = c.is_whitespace() || "([{".contains(c);
        base += len;
        s = &s[len..];
    }
}

fn marks(s: &str) -> usize {
    s.find(|c| !mark(c)).unwrap_or(s.len())
}
fn compose(a: char, b: char) -> Option<char> {
    Some(match (a, b) {
        ('O', '\u{308}') => 'Ö',
        ('o', '\u{308}') => 'ö',
        ('G', '\u{306}') => 'Ğ',
        ('g', '\u{306}') => 'ğ',
        ('S', '\u{327}') => 'Ş',
        ('s', '\u{327}') => 'ş',
        ('C', '\u{327}') => 'Ç',
        ('c', '\u{327}') => 'ç',
        _ => return None,
    })
}
fn canonical(s: &str) -> String {
    let mut result = String::new();
    let mut it = s.chars().peekable();
    while let Some(c) = it.next() {
        if let Some(x) = it.peek().and_then(|&b| compose(c, b)) {
            result.push(x);
            it.next();
        } else {
            result.push(c)
        }
    }
    result
}

// Rules consume a disjoint source slice on each iteration.
fn forward(word: &str, base: usize, quote: Option<char>, out: &mut Conversion) {
    // A nonstandard internal accent leaves the spelling of the whole word uncertain.
    let mut previous = None;
    let mut kept = 0;
    for (pos, c) in word.char_indices() {
        let end = pos + c.len_utf8();
        if matches!(c, '\u{60}' | '´')
            && previous.is_some_and(og)
            && word[end..].starts_with(letter)
        {
            let start = out.text.len() + pos - kept;
            out.text.push_str(&word[kept..end]);
            out.warn("APOSTROPHE_AMBIGUOUS", base + pos..base + end, start);
            kept = end;
        }
        previous = Some(c);
    }
    if kept != 0 {
        out.text.push_str(&word[kept..]);
        return;
    }
    let mut i = 0;
    while i < word.len() {
        let s = &word[i..];
        let mut chars = s.chars();
        let a = chars.next().unwrap();
        let mut n = a.len_utf8();
        let start = out.text.len();
        let mut warning = None;
        let mut replacement = None;
        let mut only_sign = false;
        if "ȘșǦǧ".contains(a) {
            warning = Some("LOOKALIKE_LETTER")
        } else if "sScCoOgG".contains(a) {
            let b = chars.find(|&x| !hidden(x));
            if let Some(b) = b.filter(|&b| pair(a, b)) {
                n = s.len() - chars.as_str().len();
                let rest = chars.as_str();
                let extra = marks(rest);
                if n > a.len_utf8() + b.len_utf8() {
                    warning = Some("HIDDEN_CHAR")
                } else if extra > 0 {
                    n += extra;
                    warning = Some("EXTRA_MARK")
                } else if og(a) {
                    only_sign = true;
                    if b == 'ʼ' {
                        warning = Some("TUTUQ_AFTER_OG")
                    } else if b == 'ʻ'
                        || ("‘’'".contains(b)
                            && (rest.starts_with(letter) || (rest.is_empty() && quote.is_none())))
                    {
                        replacement = Some(match a {
                            'O' => 'Ö',
                            'o' => 'ö',
                            'G' => 'Ğ',
                            _ => 'ğ',
                        });
                    } else {
                        warning = Some("APOSTROPHE_AMBIGUOUS")
                    }
                } else if a.is_lowercase() && b == 'H' {
                    warning = Some("MIXED_CASE")
                } else {
                    replacement = Some(match a {
                        'S' => 'Ş',
                        's' => 'ş',
                        'C' => 'Ç',
                        _ => 'ç',
                    })
                }
            }
        }
        if let Some(x) = replacement {
            out.text.push(x)
        } else {
            out.text.push_str(&s[..n])
        }
        if let Some(code) = warning {
            let offset = if only_sign { a.len_utf8() } else { 0 };
            out.warn(code, base + i + offset..base + i + n, start + offset);
        }
        i += n;
    }
}

fn reverse(word: &str, base: usize, out: &mut Conversion) {
    let cased = word
        .chars()
        .filter(|c| c.is_uppercase() || c.is_lowercase())
        .count();
    let caps = cased > 1 && !word.chars().any(char::is_lowercase);
    let mut i = 0;
    while i < word.len() {
        let s = &word[i..];
        let mut chars = s.chars();
        let a = chars.next().unwrap();
        let mut n = a.len_utf8();
        let start = out.text.len();
        let mut code = None;
        let mut letter = a;
        if let Some(b) = chars.next()
            && let Some(joined) = compose(a, b)
        {
            letter = joined;
            n += b.len_utf8()
        }
        let extra = if "ÖöĞğŞşÇç".contains(letter) {
            marks(&s[n..])
        } else {
            0
        };
        if extra > 0 {
            n += extra;
            out.text.push_str(&s[..n]);
            code = Some("EXTRA_MARK");
        } else {
            if "ȘșǦǧ".contains(letter) {
                code = Some("LOOKALIKE_LETTER")
            }
            if cased == 1 && matches!(letter, 'Ş' | 'Ç') {
                code = Some("CASE_AMBIGUOUS")
            }
            out.text.push_str(match letter {
                'Ö' => "Oʻ",
                'ö' => "oʻ",
                'Ğ' => "Gʻ",
                'ğ' => "gʻ",
                'Ş' if caps => "SH",
                'Ş' => "Sh",
                'ş' => "sh",
                'Ç' if caps => "CH",
                'Ç' => "Ch",
                'ç' => "ch",
                _ => &s[..n],
            });
        }
        if let Some(code) = code {
            out.warn(code, base + i..base + i + n, start)
        }
        i += n;
    }
}
