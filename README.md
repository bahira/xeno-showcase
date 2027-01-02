<div align="center">

# `xeno-showcase`

**Public XENO Ecosystem Showcase — Bit-Exact Lossless Compression, Exact Search & Transparent Compressed VFS**

[![validate](https://github.com/bahira/xeno-showcase/actions/workflows/validate.yml/badge.svg)](https://github.com/bahira/xeno-showcase/actions/workflows/validate.yml)
[![GitHub Pages](https://img.shields.io/badge/GitHub%20Pages-Live%20Showcase-22c55e?logo=github)](https://bahira.github.io/xeno-showcase/)
[![PyPI xenocodec](https://img.shields.io/pypi/v/xenocodec?color=3fb950&label=PyPI%20xenocodec)](https://pypi.org/project/xenocodec/)
[![C99](https://img.shields.io/badge/C-C99-blue.svg)](https://github.com/bahira/xeno)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Ko-fi](https://img.shields.io/badge/Support-Ko--fi-ff5e5b?logo=ko-fi&logoColor=white)](https://ko-fi.com/bahira)

**[Live Showcase (`bahira.github.io/xeno-showcase`)](https://bahira.github.io/xeno-showcase/)** · **[Live Run Ledger](#measured-here-live-17122026)** · **[Architecture](#architecture)** · **[Quickstart](#quick-start)** · **[Honest Limits](#honest-limits)** · **[Observatory (20 Sites)](#xeno-20-site-ecosystem-observatory)**

![XENO showcase](assets/hero.svg)

</div>

---

If a stream is compressible, encode it once, **bit-exactly** (`memcmp == 0`). If it is searchable, prune it with **exact dual bounds** instead of approximations. If it is a file, let unmodified apps read it unchanged while it stays compressed on disk. Every number below is either measured here with its command, or quoted from a repository document with its exact path.

## Architecture

```mermaid
flowchart LR
    IN["Weights / Text / Video / Vectors"] --> C["XN27 / Unified-4K Codec<br/>memcmp == 0"]
    IN --> S["XPv4 Exact Dual-Bound Search<br/>UB_box ∩ UB_ball · 0 misses"]
    IN --> V["XENO-OS VFS & XVM v1–v6<br/>LD_PRELOAD · Win32 IAT"]
    C --> OUT["Verified Outputs<br/>(docs/VERIFIED.md)"]
    S --> OUT
    V --> OUT
```

## Measured Here (Live, 17/12/2026)

Binary: `xeno.exe` (`210,549 B`, SHA-256 `F82D89B1…963B030`), single run each. Full stdout in [`docs/VERIFIED.md`](docs/VERIFIED.md).

| Input | Size | Command | Result |
| :--- | ---: | :--- | :--- |
| `xenocodex.txt` (text) | `37,843 B` | `xeno t` | Round-trip **bit-exact**, ratio **`2.47×`** |
| `xenocodex.txt` vs `miniz-9` | `37,843 B` | `xeno b` | **`40.47%`** vs `42.11%` → XENO **`1.04×` smaller** |
| `reference.wav` (audio) | `19,500 B` | `xeno t` | **Bit-exact**, ratio **`1.08×`** (`~92.6%`) |
| `clip2.rgb` (raw video frames) | `6,912,000 B` | `xeno t` | **Bit-exact**, ratio **`117.83×`** (`~0.85%`) |
| `clip1.mp4` (already compressed) | `237,433 B` | `xeno t` | **Bit-exact**, ratio **`1.00×`** |
| `emb.bf16` (1M BF16 weights) | `1,048,576` weights | `xeno r` | Unified-4K **`66.53%`**, `memcmp=OK` |

## The Big Documented Numbers

Quoted from repository documents (not re-run in this repo). Each row names its source.

| Result | Source |
| :--- | :--- |
| `Qwen4-35B-A3B` checkpoint: **`113.65 GB → 75.38 GB` (`−33.7%`)**, `33/33` shards `memcmp == 0`, `186–340×` faster encode than `lzma-9` | `xeno/README.md` |
| Gaussian `BF16` weights: **`66.17%`** vs `zlib-9` `79.46%` / `lzma` `71.76%`, close to **`65.38%`** Shannon bound | `xenocodec/README.md` |
| Exact out-of-core Top-K: **`314×` less RAM** (`0.88 MiB` for 1M vectors), **`0` recall misses** | `xeno/README.md` |
| 1M-token exact attention (`XENO-PHOTON`): **`16.01×`** latency, **`16.0×`** KV footprint, **`256.1×`** throughput-per-memory | `xeno-photon/PAPER.md` |
| Screen video: **`3.60%` of raw at `45 fps`** vs `FFV1` `16.2%` / `utvideo` `26.6%` (`~4.5×` smaller than `FFV1`), bit-exact | `xeno-video/README.md` |
| Compressed-space CFD: **`8 GiB` logical in `32.8 MiB` RSS** (`×249.5`), `memcmp == 0` | `xeno-papers/XENO_PAPER_CODEX_v2.md` |
| CUDA T4 fused `VocabHorizon`: **`50.17×`**, `99.79%` pruned, `Match=TRUE` | `xeno/README.md` |
| 20-qubit Hadamard circuit: **`1.5 KiB`** compressed state vs `8 MiB` | `xeno-quantum/README.md` |
| `XENO-ROCS` **`205.0×`**, `XENO-SHARPE` **`78.2×`**, `XENO-OMP` **`11.3×`**, `100%` exact (`8/8`) | `XENOCODEX/xenocodex.txt` |
| `XENO-LAST-AUDIO` (`4.37 h`): checkpoints `211,269 → 128` (`1,650×`), `cos 0.99997` (`8/8`) | `XENOCODEX/xenocodex.txt` |
| Integrity toolkit, CI-reproduced: K-of-N erasure coding (`1,000,000 B` rebuilt from `4/6` shards, heal after `2` corrupted), self-verifying archive (`74.47%`), seekable sealed stream with exact search, Merkle multiproof (`11` shared nodes for `3` leaves vs `12`), dedup delta patch `348 B` for `322,700 B` (`0.11%`), OOM injection over `11` tools (`0` crash / `0` leaks), portable verifier without SIMD | `bahira/xeno` integrity CI `#50417542456` |

## Quick Start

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
# CLI from the canonical source tree (bahira/xeno)
gcc -O3 -mavx2 -mbmi2 -mfma -fopenmp cli/xeno.c cli/xeno_bf16.c \
    usecases/part3/external/unified4k_selfspec.c \
    cli/miniz/miniz.c cli/miniz/miniz_tdef.c cli/miniz/miniz_tinfl.c -o xeno -lm

xeno c file          # compress -> file.xn27
xeno d file.xn27     # decompress, bit for bit
xeno t file          # roundtrip proof (compress + decompress + memcmp)
xeno b file          # benchmark vs deflate -9
xeno r weights.bf16  # Unified-4K BF16 routing, bit-exact check, writes nothing
```

## Honest Limits

- On 3 small files the CLI was **larger than `miniz-9`** (`0.91×` / `0.92×` / `0.86×` in `xeno/README.md`); on a 37 KB text it wins (`1.04×` here). It is file-dependent.
- A bare `v7` block can expand to **`~2.25×`** in the worst case; the framed format avoids it by picking the smallest of `{v7, v7e, raw}` per block.
- `BF16` compression is lossless on `BF16` bits; `float32 → BF16` is a projection.
- Video: screen content is the target; camera footage is `~35.9%` (`x264rgb` wins).
- `PHOTON`: speedup comes with **destroyed recall of isolated needles** (`cos` vs ground truth `0.0251–0.1129`).
- `xeno-zcomp`: codec core verified and `zram` round-trips bit-exactly in a QEMU boot (CI-reproduced), but the running WSL `6.18` kernel refuses out-of-tree modules on modversion CRCs.
- `xpv4-grain-audio` is granular audio research, not a lossless music codec.
- `ZipNN`: on `Qwen2.5-0.5B` ratio ties (`0.6664` vs `0.6661`) but XENO compresses **`~5.6×` slower** (`53.3` vs `296.6 MB/s`, per `experiments/docs/I-04-zipnn-result.md`).
- `llama.cpp` hook: prefill parity, but generation `tg128` is **`0.41×`**.
- Consolidation note: `xeno-u`, `xnt-gpu`, and `xeno-kv` are **archived and consolidated into [`bahira/xeno`](https://github.com/bahira/xeno)**; `xeno-2765` was renamed `xeno`.

## What Is Not Done Yet

See [`docs/ROADMAP.md`](docs/ROADMAP.md), [`docs/TOP10-NEXT-2026-12-18.md`](docs/TOP10-NEXT-2026-12-18.md), and [`docs/BUILT-2026-12-18.md`](docs/BUILT-2026-12-18.md). Short version: `zram` is proven in a VM but not loadable in WSL; the lossless audio prototype is bit-exact but loses to FLAC on real audio; PHOTON needle recall and `llama.cpp` generation speed are research; cross-size KV bridge and large-batch WMMA decode are documented negatives.

## XENO 20-Site Ecosystem Observatory

| Repository | Layer | Live GitHub Pages |
| :--- | :--- | :--- |
| **[`bahira/bahira.github.io`](https://github.com/bahira/bahira.github.io)** | Central Silicon Studio Hub (14 zero-import WASMs) | **[bahira.github.io](https://bahira.github.io/)** |
| **[`bahira/xeno`](https://github.com/bahira/xeno)** | Lossless `BF16`, `DS41-Fast`, `SimpleLoop` `LoopKV`, CUDA *(incl. archived `xeno-u`)* | **[bahira.github.io/xeno](https://bahira.github.io/xeno/)** |
| **[`bahira/xeno-lang`](https://github.com/bahira/xeno-lang)** | `XL v2.7.0` (`XENO-MIND`, 12-tool `xl-mind-mcp` incl. `xl_mind_plan_se3`, `xl_mind_check_xl` + `smithery.yaml`, `xeno_qubo_bnb.wasm` `10,058 B` 0-import `SIMD128`, `xeno_se3_planner.wasm` `12/12` certified `K=500` `ortho=6.84e-15`, `111` Lean 4.16.0 thms `0 sorry/0 axiom`, `dice_bole.xl` + `anchorkv_dp.xl`, Ed25519 verifier) | **[bahira.github.io/xeno-lang](https://bahira.github.io/xeno-lang/)** · **[QUBO](https://bahira.github.io/xeno-lang/xeno_qubo_solver.html)** · **[SE(3)](https://bahira.github.io/xeno-lang/xeno_se3_planner.html)** · **[PoT v2 Demo](https://bahira.github.io/xeno-lang/xeno_mind_demo.html)** · **[Verifier](https://bahira.github.io/xeno-lang/xeno_receipt_verifier.html)** |
| **[`bahira/xeno-osfs`](https://github.com/bahira/xeno-osfs)** | Transparent VFS (`LD_PRELOAD` / Win32 IAT) & `XVM v1`–`v6` | **[bahira.github.io/xeno-osfs](https://bahira.github.io/xeno-osfs/)** |
| **[`bahira/SpearVM`](https://github.com/bahira/SpearVM)** | CPU SIMD math, `SPUR-TERNLOG` W^X JIT, DFlash2 & LFlash | **[bahira.github.io/SpearVM](https://bahira.github.io/SpearVM/)** |
| **[`bahira/xeno-browser`](https://github.com/bahira/xeno-browser)** | `v8.0.0` auto-hybrid browser, `PDF-SHIELD`, `GSUB-SHIELD`, `XMVP` | **[bahira.github.io/xeno-browser](https://bahira.github.io/xeno-browser/)** |
| **[`bahira/kernel-forge`](https://github.com/bahira/kernel-forge)** | Exact Bernstein minimax proofs, `KILO-PDF`, `S1` | **[bahira.github.io/kernel-forge](https://bahira.github.io/kernel-forge/)** |
| **[`bahira/xeno-kernel`](https://github.com/bahira/xeno-kernel)** | Bare-metal UEFI x86-64 microkernel (QEMU/OVMF) | **[bahira.github.io/xeno-kernel](https://bahira.github.io/xeno-kernel/)** |
| **[`bahira/Vaektor`](https://github.com/bahira/Vaektor)** | SE(3) `exp`/`log`/6×6 Jacobian (`MIT`) | **[bahira.github.io/Vaektor](https://bahira.github.io/Vaektor/)** |
| **[`bahira/omega-inference`](https://github.com/bahira/omega-inference)** | Exact integer decision certs + `S3` router (`Apache-2.0`) | **[bahira.github.io/omega-inference](https://bahira.github.io/omega-inference/)** |
| **[`bahira/xeno-jepa`](https://github.com/bahira/xeno-jepa)** | BF16 JEPA + `S4` block-SO(3) + `S5` certified rollouts | **[bahira.github.io/xeno-jepa](https://bahira.github.io/xeno-jepa/)** |
| **[`bahira/xeno-video`](https://github.com/bahira/xeno-video)** | `.xv v2` (`I-LZ`/`P-LZ`), `XSV1 v2`, `S6` GF(2) self-healing | **[bahira.github.io/xeno-video](https://bahira.github.io/xeno-video/)** |
| **[`bahira/xeno-db`](https://github.com/bahira/xeno-db)** | Columnar OLAP + `S7` exact `TOP-K` + `S8 PLATO-DB` | **[bahira.github.io/xeno-db](https://bahira.github.io/xeno-db/)** |
| **[`bahira/superspear`](https://github.com/bahira/superspear)** | Symbolic regression (`spear-kernels` `1.12.2`, `143` tasks/kernels / `79` fast slots, `18` MCP tools) + PULSE v2 | **[bahira.github.io/superspear](https://bahira.github.io/superspear/)** |
| **[`bahira/experiments`](https://github.com/bahira/experiments)** | Open lab & Paper 1 track (`TMLR`/`ICML 2027`) | **[bahira.github.io/experiments](https://bahira.github.io/experiments/)** |
| **[`bahira/xeno-showcase`](https://github.com/bahira/xeno-showcase)** | Public showcase — every claim with raw command/stdout | **[bahira.github.io/xeno-showcase](https://bahira.github.io/xeno-showcase/)** |
| **[`bahira/xeno-audit-cli`](https://github.com/bahira/xeno-audit-cli)** | Readiness audit & receipt-grounding hard-veto CLI | **[bahira.github.io/xeno-audit-cli](https://bahira.github.io/xeno-audit-cli/)** |
| **[`bahira/xeno-arch`](https://github.com/bahira/xeno-arch)** | `XIB-v4` breakthroughs B1–B9 (`MIT`) | **[bahira.github.io/xeno-arch](https://bahira.github.io/xeno-arch/)** |
| **[`bahira/xeno-olap-wasm`](https://github.com/bahira/xeno-olap-wasm)** | Browser-native compressed columnar OLAP WASM | **[bahira.github.io/xeno-olap-wasm](https://bahira.github.io/xeno-olap-wasm/)** |
| **[`bahira/xpv4-quantum-d128`](https://github.com/bahira/xpv4-quantum-d128)** | Exact Pauli-Z ground state & Gibbs (`MIT`) | **[bahira.github.io/xpv4-quantum-d128](https://bahira.github.io/xpv4-quantum-d128/)** |
