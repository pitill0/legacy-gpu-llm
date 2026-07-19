# Bonsai 27B Q1_0 on NVIDIA GTX 1060 6 GB

- Validation status: Maintainer tested
- Evidence maturity: Reproduced
- Primary evidence category: Runtime profile
- Additional evidence categories: Reproducible benchmark, capability evaluation
- Contributor: `pitill0`
- Date: 2026-07-19
- Repository commit: `5aff9e96f8b5599b5332d30688234595225e7163`
- Project version: `0.1.0`
- Source submission: Not applicable

## Hardware and host

- GPU: NVIDIA GeForce GTX 1060 6 GB
- GPU architecture: Pascal, compute capability 6.1
- VRAM: 6144 MiB
- CPU: Intel Core i7-7700
- System RAM: 31 GiB reported by the host
- Host OS: CRUX Linux
- Kernel: Not recorded
- Driver: NVIDIA 580.126.18
- Container runtime: Podman 6.0.1 with NVIDIA CDI
- Desktop active: Yes
- Free VRAM before testing: approximately 4796 MiB

## Backend

- Backend: CUDA
- Selected device: NVIDIA GeForce GTX 1060 6 GB
- Device-selection evidence: `nvidia-smi` showed the Bonsai process using approximately 3830 MiB.
- CPU fallback evidence: Not directly established; no fallback warning was observed.
- `llama.cpp` revision: `657e01125aa49577a62a5531fde24cbcc007006d`
- `llama.cpp` build: `10001`

## Model

- Display name: Bonsai 27B Q1_0
- Source: `prism-ml/Bonsai-27B-gguf`
- Source revision: Not recorded
- GGUF filename: `Bonsai-27B-Q1_0.gguf`
- File size: approximately 3.8 GB
- SHA-256: `17ef842e47450caeb8eaa3ebfbbab5d2f2278b62b79be107985fb69a2f819aa0`
- Quantization: Q1_0
- Architecture: Dense
- Total parameters: approximately 27.3B
- Active parameters per token: approximately 27.3B
- Expert count: Not applicable
- Experts active per token: Not applicable
- Licence notes: Apache-2.0 according to the canonical model repository

## Runtime configuration

```bash
sudo ./scripts/smoke-bonsai-27b   "$HOME/models/bonsai-27b/Bonsai-27B-Q1_0.gguf"
```

- Context: 4096 tokens
- Batch / micro-batch: 128 / 64
- GPU layers or offload: 99 requested
- CPU offload: Not directly recorded
- Flash Attention: off
- KV cache configuration: Default types; exact allocation not recorded
- Reasoning: off
- Reasoning budget: 0
- Prediction budget: 256 tokens
- Execution mode: single turn

## Memory and loading

- Free VRAM before loading: approximately 4796 MiB
- Peak observed VRAM: approximately 5178 MiB total device usage
- Process VRAM: approximately 3830 MiB
- Model load time: Not recorded
- Desktop or competing load: Active desktop using approximately 1348 MiB before loading.

## Stability observations

- Observation duration: Initial short generation plus five consecutive independent cold-start runs
- Short generation: Pass
- UTF-8 generation: Not specifically tested
- Repeated cold starts: Pass, 5/5 independent runs
- Repeated requests in one persistent session: Pass, 5/5 requests
- OOM boundary: Not established
- Backend warnings: None observed
- Crash or restart: None observed
- Accidental CPU fallback: Not directly established; CUDA backend and 99 GPU layers were reported throughout the validated server session

## Failed configurations

| Configuration | Outcome | Evidence |
|---|---|---|
| Reasoning enabled, 64-token prediction | Output budget exhausted and CLI remained interactive | Initial smoke-test log |
| Reasoning enabled, 256-token prediction, single turn | Output budget exhausted before final answer | Single-turn smoke-test log |

These were invocation limitations, not runtime compatibility failures.

## Context 4096 validation

Context 4096 was validated in two independent forms with the desktop active:

- a short single-turn generation completed with exit status `0`, reaching
  52.3 tokens/s prompt processing and 9.8 tokens/s generation;
- a long prompt completed without OOM or backend error;
- a controlled `pp3584+tg64` workload completed three repetitions at
  87.67 ± 0.86 tokens/s;
- CUDA reported 99 GPU layers requested and Flash Attention disabled;
- no crash, restart, OOM, or CUDA error was observed.

The short 4096-context telemetry reached 5290 MiB total GPU memory use, leaving
776 MiB free. The long-prompt telemetry reached 5180 MiB, leaving 886 MiB free.

Context 2048 remains a conservative override for systems with heavier competing
VRAM use:

