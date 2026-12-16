use super::{Error, Range, Vec};

fn link(s: &str) -> bool {
    ["https://", "http://", "www."].iter().any(|p| {
        s.as_bytes()
            .get(..p.len())
            .is_some_and(|v| v.eq_ignore_ascii_case(p.as_bytes()))
    })
}

fn contact(s: &str) -> bool {
    if link(s) {
        return true;
    }
    if let Some(name) = s.strip_prefix('@') {
        return name.starts_with(|c: char| c.is_alphanumeric() || c == '_');
    }
    s.split_once('@').is_some_and(|(local, host)| {
        !local.is_empty()
            && host
                .split_once('.')
                .is_some_and(|(a, b)| !a.is_empty() && !b.is_empty())
    })
}

pub(super) fn ranges(text: &str, explicit: &[Range<usize>]) -> Result<Vec<Range<usize>>, Error> {
    let mut spans = Vec::new();
    for r in explicit {
        if text.get(r.clone()).is_none() {
            return Err(Error::InvalidRange);
        }
        if !r.is_empty() {
            spans.push(r.clone())
        }
    }
    let mut offset = 0;
    for chunk in text.split_inclusive(|c: char| c.is_whitespace() || "()[]{}<>\";,«»".contains(c))
    {
        let raw =
            chunk.trim_end_matches(|c: char| c.is_whitespace() || "()[]{}<>\";,«»".contains(c));
        // An opening quote is not part of the address.
        let token = raw.trim_start_matches(|c: char| "“„‘’'".contains(c));
        let start = offset + raw.len() - token.len();
        if link(token) {
            // A link runs to the next space; brackets and commas inside it belong to it.
            let rest = &text[start..];
            let rest = &rest[..rest.find(char::is_whitespace).unwrap_or(rest.len())];
            let end = rest.trim_end_matches(|c: char| ".,;:!?\"'’”»)]}>".contains(c));
            spans.push(start..start + end.len())
        } else if contact(token) {
            spans.push(start..offset + raw.len())
        }
        offset += chunk.len();
    }
    spans.sort_unstable_by_key(|r| r.start);
    let mut merged: Vec<Range<usize>> = Vec::new();
    for r in spans {
        if let Some(last) = merged.last_mut().filter(|l| l.end >= r.start) {
            last.end = last.end.max(r.end);
        } else {
            merged.push(r)
        }
    }
    Ok(merged)
}
