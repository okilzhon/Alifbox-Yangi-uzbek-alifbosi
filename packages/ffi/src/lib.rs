//! C bridge. Only this adapter borrows foreign memory.
use alifbox_core::{Profile::*, convert, indices};
use serde_json::{Value, json};
use std::ffi::c_void;

fn process(data: &[u8]) -> Option<Vec<u8>> {
    let request: Value = serde_json::from_slice(data).ok()?;
    let text = request["text"].as_str()?;
    let (from, to) = if request["reverse"].as_bool()? {
        (Latin2026, Latin1995)
    } else {
        (Latin1995, Latin2026)
    };
    let mut protected = Vec::new();
    for pair in request["protected"].as_array()? {
        let [a, b] = pair.as_array()?.as_slice() else {
            return None;
        };
        protected.push(usize::try_from(a.as_u64()?).ok()?..usize::try_from(b.as_u64()?).ok()?);
    }
    let ranges = indices::from_utf16(text, &protected).ok()?;
    let result = convert(text, from, to, &ranges).ok()?;
    let source: Vec<_> = result.warnings.iter().map(|w| w.source.clone()).collect();
    let output: Vec<_> = result.warnings.iter().map(|w| w.output.clone()).collect();
    let source = indices::to_utf16(text, &source).ok()?;
    let output = indices::to_utf16(&result.text, &output).ok()?;
    let warnings:Vec<_>=result.warnings.iter().zip(source).zip(output).map(|((w,s),o)|
        json!({"code":w.code, "sourceRange":[s.start,s.end],"outputRange":[o.start,o.end]})).collect();
    serde_json::to_vec(
        &json!({"text":result.text,"warnings":warnings,"rulesVersion":result.rules_version}),
    )
    .ok()
}

/// # Safety
/// Input must be readable for length bytes until return. The synchronous callback
/// must accept context and copy the borrowed result before returning, without unwinding.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn alifbox_convert(
    input: *const u8,
    length: usize,
    context: *mut c_void,
    receive: Option<unsafe extern "C" fn(*mut c_void, *const u8, usize)>,
) -> i32 {
    let Some(receive) = receive else { return 1 };
    if input.is_null() || length > isize::MAX as usize {
        return 1;
    }
    // SAFETY: the caller lends a contiguous slice for this call.
    let data = unsafe { std::slice::from_raw_parts(input, length) };
    match std::panic::catch_unwind(|| process(data)) {
        Ok(Some(bytes)) => {
            // SAFETY: the callback is synchronous, and bytes lives until it returns.
            unsafe { receive(context, bytes.as_ptr(), bytes.len()) };
            0
        }
        Ok(None) => 1,
        Err(_) => 2,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn invalid_requests() {
        assert!(process(b"").is_none());
        assert!(
            process(r#"{"text":"🙂","reverse":false,"protected":[[1,2]]}"#.as_bytes()).is_none()
        );
    }
}
