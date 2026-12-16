//! Native oracle for the SDK test. Only test fixtures are read from stdin.
use alifbox_core::{Profile::*, convert};
use serde_json::{Value, json};
use std::io::{self, BufRead};
fn main() {
    for line in io::stdin().lock().lines() {
        let row: Value = serde_json::from_str(&line.unwrap()).unwrap();
        let text = row["source"]["text"].as_str().unwrap();
        let (from, to) = match row["from"].as_str().unwrap() {
            "uz-Latn-1995" => (Latin1995, Latin2026),
            "uz-Latn-2026" => (Latin2026, Latin1995),
            _ => panic!("unknown profile"),
        };
        // Count source units independently of the adapter.
        let byte = |v: &Value| {
            let target = v.as_u64().unwrap() as usize;
            let mut n = 0;
            for (i, c) in text.char_indices() {
                if n == target {
                    return i;
                }
                n += c.len_utf16();
            }
            assert_eq!(n, target);
            text.len()
        };
        let protected: Vec<_> = row["protected"]
            .as_array()
            .unwrap()
            .iter()
            .map(|p| byte(&p[0])..byte(&p[1]))
            .collect();
        let result = convert(text, from, to, &protected).unwrap();
        let warnings:Vec<_>=result.warnings.iter().map(|w|{
 let units=|s:&str,n|s[..n].encode_utf16().count();
 json!({"code":w.code,"sourceRange":[units(text,w.source.start),units(text,w.source.end)],
 "outputRange":[units(&result.text,w.output.start),units(&result.text,w.output.end)]})
 }).collect();
        println!(
            "{}",
            json!({"text":result.text,"warnings":warnings,"rulesVersion":result.rules_version})
        );
    }
}
