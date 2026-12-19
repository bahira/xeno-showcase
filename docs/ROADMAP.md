# Roadmap — Top 10 must-have & missing

Ranked by value / feasibility. Status is honest: `shipped`, `next`, `blocked`,
`research`, or `negative` (tried, documented as not working).

| # | Item | Why it matters | Status | Where |
|---|---|---|---|---|
| 1 | Reproducible CLI from source | A binary nobody can rebuild is a claim, not an artifact | **shipped** 2026-12-17: rebuilt from `XENO-2765`, same ratios (2.47× text, 66.53% BF16), `memcmp=OK` | `XENOCODEX/RAPPORT-VERIFICATION-CODECS.md` |
| 2 | One public hub (README + page) | The work is spread over ~60 repos; one entry point | **shipped** 2026-12-17 | this repo |
| 3 | CI validating the hub | Links and files must not rot | **shipped** in this commit (`.github/workflows/validate.yml`) | this repo |
| 4 | Kernel module for `zcomp` | The codec is verified, the glue is not written | **partial** 2026-12-18: `xeno` registers as a zram scomp and a real device round-trip is bit-exact in a QEMU boot of our kernel - `comp_algorithm: [lzo-rle] lzo xeno`, `RESULT: zram round-trip OK bit-exact (786432 bytes)`, `mm_stat` 388394 (49.4%) - reproduced in CI (run 50311205793, 34m36s). Not loadable into the running WSL kernel: its modversion CRCs are not reproducible off Microsoft's build farm | `xeno-zcomp/` |
| 5 | Real-time video player | The current player is a reference decoder, not playback | **slice** 2026-12-18 idle re-measure: live encode **57.2 fps with per-frame verification** (96.6 fps `--no-verify`, 98.8 fps + `--keyint 300`) on `data/screen.xv` - ~2-3x real time; earlier 18-24 fps numbers were taken under machine load | `xeno-video/video/player.py` |
| 6 | Dedicated lossless audio codec | Grain audio is lossy by design; the general CLI does wav at ~92.6% | **prototype, beats FLAC, now CI-tested** 2026-12-19: `XNA3` container carries the SHA-256 of the whole WAV; the decoder bounds-checks every read and verifies the rebuild before writing (truncated/corrupted streams rejected with expected/actual hashes). Per-block stereo mid/side with an exact L/R-vs-M/S choice (local 44 100-frame sines: identical channels 20.49% -> 10.41%, correlated 20.65% -> 11.17%, uncorrelated unchanged at 20.53%). `tests/xeno_audio_test.py` in CI under ASAN+UBSAN: 8/16/24-bit, mono/stereo, sine/speech/noise roundtrips bit-exact; allocation-injection clean on 47 sites. FLAC comparison skipped on the runner (no `flac` binary). Earlier: wins 7/8 real files (47.20% vs 49.00% on `test2.wav`), loses 0.27 pt on whisper `1.wav` | `xeno/tools/xeno_audio.c` |
| 7 | PHOTON: needle recall | Coarse pooling destroys isolated-needle recall (cos 0.0251–0.1129) | **research** | `xeno-photon/PAPER.md` |
| 8 | Cross-size KV bridge | Honest negative on 0.5B → 1.5B | **negative** (documented) | `XENO-2765/README.md` |
| 9 | `llama.cpp` generation speed | Prefill parity, but `tg128` is 0.41× | **research** - the hooks compile green in CI; the measured `tg128` gap stands | `XENO-2765/README.md` |
| 10 | Large-batch WMMA decode | 0.14× vs cuBLAS at B=256; unpack to FP16 scratchpad instead | **negative** (do not fuse) | `XENO-2765/README.md` |

Items 1–3 are done. 4 is built but not loaded into stock kernels, 5 has its
real-time slice, 6 is a bit-exact prototype that beats FLAC on 7/8 real files
and is now CI-tested with container integrity. 7–10 are research: two open
problems, two documented negatives that should not be re-attempted without new
evidence.

What blocks the rest, precisely: #4 needs a kernel whose modversion CRCs match
the module (only our own QEMU-booted build does; `xeno-zcomp`); #5 needs the
`xeno-video` player repo plus a display; #7 needs `xeno-photon` with a GPU and
real long-context workloads; #9 needs `llama.cpp` runtime on a GPU; #10 is a
documented negative. None of them can be moved from the `xeno` workspace alone.

Rule of the house: a number ships with its command and its raw output, or it
does not ship. `memcmp == 0` or it is not claimed.
