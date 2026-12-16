use alifbox_core::{Profile::*, convert, indices};
use serde_json::Value;
use std::{ops::Range, process::Command};

fn ranges(v: &Value) -> Vec<Range<usize>> {
    v.as_array()
        .unwrap()
        .iter()
        .map(|r| r[0].as_u64().unwrap() as usize..r[1].as_u64().unwrap() as usize)
        .collect()
}

#[test]
fn corpus() {
    let fixtures = Command::new("node")
        .arg("../tests/fixtures.cjs")
        .output()
        .expect("Node.js 22+ required");
    assert!(
        fixtures.status.success(),
        "{}",
        String::from_utf8_lossy(&fixtures.stderr)
    );
    let mut failed = Vec::new();
    let mut total = 0;
    for line in std::str::from_utf8(&fixtures.stdout).unwrap().lines() {
        let r: Value = serde_json::from_str(line).unwrap();
        let id = r["id"].as_str().unwrap();
        let input = r["source"]["text"].as_str().unwrap();
        let (from, to) = if r["from"] == "uz-Latn-1995" {
            (Latin1995, Latin2026)
        } else {
            (Latin2026, Latin1995)
        };
        let spans = indices::from_utf16(input, &ranges(&r["protected"])).unwrap();
        let result = convert(input, from, to, &spans).unwrap();
        let warnings: Vec<_> = result.warnings.iter().map(|w| w.code).collect();
        let src: Vec<_> = result.warnings.iter().map(|w| w.source.clone()).collect();
        let dst: Vec<_> = result.warnings.iter().map(|w| w.output.clone()).collect();
        let ok = r["output"]["text"] == result.text
            && r["warnings"] == serde_json::json!(warnings)
            && src == ranges(&r["source"]["utf8"])
            && dst == ranges(&r["output"]["utf8"])
            && indices::to_utf16(input, &src).unwrap() == ranges(&r["source"]["ranges"])
            && indices::to_utf16(&result.text, &dst).unwrap() == ranges(&r["output"]["ranges"]);
        total += 1;
        if ok {
            println!("PASS {id}")
        } else {
            eprintln!("Mismatch {id}: {result:?}, fixture {line}");
            if r["status"] == "confirmed" || std::env::var_os("ALIFBOX_STRICT").is_some() {
                failed.push(id.to_owned())
            }
        }
    }
    assert!(total > 0);
    println!("{total} cases checked");
    assert!(failed.is_empty(), "Failed: {failed:?}");
}
