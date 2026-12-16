#![forbid(unsafe_code)]
use alifbox_core::{Profile::*, convert, indices};
use wasm_bindgen::prelude::*;

/// JavaScript offsets are UTF-16 code units. No input text crosses the error path.
#[wasm_bindgen]
pub fn run(text: &str, reverse: bool, protected: &[u32]) -> Result<Vec<JsValue>, JsValue> {
    let invalid = |_| JsValue::from_str("INVALID_RANGE");
    let (pairs, remainder) = protected.as_chunks::<2>();
    if !remainder.is_empty() {
        return Err(JsValue::from_str("INVALID_RANGE"));
    }
    let ranges: Vec<_> = pairs
        .iter()
        .map(|[a, b]| *a as usize..*b as usize)
        .collect();
    let bytes = indices::from_utf16(text, &ranges).map_err(invalid)?;
    let (from, to) = if reverse {
        (Latin2026, Latin1995)
    } else {
        (Latin1995, Latin2026)
    };
    let result = convert(text, from, to, &bytes).map_err(invalid)?;
    let src: Vec<_> = result.warnings.iter().map(|w| w.source.clone()).collect();
    let dst: Vec<_> = result.warnings.iter().map(|w| w.output.clone()).collect();
    let source = indices::to_utf16(text, &src).map_err(invalid)?;
    let output = indices::to_utf16(&result.text, &dst).map_err(invalid)?;
    // The private binding transfers JS values directly, without JSON encoding.
    let mut values = Vec::with_capacity(2 + 5 * result.warnings.len());
    values.push(result.text.into());
    values.push(result.rules_version.into());
    for ((warning, src), dst) in result.warnings.iter().zip(source).zip(output) {
        values.push(warning.code.into());
        for offset in [src.start, src.end, dst.start, dst.end] {
            values.push(JsValue::from_f64(offset as f64));
        }
    }
    Ok(values)
}
