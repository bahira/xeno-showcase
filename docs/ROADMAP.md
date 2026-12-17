# Roadmap — Top 10 must-have & missing

Ranked by value / feasibility. Status is honest: `shipped`, `next`, `blocked`,
`research`, or `negative` (tried, documented as not working).

| # | Item | Why it matters | Status | Where |
|---|---|---|---|---|
| 1 | Reproducible CLI from source | A binary nobody can rebuild is a claim, not an artifact | **shipped** 2026-12-17: rebuilt from `XENO-2765`, same ratios (2.47× text, 66.53% BF16), `memcmp=OK` | `XENOCODEX/RAPPORT-VERIFICATION-CODECS.md` |
| 2 | One public hub (README + page) | The work is spread over ~60 repos; one entry point | **shipped** 2026-12-17 | this repo |
| 3 | CI validating the hub | Links and files must not rot | **shipped** in this commit (`.github/workflows/validate.yml`) | this repo |
| 4 | Kernel module for `zcomp` | The codec is verified, the glue is not written | **blocked**: needs a kernel build tree + module headers, not on this machine | `xeno-zcomp/README.md` |
| 5 | Real-time video player | The current player is a reference decoder, not playback | **next** (large) | `xeno-video/video/player.py` |
| 6 | Dedicated lossless audio codec | Grain audio is lossy by design; the general CLI does wav at ~92.6% | **next** | `xpv4-grain-audio`, `cli/xeno.c` |
| 7 | PHOTON: needle recall | Coarse pooling destroys isolated-needle recall (cos 0.0251–0.1129) | **research** | `xeno-photon/PAPER.md` |
| 8 | Cross-size KV bridge | Honest negative on 0.5B → 1.5B | **negative** (documented) | `XENO-2765/README.md` |
| 9 | `llama.cpp` generation speed | Prefill parity, but `tg128` is 0.41× | **research** | `XENO-2765/README.md` |
| 10 | Large-batch WMMA decode | 0.14× vs cuBLAS at B=256; unpack to FP16 scratchpad instead | **negative** (do not fuse) | `XENO-2765/README.md` |

Items 1–3 are done. 4 is blocked by the environment. 5–6 are engineering next.
7–10 are research: two are open problems, two are documented negatives that
should not be re-attempted without new evidence.

Rule of the house: a number ships with its command and its raw output, or it
does not ship. `memcmp == 0` or it is not claimed.
