# Changelog

All notable changes to this showcase.

## Unreleased

- Docs: Top 10 #2 (multiproof, vdiff, probe, mini, log, OOM injection, stream
  search, ec heal) and a 25-idea follow-up list - `docs/TOP10-MUSTHAVES-2-2026-12-19.md`,
  `docs/TOP25-NEXT-2026-12-19.md`. One numbers-table row, CI-sourced:
  integrity run 50415159615 (multiproof 11 shared nodes for 3 leaves, heal
  42/84 K-subsets after 2 corrupted shards, 348 B delta patch for 322,700 B,
  allocation-failure injection over 11 tools with 0 crash/0 leaks, portable
  verifier without SIMD).
- Docs: Top 10 must-haves (integrity tools) implemented and CI-measured -
  `docs/TOP10-INTEGRITY-2026-12-18.md`. One numbers-table row, CI-sourced:
  erasure coding, self-verifying archive, sealed stream, Merkle proofs, XN27
  quota guard, split/join, dedup store + GC, byte-shuffle, all ASAN+UBSAN
  clean and XN27 bit-identical across gcc -O0/-O2/-O3 + clang -O2
  (bahira/xeno integrity CI run 50386917681).
- Numbers table: two CI-sourced rows - XPv4 attention reproduced by the
  xeno-photon `reproduce` workflow (371.1x at 1M, 17,997 q/s batch B=16,
  889.9 MiB peak, run 50366477355) and the XENO llama.cpp hooks compile
  check (bahira/xeno run 50361264807).
- Numbers table: CI-sourced row for the GF(2) repair tool (`xeno_repair`:
  4 holes x 256 candidates = 4.29e9 combinations recovered from a surviving
  CRC32 + SHA-256 in 1.24 ms, memcmp-exact, a false CRC preimage rejected by
  the built-in SHA-256, ASan/UBSan clean) and PTE adapters over a 0444 weight
  file (0 weight bytes modified, 5.8-7.1 us hot-switch) - bahira/xeno silicon
  CI run 50373860521.

## 0.3.0 — 2026-12-17

- Codec extracted to `xeno-zcomp/xt_tans.h`, shared by the kernel module and
  `xt_tans_test.c`: userspace proof ALL PASS on 5 corpora + edge sizes.
- `xeno_audio` gains LPC (Levinson-Durbin): real audio 64.17% (was 66.09%);
  split-plane residuals tried and reverted (worse).
- Hub verified: CI green, GitHub Pages built.

## 0.2.0 — 2026-12-17

- Roadmap items 4–6 worked on: `zcomp` kernel module (builds, not loaded),
  `--realtime` video player slice, `xeno_audio` lossless WAV prototype.
- Details and raw numbers: `docs/BUILT-2026-12-17.md`.
- `docs/ROADMAP.md` statuses updated honestly (partial / slice / prototype).

## 0.1.0 — 2026-12-17

- Initial public release: README, GitHub Page (`index.html`), MIT license.
- `docs/VERIFIED.md`: live ledger of six measurements on this machine
  (text 2.47×, 40.47% vs miniz-9, wav 1.08×, raw video 117.83×, mp4 1.00×,
  BF16 66.53% with `memcmp=OK`).
- `docs/ROADMAP.md`: top 10 must-have & missing, with honest statuses.
- CI validating local links and required files.
