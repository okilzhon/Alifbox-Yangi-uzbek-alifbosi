import { binding } from './binding.js'

const oldLatin = 'uz-Latn-1995'
const newLatin = 'uz-Latn-2026'
export type Profile = typeof oldLatin | typeof newLatin
/** Half-open offsets in UTF-16 code units. */
export type TextRange = readonly [number, number]
export interface ConvertOptions {
  from: Profile
  to: Profile
  protectedRanges?: readonly TextRange[]
}
export type WarningCode = 'MIXED_SCRIPT' | 'CODE_LIKE' | 'HIDDEN_CHAR' | 'EXTRA_MARK'
  | 'LOOKALIKE_LETTER' | 'TUTUQ_AFTER_OG' | 'APOSTROPHE_AMBIGUOUS' | 'MIXED_CASE'
  | 'CASE_AMBIGUOUS' | 'ROUNDTRIP_MISMATCH'
export interface Warning {
  code: WarningCode
  sourceRange: TextRange
  outputRange: TextRange
}
export interface Result { text: string; warnings: Warning[]; rulesVersion: string }
export interface Converter { convert(text: string, options: ConvertOptions): Result }
export type ErrorCode = 'INIT_FAILED' | 'INVALID_TEXT' | 'INVALID_RANGE' | 'UNSUPPORTED_PAIR'
export class AlifboxError extends Error {
  constructor(readonly code: ErrorCode, readonly index?: number) {
    super(code)
    this.name = 'AlifboxError'
  }
}

function validateText(text: string) {
  if (typeof text !== 'string') throw new AlifboxError('INVALID_TEXT')
  for (let i = 0; i < text.length; i++) {
    const cp = text.codePointAt(i)!
    if (cp > 0xffff) i++
    else if (cp >= 0xd800 && cp <= 0xdfff) throw new AlifboxError('INVALID_TEXT', i)
  }
}

function flatten(text: string, ranges: readonly TextRange[] = []) {
  if (!Array.isArray(ranges)) throw new AlifboxError('INVALID_RANGE')
  const flat = new Uint32Array(ranges.length * 2)
  for (const [i, r] of ranges.entries()) {
    if (!Array.isArray(r) || r.length !== 2 || !r.every(Number.isSafeInteger)
        || r[0] < 0 || r[0] > r[1] || r[1] > text.length)
      throw new AlifboxError('INVALID_RANGE')
    flat.set(r, 2 * i)
  }
  return flat
}

export interface InitOptions { wasm?: URL | BufferSource | WebAssembly.Module }

async function load(source: InitOptions['wasm']) {
  const engine = binding()
  const input = source ?? new URL('./engine_bg.wasm', import.meta.url)
  let bytes: BufferSource | WebAssembly.Module
  if (input instanceof URL) {
    if (input.protocol === 'file:' && typeof window === 'undefined') {
      const fs = 'node:fs/promises'
      bytes = await (await import(fs)).readFile(input)
    } else {
      const url = new URL(input.href)
      if (url.origin !== globalThis.location?.origin) throw new AlifboxError('INIT_FAILED')
      const response = await fetch(url, { redirect: 'error', credentials: 'omit' })
      if (!response.ok) throw new AlifboxError('INIT_FAILED')
      bytes = await response.arrayBuffer()
    }
  } else bytes = input
  await engine({ module_or_path: bytes })
  engine.run('', false, new Uint32Array())
  return engine
}

let cached: ReturnType<typeof load> | undefined
export async function createConverter(options: InitOptions = {}): Promise<Converter> {
  let engine: Awaited<ReturnType<typeof load>>
  try {
    if (options.wasm !== undefined) engine = await load(options.wasm)
    else engine = await (cached ??= load(undefined).catch(error => {
      cached = undefined
      throw error
    }))
  } catch {
    throw new AlifboxError('INIT_FAILED')
  }
  const shared = options.wasm === undefined
  return {
    convert(text, options) {
      const reverse = options?.from === newLatin && options.to === oldLatin
      if (!reverse && !(options?.from === oldLatin && options.to === newLatin))
        throw new AlifboxError('UNSUPPORTED_PAIR')
      validateText(text)
      const flat = flatten(text, options.protectedRanges)
      try {
        const values = engine.run(text, reverse, flat)
        const warnings: Warning[] = []
        // Prefix: text, rules version. Each remaining group is one warning.
        for (let i = 2; i < values.length; i += 5) {
          warnings.push({
            code: values[i] as WarningCode,
            sourceRange: [values[i+1] as number, values[i+2] as number],
            outputRange: [values[i+3] as number, values[i+4] as number]
          })
        }
        return {text: values[0], rulesVersion: values[1], warnings}
      } catch (error) {
        if (error === 'INVALID_RANGE') throw new AlifboxError('INVALID_RANGE')
        // A trap leaves this instance unusable: the next createConverter() loads a fresh one.
        if (shared && cached) cached = undefined
        throw new AlifboxError('INIT_FAILED')
      }
    }
  }
}
