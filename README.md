# XENO

**Lossless compression that beats the lossy ones.** Bit-exact everywhere:
`memcmp == 0` or it is not claimed.

A showcase of the XENO ecosystem: a bit-exact codec, exact compressed-domain
search, and a transparent compressed filesystem, in C99 / SIMD / CUDA.

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![C99](https://img.shields.io/badge/C-C99-blue.svg)]()
[![PyPI](https://img.shields.io/badge/PyPI-xenocodec-3fb950.svg)](https://pypi.org/project/xenocodec/)
[![validate](https://github.com/bahira/xeno-showcase/actions/workflows/validate.yml/badge.svg)](https://github.com/bahira/xeno-showcase/actions/workflows/validate.yml)

**Page:** [bahira.github.io/xeno-showcase](https://bahira.github.io/xeno-showcase/)

![XENO showcase](assets/hero.svg)

The idea in three lines: if a stream is compressible, encode it once, exactly;
if it is searchable, prune it with exact bounds instead of approximations; if it
is a file, let every app keep reading it unchanged while it stays compressed on
disk. Every number below is either measured here with its command, or quoted
from a repository document with its path. Nothing else is claimed.

## Measured here (live, 17/12/2026)

Binary: `xeno.exe` (210,549 B, SHA256 `F82D89B1…963B030`), single run each.

| Input | Size | Command | Result |
|---|---|---|---|
| `xenocodex.txt` (text) | 37,843 B | `xeno t` | round-trip **bit-exact**, ratio **2.47×** |
| `xenocodex.txt` vs miniz-9 | 37,843 B | `xeno b` | **40.47 %** vs 42.11 % → XENO **1.04× smaller** |
| `reference.wav` (audio) | 19,500 B | `xeno t` | **bit-exact**, ratio **1.08×** (~92.6 %) |
| `clip2.rgb` (raw video frames) | 6,912,000 B | `xeno t` | **bit-exact**, ratio **117.83×** (~0.85 %) |
| `clip1.mp4` (already compressed) | 237,433 B | `xeno t` | **bit-exact**, ratio **1.00×** |
| `emb.bf16` (1M BF16 weights) | 1,048,576 weights | `xeno r` | Unified-4K **66.53 %**, `memcmp=OK` |

The full ledger with exact stdout is in [`docs/VERIFIED.md`](docs/VERIFIED.md).

## The big documented numbers

Quoted from repository documents, not reproduced here. Each row names its source.

| Result | Source |
|---|---|
| `Qwen4-35B-A3B` checkpoint: **113.65 GB → 75.38 GB (−33.7 %)**, 33/33 shards `memcmp == 0`, 186–340× faster encode than `lzma-9` | `XENO-2765/README.md` |
| Gaussian BF16 weights: **66.17 %** vs zlib-9 79.46 % / lzma 71.76 %, close to the **65.38 %** Shannon bound | `xeno-repos/xenocodec/README.md` |
| Exact out-of-core Top-K: **314× less RAM** (0.88 MiB for 1M vectors), **0 recall misses** | `XENO-2765/README.md` |
| 1M-token exact attention (XENO-PHOTON): **16.01×** latency, **16.0×** KV footprint, **256.1×** throughput-per-memory | `xeno-repos/xeno-photon/PAPER.md` |
| Screen video: **3.60 % of raw at 45 fps** vs FFV1 16.2 % / utvideo 26.6 % (~4.5× smaller than FFV1), bit-exact | `xeno-repos/xeno-video/README.md` |
| Compressed-space CFD: **8 GiB logical in 32.8 MiB RSS** (×249.5), `memcmp == 0` | `xeno-repos/xeno-papers/XENO_PAPER_CODEX_v2.md` |
| CUDA T4 fused `VocabHorizon`: **50.17×**, 99.79 % pruned, `Match=TRUE` | `XENO-2765/README.md` |
| 20-qubit Hadamard circuit: **1.5 KiB** of compressed state vs 8 MiB | `xeno-repos/xeno-quantum/README.md` |
| `XENO-ROCS` **205.0×**, `XENO-SHARPE` **78.2×**, `XENO-OMP` **11.3×**, 100 % exact (8/8) | `XENOCODEX/xenocodex.txt` |
| `XENO-LAST-AUDIO` (4.37 h): checkpoints **211,269 → 128 (1,650×)**, cos 0.99997 (8/8) | `XENOCODEX/xenocodex.txt` |
| Integrity toolkit, CI-reproduced: K-of-N erasure coding (**1,000,000 B rebuilt from 4/6 shards**, heal after 2 corrupted shards), self-verifying archive (**74.47 %**), seekable sealed stream with exact search, Merkle **multiproof** (11 shared nodes for 3 leaves vs 12 separate siblings), dedup **delta patch 348 B for a 322,700 B revision (0.11 %)**, allocation-failure injection over **11 tools with 0 crash / 0 leaks**, portable verifier without SIMD | bahira/xeno integrity CI #50417542456 |

## What it is

- **A codec.** Subbotin range coder, six specialized modes (text, int32/f32
  arithmetic with the phi bijection, RGB MED, LZP+BWT+MTF, 8-lane tANS, SIMD v7),
  an entropy auto-router (XN27), and a hand-written x86-64 v7 block decoder.
- **A search engine.** Exact dual-bound pruning (`UB_box` / `UB_ball`) over 1M+
  vectors, with a compressed-domain mmap index that pages 4 KiB at a time.
- **A filesystem.** `XENO-OS`: an `LD_PRELOAD` shim on Linux, a `CreateFileW` IAT
  hook on Windows. Apps read `model.bin`; only `model.bin.xn27` exists on disk.

## Quick start

```bash
pip install xenocodec
```

```python
import torch, xenocodec
w = torch.randn(256, 256, dtype=torch.bfloat16)
packed = xenocodec.pack_bf16_storage(w)
restored = xenocodec.unpack_bf16_storage(packed, w.shape)
assert torch.equal(w.view(torch.uint16), restored.view(torch.uint16))
```

```bash
# CLI from the source tree (XENO-2765)
gcc -O3 -mavx2 -mbmi2 -mfma -fopenmp cli/xeno.c cli/xeno_bf16.c \
    usecases/part3/external/unified4k_selfspec.c \
    cli/miniz/miniz.c cli/miniz/miniz_tdef.c cli/miniz/miniz_tinfl.c -o xeno -lm

xeno c file      # compress  -> file.xn27
xeno d file.xn27 # decompress, bit for bit
xeno t file      # roundtrip proof (compress + decompress + memcmp)
xeno b file      # benchmark vs deflate -9
xeno r weights.bf16  # Unified-4K BF16 routing, bit-exact check, writes nothing
```

## Ecosystem

| Project | What |
|---|---|
| [`XENO-2765`](https://github.com/bahira/xeno) | Canonical repo: codec core, XPv4, VocabHorizon, OSFS, CUDA kernels, CLI |
| `xenocodec` | PyPI package: BF16 codec, compressed tensor container, VectorDB |
| `xeno-video` | Lossless screen-capture video, `.xv` |
| `xeno-osfs` | Transparent compressed filesystem |
| `xeno-zcomp` | GPR-only tANS compressor for the Linux `zram` path |
| `xeno-quantum` | Quantum-circuit simulation in compressed space |
| `xeno-photon` | Exact 1M-token attention (BVH `AABB∩Ball`) |
| `xeno-u` | Exact pruning, lossless codecs and algebraic verification for CPU inference |
| `xeno-lang` | XL: the XENO kernel language |
| `xpv4-*` | Exact retrieval family (ROCS, SHARPE, OMP, FGT, Hopfield, Plato, …) |

## Honest limits

- On 3 small files the CLI was **larger than miniz-9** (0.91x / 0.92x / 0.86x in
  `xeno/README.md`); on a 37 KB text it wins (1.04× here). It is file-dependent.
- A bare v7 block can expand to **~2.25×** in the worst case; the framed format
  avoids it by picking the smallest of {v7, v7e, raw} per block.
- BF16 compression is lossless on BF16 bits; float32 → BF16 is a projection.
- Video: screen content is the target; camera footage is ~35.9 % (x264rgb wins).
- PHOTON: the speedup comes with **destroyed recall of isolated needles**
  (cos vs ground truth 0.0251–0.1129).
- `xeno-zcomp`: the codec core is verified; `xeno` registers as a zram compressor
  and round-trips bit-exactly in a QEMU boot of our kernel (CI-reproduced), but the
  running WSL 6.18 kernel refuses out-of-tree modules on modversion CRCs.
- `xpv4-grain-audio` is granular audio research, not a lossless music codec.
- ZipNN: on Qwen2.5-0.5B the ratio ties (0.6664 vs 0.6661) but XENO compresses
  **~5.6× slower** (53.3 vs 296.6 MB/s), per
  `experiments/docs/I-04-zipnn-result.md`.
- `llama.cpp` hook: prefill parity, but generation `tg128` is **0.41×**.

## What is not done yet

The gaps, kept visible instead of hidden, with their status: see
[`docs/ROADMAP.md`](docs/ROADMAP.md) (top 10 must-have & missing),
[`docs/TOP10-NEXT-2026-12-18.md`](docs/TOP10-NEXT-2026-12-18.md) (10 new bets with
gates) and [`docs/BUILT-2026-12-18.md`](docs/BUILT-2026-12-18.md) for the latest work.
Short version: the `zram` backend is proven in a VM (bit-exact round-trip, reproduced
in CI) but not loadable in the running WSL kernel; the real-time player has its
drop-to-pace slice; the lossless audio prototype is bit-exact but still loses to FLAC
on real audio. PHOTON needle recall and `llama.cpp` generation speed are research;
cross-size KV bridge and large-batch WMMA decode are documented negatives.

## License

MIT.
