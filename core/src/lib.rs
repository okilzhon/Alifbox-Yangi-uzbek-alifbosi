#![no_std]
#![forbid(unsafe_code)]
//! Stateless Uzbek Latin conversion. All public ranges are half-open UTF-8 byte offsets.
extern crate alloc;
use alloc::{string::String, vec::Vec};
use core::ops::Range;
pub mod indices;
mod protect;
mod rules;

pub const RULES_VERSION: &str = "0.1.0";
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Profile {
    Latin1995,
    Latin2026,
}
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Error {
    UnsupportedPair,
    InvalidRange,
}
#[derive(Debug, PartialEq, Eq)]
pub struct Warning {
    pub code: &'static str,
    pub source: Range<usize>,
    pub output: Range<usize>,
}
#[derive(Debug, PartialEq, Eq)]
pub struct Conversion {
    pub text: String,
    pub warnings: Vec<Warning>,
    pub rules_version: &'static str,
}
impl Conversion {
    fn new(size: usize) -> Self {
        Self {
            text: String::with_capacity(size),
            warnings: Vec::new(),
            rules_version: RULES_VERSION,
        }
    }
    fn warn(&mut self, code: &'static str, source: Range<usize>, output_start: usize) {
        self.warnings.push(Warning {
            code,
            source,
            output: output_start..self.text.len(),
        });
    }
}
/// Ranges must start and end at UTF-8 character boundaries. Overlaps are merged.
pub fn convert(
    text: &str,
    from: Profile,
    to: Profile,
    protected: &[Range<usize>],
) -> Result<Conversion, Error> {
    if from == to {
        return Err(Error::UnsupportedPair);
    }
    let mut result = Conversion::new(text.len());
    let mut quote = None;
    let mut start = 0;
    for span in protect::ranges(text, protected)? {
        rules::segment(&text[start..span.start], start, to, &mut quote, &mut result);
        let raw = &text[span.clone()];
        if raw.contains(['\r', '\n']) {
            quote = None
        }
        result.text.push_str(raw);
        start = span.end;
    }
    rules::segment(&text[start..], start, to, &mut quote, &mut result);
    result
        .warnings
        .sort_unstable_by_key(|w| (w.source.start, w.source.end, w.code));
    Ok(result)
}
