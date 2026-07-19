# Bonsai 27B Q1_0 on NVIDIA GTX 1060 6 GB

- Validation status: Maintainer tested
- Evidence maturity: Reproduced
- Primary evidence category: Runtime profile
- Additional evidence categories: Not applicable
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

- Observation duration: One short generation
- Short generation: Pass
- UTF-8 generation: Pass
- Repeated requests: Not tested
- OOM boundary: Not established
- Backend warnings: None observed
- Crash or restart: None observed
- Accidental CPU fallback: Not directly established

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

## Assessment

- Runtime status: Functional with limitations
- Stable configuration: 4096 context, 99 GPU layers requested, batch 128,
  micro-batch 64, Flash Attention off, reasoning off, reasoning budget 0,
  single turn, 256-token prediction
- Scope: Establishes short instruction-following generation on the maintainer GTX 1060 6 GB with the pinned upstream CUDA runtime and desktop active. It does not establish controlled benchmark performance, long-session stability, repeated requests, 4096 context, OOM boundary, explicit full-offload evidence, or coding capability.

## Evidence

- Sanitized runtime log: Retained locally as `bonsai-27b-smoke-no-reasoning.log`
- Sanitized device and memory evidence: Retained locally
- Raw evidence retained privately: Yes
- Missing evidence: Kernel version, exact source revision, exact file size, load time, explicit offload count, direct CPU-fallback exclusion, repeated requests, OOM boundary, and controlled benchmark

## Related evidence

- [Controlled benchmark](benchmark.md)
