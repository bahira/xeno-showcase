# VERIFIED

Every claim in this file was produced by a command on this machine, on
2026-12-17, and its raw stdout is pasted below. Anything not here has not been
verified here.

## Environment

- Binary: `%USERPROFILE%\Documents\xen0\build\codec\xeno.exe`
- Size: 210,549 B · SHA256 `F82D89B10C4C1AB49D63D06390ACBF88703C8D1F678562CB2455D39D7963B030`
- Rebuild from `xeno` (formerly `XENO-2765`) sources (gcc 15.2 MinGW, `-DUNIFIED4K_LIB`): `BUILD OK`,
  same ratios and same Unified-4K result as the shipped binary. Decode throughput
  differed (0.9 vs 19.0 MiB/s): ratios transfer, speeds do not.

## Raw stdout

```text
C:\> xeno t xenocodex.txt
aller-retour : OK bit-exact | dec 19.0 MiB/s | ratio 2.47x

C:\> xeno b xenocodex.txt
xenocodex.txt : 37843 o
  XENO   : 15316 o (40.47%) mode 4 (bwt-lzp)  enc 8.5 MiB/s dec 26.1 MiB/s  [bit-exact]
  miniz9 : 15936 o (42.11%)  enc 18.8 MiB/s dec 173.0 MiB/s
  ratio XENO/miniz : 1.04x

C:\> xeno t reference.wav
aller-retour : OK bit-exact | dec 191.3 MiB/s | ratio 1.08x

C:\> xeno t clip2.rgb
aller-retour : OK bit-exact | dec 72.7 MiB/s | ratio 117.83x

C:\> xeno t clip1.mp4
aller-retour : OK bit-exact | dec 1384.9 MiB/s | ratio 1.00x

C:\> xeno r emb.bf16
emb.bf16 : 1048576 poids BF16 -> Unified-4K 66.53% (Top7=0 v7=0 v6=256) | memcmp=OK | enc 0.08 GB/s dec 0.52 GB/s
```

## Limits of this ledger

- One run per file; no repeats, no confidence intervals.
- Ratios are exact (deterministic codec). Speeds depend on this machine and are
  not reproduced.
- `clip1.mp4` is already compressed: 1.00x is the expected ceiling, not a win.
- The source files are local copies; their own origin is not verified here.
