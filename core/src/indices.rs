//! Convert batches without building an index for every character.
use super::{Error, Range, Vec};
fn map(text: &str, input: &[Range<usize>], to_bytes: bool) -> Result<Vec<Range<usize>>, Error> {
    let mut points = Vec::with_capacity(input.len() * 2);
    for (i, r) in input.iter().enumerate() {
        if r.start > r.end {
            return Err(Error::InvalidRange);
        }
        points.push((r.start, 2 * i));
        points.push((r.end, 2 * i + 1));
    }
    points.sort_unstable();
    let mut values = alloc::vec![0;points.len()];
    let (mut bytes, mut units) = (0, 0);
    let mut chars = text.chars();
    for (target, i) in points {
        while (if to_bytes { units } else { bytes }) < target {
            let c = chars.next().ok_or(Error::InvalidRange)?;
            bytes += c.len_utf8();
            units += c.len_utf16();
        }
        let (actual, value) = if to_bytes {
            (units, bytes)
        } else {
            (bytes, units)
        };
        if actual != target {
            return Err(Error::InvalidRange);
        }
        values[i] = value;
    }
    Ok(values
        .as_chunks::<2>()
        .0
        .iter()
        .map(|p| p[0]..p[1])
        .collect())
}
pub fn from_utf16(text: &str, ranges: &[Range<usize>]) -> Result<Vec<Range<usize>>, Error> {
    map(text, ranges, true)
}
pub fn to_utf16(text: &str, ranges: &[Range<usize>]) -> Result<Vec<Range<usize>>, Error> {
    map(text, ranges, false)
}
