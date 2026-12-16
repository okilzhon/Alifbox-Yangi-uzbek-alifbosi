// Emit independent PR 1 expectations for the Rust integration test.
const { check } = require('./validate.cjs')
const fs = require('node:fs')
const path = require('node:path')
const ids = new Set()
const dir = path.join(__dirname, 'corpus')
for (const file of fs.readdirSync(dir).filter(f => f.endsWith('.jsonl')).sort()) {
  const rows = fs.readFileSync(path.join(dir,file),'utf8').trimEnd().split(/\r?\n/)
  for (const line of rows) {
    const row = JSON.parse(line)
    const { source, output } = check(row, ids)
    if (row.status !== 'rejected') {
      console.log(JSON.stringify({id:row.id, from:row.from, status:row.status,
        source, output, warnings:row.warnings, protected:row.protectedRanges ?? []}))
    }
  }
}