```bash
CONTEXT_SIZE=2048 sudo ./scripts/smoke-bonsai-27b \
  "$HOME/models/bonsai-27b/Bonsai-27B-Q1_0.gguf"
```

## Repeated cold-start validation

Five consecutive independent smoke-test runs completed successfully with the
maintained 4096-token profile.

| Run | Exit status | Prompt processing | Generation |
|---:|---:|---:|---:|
| 1 | 0 | 51.4 tokens/s | 9.8 tokens/s |
| 2 | 0 | 51.2 tokens/s | 9.7 tokens/s |
| 3 | 0 | 50.9 tokens/s | 9.6 tokens/s |
| 4 | 0 | 47.2 tokens/s | 8.8 tokens/s |
| 5 | 0 | 48.2 tokens/s | 9.4 tokens/s |

Summary:

- completed runs: 5/5;
- mean prompt-processing throughput: 49.78 tokens/s;
- prompt-processing range: 47.2–51.4 tokens/s;
- mean generation throughput: 9.46 tokens/s;
- generation range: 8.8–9.8 tokens/s;
- known failure-pattern scan: no matches;
- OOM, CUDA error, unknown tensor, unknown architecture, segmentation fault,
  explicit fallback, or generic failure message: not observed.

Each run loaded the model in a new container, generated one response, exited
with status `0`, and released enough resources for the next run. This validates
repeated cold starts and repeated short generations. It does not establish
long-lived server-session stability, sustained multi-turn use, or concurrent
request handling.

## Persistent server-session validation

A single `llama-server` process loaded the model once and served five
consecutive requests with one slot and context 4096.

| Request | Prompt processing | Generation | Decoded tokens | Context truncated |
|---:|---:|---:|---:|---:|
| 1 | 53.90 tokens/s | 9.73 tokens/s | 128 | No |
| 2 | 52.86 tokens/s | 9.72 tokens/s | 128 | No |
| 3 | 53.63 tokens/s | 9.67 tokens/s | 104 | No |
| 4 | 52.29 tokens/s | 9.62 tokens/s | 128 | No |
| 5 | 53.15 tokens/s | 9.68 tokens/s | 101 | No |

Summary:

- successful requests: 5/5;
- mean prompt-processing throughput: 53.17 tokens/s;
- generation range: 9.62–9.73 tokens/s;
- one model load and one persistent server process;
- one slot released successfully after every request;
- LCP-based slot reuse observed between requests;
- context truncation: not observed;
- OOM, CUDA error, slot blockage, crash, or restart: not observed.

Telemetry during the persistent session:

- samples: 178;
- observation duration: approximately 90.28 seconds;
- maximum observed total GPU memory use: 5480 MiB;
- minimum observed free GPU memory: 586 MiB;
- median total GPU memory use: 5438.5 MiB;
- mean GPU utilization: 58.03%;
- median GPU utilization: 99%;
- maximum GPU utilization: 100%;
- maximum temperature: 74 °C;
- maximum observed power draw: 112.01 W.

The server emitted a warning that automatic parameter fitting was skipped
because `n_gpu_layers` had already been set explicitly to 99. Model loading and
request processing continued successfully, so this is recorded as a
non-fatal auto-fit warning rather than a runtime failure.

The chat template also suggested `--reasoning-preserve`. Reasoning was disabled
intentionally for this profile, so that option was not required for the
validated workload.

This validates repeated requests in one persistent single-slot server process.
It does not establish concurrent request handling, multi-user operation,
long-duration uptime, or sustained multi-turn conversation growth.

## Assessment

- Runtime status: Functional with limitations
- Stable configuration: 4096 context, 99 GPU layers requested, batch 128,
  micro-batch 64, Flash Attention off, reasoning off, reasoning budget 0,
  single turn, 256-token prediction
- Scope: Establishes short instruction-following generation, reproduced controlled throughput, context 4096 viability, five repeated cold starts, and five requests in one persistent single-slot server session on the maintainer GTX 1060 6 GB with the pinned upstream CUDA runtime and desktop active. A bounded coding evaluation is documented separately. It does not establish an OOM boundary, explicit full-offload proof, concurrent or multi-user service, long-duration uptime, or broad coding capability.

## Evidence

- Sanitized runtime log: Retained locally as `bonsai-27b-smoke-no-reasoning.log`
- Sanitized device and memory evidence: Retained locally
- Raw evidence retained privately: Yes
- Missing evidence: Kernel version, exact source revision, exact file size, load time, explicit offload count, direct CPU-fallback exclusion, repeated requests, OOM boundary, and controlled benchmark

## Related evidence

- [Coding capability evaluation](coding-evaluation.md)

- [Controlled benchmark](benchmark.md)
