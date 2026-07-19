# Experimental integration: Bonsai 27B Q1_0

This directory documents the project validation of the official binary
Bonsai 27B model on the maintainer-tested GTX 1060 6 GB platform.

## Status

- Validation status: Maintainer tested
- Evidence maturity: Reproduced
- Primary evidence category: Runtime profile
- Primary objective: platform compatibility and minimum viable loading
- Runtime source: upstream `ggml-org/llama.cpp`
- Runtime revision: `657e01125aa49577a62a5531fde24cbcc007006d`
- Documented build: `10001`
- Backend: CUDA
- CUDA architecture: `61`
- Hardware target: NVIDIA GeForce GTX 1060 6 GB
- Repository workflow used: Yes
- Source submission: Not applicable

The recorded evidence establishes successful CUDA loading, controlled and
reproduced throughput, context 4096 viability, repeated cold starts, and a
persistent single-slot session on the documented maintainer system. It does
not establish explicit full-offload proof, an OOM boundary, concurrent or
multi-user service, long-duration uptime, broad coding competence, or support
for every Pascal GPU.

## Model identity

- Repository: `prism-ml/Bonsai-27B-gguf`
- Filename: `Bonsai-27B-Q1_0.gguf`
- SHA-256: `17ef842e47450caeb8eaa3ebfbbab5d2f2278b62b79be107985fb69a2f819aa0`
- Reported file size: approximately 3.8 GB
- Format: GGUF Q1_0_g128, binary weights with FP16 group scaling
- Base model: Qwen3.6-27B
- Architecture: Dense hybrid attention, approximately 75% linear attention and
  25% full attention
- Reported parameters: approximately 27.3B language-model parameters, plus an
  optional vision component that is not used here
- Licence: Apache-2.0

The download URL currently follows the model repository's `main` branch, but
the expected SHA-256 fixes the accepted file content. A changed upstream file
will fail verification instead of being silently accepted.

The optional vision projector and DSpark drafter are deliberately excluded
from the first validation.

## Why the project pin is used first

The project reference revision already contains the upstream Q1_0 tensor type,
Qwen3.5/Qwen3.6 hybrid architecture support, and merged CUDA Q1_0 support.
Using the existing pin changes only the model and experimental runtime
configuration.

A Prism ML fork or another upstream revision should be introduced only after a
specific, recorded failure demonstrates that the reference build is
insufficient.

## Maintained experimental configuration

```text
GPU layers:       99
Context:          4096
Flash Attention:  off
Batch:            128
Micro-batch:      64
Prediction:       256 tokens
Reasoning:        off
Reasoning budget: 0
Single turn:      yes
Temperature:      0.7
Top-p:            0.95
Top-k:            20
```

The maintained profile now defaults to context 4096 after short, long-prompt,
and controlled `pp3584+tg64` validation. Context 2048 remains a conservative
override for systems with heavier competing VRAM use. The evidence records 99
GPU layers requested, but does not claim explicit proof of complete offload.

## Download

```bash
./scripts/download-bonsai-27b "$HOME/models/bonsai-27b"
```

The script supports resuming an interrupted download and verifies SHA-256
before exposing the final filename.

## First smoke test

Build or confirm the existing reference image:

```bash
./scripts/build
```

Record host and free-VRAM evidence:

```bash
./scripts/check-host
nvidia-smi
```

Run the smoke test and preserve the complete output:

```bash
./scripts/smoke-bonsai-27b \
  "$HOME/models/bonsai-27b/Bonsai-27B-Q1_0.gguf" \
  2>&1 | tee bonsai-27b-smoke.log
```

The first run must establish:

1. the model hash matches;
2. the pinned runtime starts;
3. the GGUF architecture and Q1_0 tensors are recognized;
4. CUDA selects the GTX 1060;
5. offload and memory allocation are reported;
6. text generation either completes or fails with a preserved reason.

## Initial maintainer result

The initial runtime validation completed successfully on 2026-07-19 with the desktop active.

Observed facts:

- model SHA-256 verification passed;
- upstream `llama.cpp` build `10001` at revision `657e0112` loaded the model;
- the runtime identified the model as `Q1_0` and text-only;
- the 2048-context configuration generated a complete two-paragraph response;
- the process exited cleanly with status `0`;
- no OOM, crash, unknown tensor, unknown architecture, or CUDA kernel error was observed;
- prompt processing was 52.1 tokens/s for this interactive smoke-test prompt;
- generation was 9.9 tokens/s;
- process VRAM stabilized at approximately 3830 MiB;
- total GPU memory before the run was 1348 MiB of 6144 MiB with the desktop active.

These throughput values are interactive observations, not a controlled `llama-bench` result. Full offload, CPU-fallback exclusion, load time, repeated-request stability, and the OOM boundary remain to be measured explicitly.

