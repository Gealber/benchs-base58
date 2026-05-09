# base58 benchmarks

Benchmarks comparing three Base58 implementations for 32-byte pubkeys and 64-byte signatures — the sizes that matter for Solana.

## Implementations compared

| Name | Language | Notes |
|---|---|---|
| [gealber/zig-base58](https://github.com/Gealber/zig-base58) | Zig | SIMD-vectorized via `@Vector`, AVX2; algorithm ported from Firedancer |
| [Syndica/base58-zig](https://github.com/Syndica/base58-zig) | Zig | Used by the Syndica sig Solana validator |
| [firedancer-io/firedancer](https://github.com/firedancer-io/firedancer/tree/main/src/ballet/base58) | C | Jump Crypto's AVX2-optimized implementation |

Firedancer's C source (`fd_base58.c`, `fd_base58_tmpl.c`, `fd_base58_avx.h`) is vendored under `vendor/` with a minimal compatibility shim (`vendor/fd_compat.h`) that replaces its deep header dependency chain.

## Requirements

- Zig `0.16.0`
- x86-64 CPU with AVX2 support

## Running

```bash
zig build run -Doptimize=ReleaseFast
```

## Results

All runs on the same x86-64 machine with AVX2, `ReleaseFast`, 100 000 iterations each.

```
benchmark               runs     total time     time/run (avg ± σ)    (min ... max)                p75        p99        p995
------------------------------------------------------------------------------------------------------------------------------------
gealber encode 32b      100000   7.444ms        74ns ± 57ns           (69ns ... 9.874us)           73ns       98ns       129ns
sindica encode 32b      100000   84.646ms       846ns ± 172ns         (805ns ... 13.536us)         820ns      1.459us    1.656us
firedancer encode 32b   100000   4.689ms        46ns ± 26ns           (44ns ... 7.017us)           47ns       48ns       51ns
gealber encode 64b      100000   17.713ms       177ns ± 44ns          (172ns ... 6.692us)          177ns      188ns      198ns
sindica encode 64b      100000   411.702ms      4.117us ± 524ns       (3.942us ... 56.276us)       4.066us    5.528us    6.9us
firedancer encode 64b   100000   8.7ms          87ns ± 60ns           (82ns ... 12.046us)          87ns       93ns       103ns
gealber decode 32b      100000   5.19ms         51ns ± 21ns           (48ns ... 3.75us)            52ns       61ns       64ns
sindica decode 32b      100000   38.166ms       381ns ± 111ns         (340ns ... 17.073us)         383ns      509ns      659ns
firedancer decode 32b   100000   7.8ms          78ns ± 37ns           (71ns ... 8.982us)           78ns       81ns       91ns
gealber decode 64b      100000   10.464ms       104ns ± 75ns          (98ns ... 14.34us)           103ns      151ns      164ns
sindica decode 64b      100000   154.95ms       1.549us ± 1.378us     (1.388us ... 252.166us)      1.456us    4.29us     5.034us
firedancer decode 64b   100000   15.039ms       150ns ± 258ns         (144ns ... 59.078us)         149ns      152ns      152ns
```

**Summary (avg time/run):**

| | encode 32b | encode 64b | decode 32b | decode 64b |
|---|---|---|---|---|
| **gealber** | 74ns | 177ns | **51ns** | **104ns** |
| firedancer | 46ns | 87ns | 78ns | 150ns |
| sindica | 846ns | 4117ns | 381ns | 1549ns |

The gealber decode fast paths outperform Firedancer's fully scalar C decode by ~1.5×. Firedancer's encode uses a dedicated AVX2 path that is ahead on encode.

> The gealber library is a Zig port of Firedancer's base58 algorithm. All credit for the underlying optimizations goes to the [Firedancer team](https://github.com/firedancer-io/firedancer). Zig's `@Vector` makes wiring up SIMD straightforward, but the math is theirs.
