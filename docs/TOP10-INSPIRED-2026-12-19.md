# Top 10 must-haves inspired by brainlab + experiments (2026-12-19)

Disjoint from `TOP10-NEXT-2026-12-18.md` (codec/product bets) and from the SSS Top 25
(infra): these are the *method* and *kernel* items worth importing from the two sibling
labs, each with its source, the block it plugs into, a falsifiable gate, an effort
estimate (S/M/L) and the risk that could kill it. A number ships with its command and
raw output, or it does not ship.

## 1. Certified eval gate for every claim

- **What:** a decision gate that certifies "A beats B" on exact integer margins
  (`omega-inference` certificate) and falls back to a paired bootstrap - and never
  certifies the noise regime. brainlab measured 100% certificate correctness when it
  fires (1 error in 800), 25-40% abstention, and bootstrap under-coverage at small n
  (88.8% at n=8 for a 95% target).
- **Source:** `brainlab/gate.py`, `calib_gate.py` (`docs/FINDINGS.md` #1).
- **Plugs into:** `docs/data/claims_2026-12-18.json` + `tests/test_bench_regression.py`:
  a claim becomes TRUE only with a certificate or a bootstrap CI, else UNVERIFIABLE.
- **Gate:** on the existing 12 claims, measure certificate coverage and the
  false-positive rate (must be 0 in the certified regime).
- **Effort:** M. **Risk:** many of our claims are single-deterministic numbers
  (bit-exact), where the gate adds nothing - apply it only to noisy ones.

## 2. Power table before any eval decision

- **What:** exact McNemar power study - how many prompts are needed to detect a
  refusal/accuracy change. Measured: 8 prompts give 0.1% power for a 20% effect,
  1.1% for 30%; 40 prompts give 83.8% for 20%. "Benchmark on 8 prompts" has no
  statistical power.
- **Source:** `brainlab/power.py` (`docs/FINDINGS.md` #2).
- **Plugs into:** the eval/ablate guidance and the n=40 default already used in the
  ablation work; every eval doc states its n and its power.
- **Gate:** `power.py` reproduces the published table (8 -> 0.1%, 40 -> 83.8%) and the
  table is quoted in the eval guide.
- **Effort:** S. **Risk:** none - it is a pure calculation.

## 3. Controls harness as a pytest

- **What:** the three controls every measured claim should pass - noise floor,
  dimension-permutation control, bit-for-bit determinism - packaged as tests.
- **Source:** `brainlab/controls.py`.
- **Plugs into:** `tests/` next to `test_bench_regression.py`, applied to at least two
  claim families (int8 PPL, bf16 ratio).
- **Gate:** 3 controls run in CI, each printing its measured floor; a claim that does
  not move outside its control is marked noise.
- **Effort:** S. **Risk:** some controls need the model - gate them behind the
  existing local-only markers.

## 4. Docs generated from the claims JSON (no hand-written numbers)

- **What:** every headline number lives once, in a validated JSON artifact, and the
  tables are generated from it - never typed by hand. Drift fails CI.
- **Source:** `brainlab/artifacts.py` + `report.py` ("docs/REPORT.md is generated
  from them, never hand-written").
- **Plugs into:** `claims_2026-12-18.json` is already the source; add a generator for
  the showcase tables and a `--check` mode in CI.
- **Gate:** the current tables regenerate byte-identical from the manifest, and a
  deliberate edit of the JSON makes CI fail.
- **Effort:** M. **Risk:** the manifest must grow to cover every headline number
  first (that is #20 of the Top 25, still partial).

## 5. XPv4 election fix + regression set

- **What:** never seed the final election with the quantized max (`m_best` is a
  biased upper estimate - the winner's curse: the int8 error at the winner is always
  positive, +0.5 to +2.0, so no constant offset can fix it). Rescore a top-K
  shortlist exactly in FP32. Measured: 4/16 hits int8-only -> 16/16 with the fix at
  5.6x vs FP32 (dlogZ 6e-5).
- **Source:** `experiments/xpv4/xp_d128_gqa.c`, `docs/goal/I-09-xpv4-real-data.md`,
  `docs/M02-int8-probe.md`.
- **Plugs into:** the XPv4 kernels used by `xeno-photon`; a regression test on the
  committed npz.
- **Gate:** 16/16 hits vs brute-force FP32 at B=16 with dlogZ < 1e-4, guarded by a
  test that fails on regression.

- **Effort:** S if we port the existing C, M if we re-derive it. **Risk:** K=16 gave
  0/16 on a second dataset - see #6.

## 6. Two-dataset rule (and a bound) for any int8-exactness claim

- **What:** the top-K shortlist was exact on one dataset and 0/16 on another; the
  worst-case bound tau = 22-26 per token means ~44% of tokens would need exact
  rescoring, so exactness at int8 cost is not provable, only measurable. Any such
  claim must report >= 2 datasets and the computed bound.
- **Source:** `experiments/docs/M02-int8-probe.md` (K=10: 15/16, K=12: 16/16, K=16
  on a second dataset: 0/16).
- **Plugs into:** the XPv4 docs and any future int8 claim.
- **Gate:** both datasets reported with hit counts and the bound, and the claim text
  scoped to "measured, not proven".
- **Effort:** S. **Risk:** none - it is a reporting rule.

## 7. BF16 ratio model as an archived claim

- **What:** `ratio = P*(0.5 + H/16 + 0.0031 + 1.5p)` predicts all 11 measured
  sources within 0.0011; the familiar ~2/3 is the BF16 format, not the model (raw
  fp16: 1.0005). The E8 sweep shows the ratio ranges 0.5031-1.2991 (mean 0.6922)
  outside LLM weights.
- **Source:** `experiments/docs/E8-ratio-invariance.md`, `bench/e08_ratio_invariance.py`.
- **Plugs into:** the claims manifest - add the model and its residuals.
- **Gate:** our own compressed sources reproduce the prediction within 0.002.
- **Effort:** S. **Risk:** the model may not cover XENO's non-BF16 modes (v7e, raw).

## 8. Baseline parity in CI (never a stale baseline)

- **What:** run XENO, zstd-19, lzma-9 and ZipNN on the *same* checkpoint in CI and
  publish the four ratios together. Measured: XENO 0.6664 vs zstd 0.7714 vs lzma
  0.7078 - but ZipNN ties on ratio (0.6661) and is faster, so the claim is scoped to
  zstd/lzma, never to "beats everything".
- **Source:** `experiments/.github/workflows/compress.yml` + `zipnn.yml`,
  `docs/MUST-HAVES.md` (M-04).
- **Plugs into:** a new `bench-baselines.yml` in `bahira/xeno`.
- **Gate:** one green run with all four ratios in one artifact, and the README claim
  wording matches it.
- **Effort:** S. **Risk:** HF download flakiness (retry), ZipNN wheel availability.

## 9. XENO_Q6 bit-allocation audit

- **What:** re-measure the Q6 format honestly: at equal bit budget, XENO_Q6 shows
  10.96% (gaussian) / 35.80% (outliers) relative L2 error vs 2.19% / 3.49% for 6
  bits with a per-block scale; the cause is the bit split (4 exponent, 1 mantissa),
  not the escape path (0.02-0.07% of weights).
- **Source:** `brainlab/docs/FINDINGS.md` #3 (audit).
- **Plugs into:** `usecases/xeno_q6q8/` and `XENO_Q6_AVX2_PACK.md`.
- **Gate:** re-run on the current format; either halve the L2 error at the same
  bits or document the allocation as a deliberate trade-off.
- **Effort:** M. **Risk:** it may be a deliberate trade-off (exponent range vs
  precision) - then the finding is documentation, not a fix.

## 10. pshufb LUT in the llama.cpp integration

- **What:** port the Q8 LUT from `i32gather` to `pshufb` in the integrated kernel:
  1.48x, bit-identical (0.66 -> 0.98 Gweight/s). Our `usecases/xeno_q6q8/ingemv.c`
  already does `pshufb` - the slow path is in the llama.cpp integration
  (`xeno_ggml_types.h`).
- **Source:** `brainlab/bench-pshufb.patch`, `bench-q8dot.c`.
- **Plugs into:** `xeno-llamacpp` / `integrations/llama.cpp`.
- **Gate:** 1.48x on the integrated kernel with bit-identical output.
- **Effort:** S. **Risk:** the integration pins an older ggml layout - the patch may
  not apply cleanly.

## Status (2026-12-19)

- **#1 certified gate:** ported to `xeno/scripts/certified_gate.py` (dependency-free
  worst-case certificate + bootstrap); demo certifies both clear wins and never the
  noise regime. Calibration coverage on real claims still unmeasured.
- **#2 power table:** done - `xeno/scripts/power.py` reproduces the published table
  (n=8 -> 0.1% at 20%, n=40 -> 83.8%).
- **#3 controls:** partial - the codec determinism control (two runs identical) runs
  in CI; noise-floor and permutation controls still need a model.
- **#4 generated docs:** done - `xeno/docs/data/CLAIMS.md` is generated from the
  manifests and CI fails on drift.
- **#5/#6 XPv4:** re-measured in CI (run 50413302861): int8-only stays 4/16 at every
  T, quality (cos, dlogZ) is invariant in T; the election fix itself is not ported yet.
- **#7 ratio model:** data refreshed by CI run 50413306956 - 28 sources, mean 0.7230
  (bf16 0.6906, fp16 raw 0.8726 with a 1.0005 expansion, fp16->bf16 0.6219).
- **#9 Q6 audit:** measured (`xeno/docs/Q6-AUDIT-2026-12-19.md`) - the 3e+2m
  redistribution is worse (29.4% vs 11.8% mean relative L2, escapes x100); the
  4e+1m split is documented as the better trade-off.

## Ranking by value / feasibility
1. **Do now (S):** #2 power table, #3 controls, #6 two-dataset rule, #7 ratio model -
   cheap, and they harden every future claim.
2. **Next (S/M):** #1 certified gate, #5 XPv4 election, #8 baseline parity, #10 pshufb.
3. **Measure first (M):** #9 Q6 audit, #4 generated docs (needs the manifest to grow
   first).

Considered and left: the quantum simulator ports (`gibbs_pauli`, `sparse_qsim` - already
in `xeno-quantum`), the dual-bound pruning index (`experiments` J-03 is a measured
negative: 6.8-16.6x slower than brute force), the science seeds and `sft/` plan.
