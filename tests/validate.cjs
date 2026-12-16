const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const Ajv = require('ajv')
const ajv = new Ajv({ strict: true })
const validate = ajv.compile(require('./case.schema.json'))

function parseMarkers(raw) {
  let text = '', start = null
  const ranges = []
  for (const c of raw) {
    if (c === '⟦') {
      assert(start === null, 'Nested marker')
      start = text.length
    } else if (c === '⟧') {
      assert(start !== null && start < text.length, 'Invalid closing marker')
      ranges.push([start, text.length])
      start = null
    } else text += c
  }
  assert(start === null, 'Unclosed marker')
  return { text, ranges }
}

function offsets(text, ranges) {
  assert(text.isWellFormed(), 'Invalid Unicode')
  const bytes = new Map([[0, 0]])
  let units = 0, size = 0
  for (const c of text) {
    units += c.length
    size += Buffer.byteLength(c)
    bytes.set(units, size)
  }
  return ranges.map(([a,b]) => {
    assert(a < b && bytes.has(a) && bytes.has(b), 'Invalid UTF-16 range')
    return [bytes.get(a), bytes.get(b)]
  })
}

function check(row, ids) {
  assert(validate(row), ajv.errorsText(validate.errors))
  assert(row.from !== row.to, 'Same profile')
  assert(!ids.has(row.id), 'Duplicate id')
  ids.add(row.id)
  const marked = row.markers !== false
  assert(marked === (row.ranges === undefined), 'Use ranges only with markers=false')
  const read = (text, key) => marked ? parseMarkers(text)
    : { text, ranges: row.ranges.map(r => r[key]) }
  const source = read(row.input, 'sourceRange')
  const output = read(row.expected, 'outputRange')
  for (const part of [source, output]) {
    assert(part.ranges.length === row.warnings.length, 'Warning count mismatch')
    part.utf8 = offsets(part.text, part.ranges)
  }
  offsets(source.text, row.protectedRanges ?? [])
  for (let i = 1; i < source.ranges.length; i++) {
    const [a,b] = source.ranges[i-1], [c,d] = source.ranges[i]
    assert(a < c || (a === c && (b < d || (b === d && row.warnings[i-1] <= row.warnings[i]))),
      'Warning order')
  }
  return { source, output }
}

if (require.main === module) {
  const ids = new Set(), directions = new Set()
  const dir = path.join(__dirname, 'corpus')
  for (const file of fs.readdirSync(dir).filter(f => f.endsWith('.jsonl'))) {
    const rows = fs.readFileSync(path.join(dir,file), 'utf8').replace(/\r?\n$/, '').split(/\r?\n/)
    rows.forEach((line, i) => {
      try {
        const row = JSON.parse(line)
        check(row, ids)
        if (row.status !== 'rejected') directions.add(row.from)
      } catch (e) {
        throw new Error(file + ':' + (i+1) + ' ' + e.message)
      }
    })
  }
  assert(directions.size === 2, 'Active cases required in both directions')
  console.log(ids.size + ' cases validated')
}
module.exports = { check }