See the normalized runtime profile in
[`runtime-profile.md`](../../results/maintainer/nvidia/pascal/gtx-1060-6gb/bonsai-27b-q1_0/runtime-profile.md).

## Controlled benchmark

The initial controlled `llama-bench` run completed successfully on 2026-07-19
with the desktop active and five repetitions per workload.

| Test | Result |
|---|---:|
| `pp512` | 111.48 ± 0.45 tokens/s |
| `tg128` | 9.50 ± 0.16 tokens/s |

The benchmark used CUDA, 99 GPU layers, Flash Attention off, context 2048,
batch 128, and micro-batch 64. Peak observed total GPU memory use was 5540 MiB,
leaving a minimum of 526 MiB free. The maximum observed temperature was 78 °C.

This is controlled benchmark evidence, not a capability or quality
assessment. The baseline result was reproduced in a separate session and is
therefore recorded with evidence maturity `Reproduced`.

See
[`benchmark.md`](../../results/maintainer/nvidia/pascal/gtx-1060-6gb/bonsai-27b-q1_0/benchmark.md).

## Validated 4096-token context

The maintained experimental profile now defaults to context 4096.

Validation completed with the desktop active:

- short instruction-following generation: pass;
- long prompt processing: pass;
- controlled `pp3584+tg64`: 87.67 ± 0.86 tokens/s across three repetitions;
- exit status: `0`;
- OOM, crash, or CUDA error: none observed.

Context 2048 remains the conservative override for environments with heavier
competing VRAM use.

The baseline benchmark was also reproduced in a second session:

| Test | First session | Second session |
|---|---:|---:|
| `pp512` | 111.48 ± 0.45 | 111.22 ± 0.48 |
| `tg128` | 9.50 ± 0.16 | 9.60 ± 0.13 |

## Repeated cold-start stability

Five consecutive smoke-test runs completed with the maintained 4096-token
profile:

- successful runs: 5/5;
- exit status: `0` for every run;
- mean prompt processing: 49.78 tokens/s;
- mean generation: 9.46 tokens/s;
- generation range: 8.8–9.8 tokens/s;
- known failure patterns: none found.

This validates repeated model loading and short generation in independent
containers. It is not evidence of long-lived server-session or concurrent
request stability.

## Persistent server session

A single `llama-server` process successfully handled five consecutive requests
with context 4096 and one slot.

- successful requests: 5/5;
- generation range: 9.62–9.73 tokens/s;
- context truncation: not observed;
- slot release after every request: pass;
- OOM, CUDA error, crash, restart, or slot blockage: none observed;
- maximum observed total GPU memory use: 5480 MiB;
- minimum observed free GPU memory: 586 MiB.

The server warning about parameter auto-fit was non-fatal: explicit
`n_gpu_layers=99` prevented automatic adjustment, but the model loaded and all
requests completed normally.

This validates a persistent single-slot session. Concurrency, multi-user load,
and long-duration uptime remain untested.

## Coding capability evaluation

A small Python bug-fixing task was evaluated through three attempts.

The model consistently found the correct lazy batching implementation and
correctly handled generators, input order, incomplete batches, and invalid
batch sizes. It also repaired two test defects after receiving explicit
feedback.

However, all three attempts failed the required direct-patch workflow:

- first attempt: returned complete Python rather than a diff;
- second attempt: structured output as a diff but omitted required `---`
  headers and generated incorrect tests;
- third attempt: corrected the tests but repeated the missing-header failure.

Result:

- coding reasoning: functional on this task;
- feedback-driven correction: partial pass;
- directly applicable unified diff: fail consistently.

See
[`coding-evaluation.md`](../../results/maintainer/nvidia/pascal/gtx-1060-6gb/bonsai-27b-q1_0/coding-evaluation.md).

## Diagnostic overrides

Change one variable at a time and record every failed configuration.

For lower memory pressure:

```bash
CONTEXT_SIZE=1024 BATCH_SIZE=64 UBATCH_SIZE=32 \
  ./scripts/smoke-bonsai-27b /absolute/path/to/Bonsai-27B-Q1_0.gguf
```

For partial offload after a confirmed allocation failure:

```bash
N_GPU_LAYERS=48 CONTEXT_SIZE=1024 BATCH_SIZE=64 UBATCH_SIZE=32 \
  ./scripts/smoke-bonsai-27b /absolute/path/to/Bonsai-27B-Q1_0.gguf
```

Do not switch runtime revision, backend, context, batch, and offload
simultaneously. A runtime comparison is justified only after the failure is
classified.

## Remaining evidence

Useful next steps include:

- establish an explicit offload and CPU-fallback proof;
- explore the OOM boundary under controlled desktop load;
- test concurrent requests and multi-user behavior;
- collect long-duration server evidence;
- broaden capability evaluation across additional tasks and languages;
- use `results/templates/workflow-validation.md` if an external coding workflow
  such as Aider is tested.
