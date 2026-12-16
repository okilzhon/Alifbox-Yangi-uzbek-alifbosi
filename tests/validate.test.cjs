const test = require('node:test')
const assert = require('node:assert/strict')
const { check } = require('./validate.cjs')
const row = { id:'emoji', source:'test', status:'proposed', from:'uz-Latn-1995',
  to:'uz-Latn-2026', input:'🙂sh ⟦sH⟧', expected:'🙂ş ⟦sH⟧', warnings:['MIXED_CASE'] }

test('independent UTF-16 and UTF-8 indices', () => {
  const {source,output} = check(row,new Set())
  assert.deepEqual(source.ranges, [[5,7]])
  assert.deepEqual(output.ranges, [[4,6]])
  assert.deepEqual(source.utf8, [[7,9]])
  assert.deepEqual(output.utf8, [[7,9]])
})
test('duplicate id', () => assert.throws(() => check(row,new Set([row.id])), /Duplicate/))
for (const patch of [
  {source:' '}, {status:'rejected'}, {to:row.from}, {input:'⟦x'}, {input:'x⟧'},
  {expected:'⟦⟧'}, {input:'⟦⟦x⟧⟧'}, {warnings:[]}, {warnings:['UNKNOWN']},
  {protectedRanges:[[1,2]]}, {protectedRanges:[[3,8]]}, {markers:false}
]) test('reject '+JSON.stringify(patch), () => assert.throws(() => check({...row,...patch},new Set())))

test('quote-reset fixture only marks the first closing quote', () => {
  const rows = require('node:fs').readFileSync(__dirname + '/corpus/latin.jsonl','utf8')
    .trim().split(/\r?\n/).map(line => JSON.parse(line))
  const fixture = rows.find(r => r.id === 'quote-reset')
  const {source,output} = check(fixture,new Set())
  assert.equal(source.text,"'tog' va tog'")
  assert.equal(output.text,"'tog' va toğ")
  assert.deepEqual(fixture.warnings,['APOSTROPHE_AMBIGUOUS'])
  assert.deepEqual(source.ranges,[[4,5]])
  assert.deepEqual(output.ranges,[[4,5]])
})
