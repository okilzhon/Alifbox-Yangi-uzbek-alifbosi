import {createConverter} from '/dist/index.js'
const get = id => document.getElementById(id)
try {
  const engine = await createConverter()
  function update() {
    const profiles = ['uz-Latn-1995','uz-Latn-2026']
    if (get('direction').value === 'reverse') profiles.reverse()
    try {
      const result = engine.convert(get('input').value, {from:profiles[0], to:profiles[1]})
      get('result').value = result.text
      get('status').textContent = result.warnings.map(w => w.code).join(', ') || 'Tayyor'
    } catch (error) {
      get('result').value = ''
      get('status').textContent = error.code
    }
  }
  get('input').oninput = update
  get('direction').onchange = update
  update()
} catch {
  get('status').textContent = 'INIT_FAILED'
}
