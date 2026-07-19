# Experimental integration: Bonsai 27B Q1_0

This directory prepares the first project-run validation of the official
binary Bonsai 27B model on the maintainer-tested GTX 1060 6 GB platform.

## Status

- Validation status: Unverified
- Evidence maturity: Experimental
- Primary objective: platform compatibility and minimum viable loading
- Runtime source: upstream `ggml-org/llama.cpp`
- Runtime revision: `657e01125aa49577a62a5531fde24cbcc007006d`
- Documented build: `10001`
- Backend: CUDA
- CUDA architecture: `61`
- Hardware target: NVIDIA GeForce GTX 1060 6 GB
- Repository workflow used: Yes
- Source submission: Not applicable

This integration does not claim successful loading, full GPU offload,
stability, performance, capability, or project support before evidence is
collected.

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

## Conservative first configuration

```text
GPU layers:       99
Context:          2048
Flash Attention:  off
Batch:            128
Micro-batch:      64
Prediction:       64 tokens
Temperature:      0.7
Top-p:            0.95
Top-k:            20
```

Prism ML reports approximately 5.2 GB peak memory at 4K context. Starting at
2048 reduces pressure from the KV cache and runtime buffers while keeping the
model fully offloaded as the first hypothesis.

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

## Next evidence

After the smoke test, normalize the result using:

- `results/templates/runtime-profile.md` for loading, memory, offload, and
  stability;
- `results/templates/benchmark.md` only after a stable configuration exists;
- `results/templates/capability-validation.md` for model-quality tasks;
- `results/templates/workflow-validation.md` only if an integration such as
  Aider is tested.
