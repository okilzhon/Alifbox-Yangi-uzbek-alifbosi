export declare function binding(): {
  (options: {module_or_path: BufferSource | WebAssembly.Module}): Promise<unknown>
  run(text: string, reverse: boolean, ranges: Uint32Array): [string, string, ...(number | string)[]]
}
