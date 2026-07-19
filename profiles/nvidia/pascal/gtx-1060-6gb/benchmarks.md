# GTX 1060 6 GB benchmark results

These measurements were collected with a CUDA-enabled `llama.cpp` build compiled for compute capability 6.1. They are reference observations rather than guaranteed performance figures.

## Software revision

```text
llama.cpp version: 10001
llama.cpp commit:  657e01125aa49577a62a5531fde24cbcc007006d
```

Performance and memory behaviour may change with later revisions. Results produced with another revision should record it explicitly.

## Models

| Model | Quantization | Device | `pp512` | `tg128` | Observed VRAM |
|---|---|---|---:|---:|---:|
| Qwen2.5 0.5B Instruct | Q4_K_M | GPU | 4978.38 t/s | 160.94 t/s | Not recorded |
| Qwen2.5 0.5B Instruct | Q4_K_M | CPU | 3468.12 t/s | 64.42 t/s | N/A |
| Qwen2.5 1.5B Instruct | Q4_K_M | GPU | 1754.31 t/s | 72.71 t/s | Not recorded |
| Qwen2.5 1.5B Instruct | Q4_K_M | CPU | 1299.01 t/s | 26.59 t/s | N/A |
| Qwen2.5 3B Instruct | Q4_K_M | GPU | 909.81 t/s | 47.85 t/s | 2282 MiB |
| Qwen2.5 3B Instruct | Q4_K_M | CPU | 659.20 t/s | 13.45 t/s | N/A |
| Qwen2.5 7B Instruct | Q4_K_M | GPU | 421.58 t/s | 24.45 t/s | 4332 MiB benchmark / 4492 MiB CLI |

The 7B model size reported by `llama-bench` was 4.36 GiB with 7.62 billion parameters.

## Ornith 1.0 9B interactive validation

The official GGUF model `deepreinforce-ai/Ornith-1.0-9B-GGUF` was tested using `ornith-1.0-9b-Q4_K_M.gguf`, approximately 5.63 GB.

Unlike the Qwen measurements above, these values were collected from interactive `llama-cli` sessions rather than `llama-bench`. Prompt-processing results therefore depend on the exact prompt and accumulated chat history and should not be compared directly with `pp512`.

Tested configurations:

| GPU layers | Context | Batch / micro-batch | Prompt processing | Generation | `llama-cli` VRAM |
|---:|---:|---:|---:|---:|---:|
| 0 | 2048 | 128 / 64 | ~13.6-13.8 t/s | ~4.4-4.7 t/s | N/A |
| 16 | 4096 | 128 / 64 | up to ~85.9 t/s | ~7.8 t/s | 2944 MiB |
| 24 | 4096 | 128 / 64 | ~84.6-158.4 t/s | ~10.0-10.2 t/s | 3974 MiB |

All tested configurations used:

```text
FLASH_ATTENTION=off
```

The 24-layer command was:

```bash
N_GPU_LAYERS=24 \
CONTEXT_SIZE=4096 \
BATCH_SIZE=128 \
UBATCH_SIZE=64 \
FLASH_ATTENTION=off \
./scripts/run-cli /path/to/ornith-1.0-9b-Q4_K_M.gguf
```

Observed behaviour:

- the model loaded successfully with the pinned `llama.cpp` revision;
- CPU-only execution and partial CUDA offload both worked;
- 4096-token context was stable with 16 and 24 GPU layers;
- 24 layers improved generation throughput by roughly 30 percent over 16 layers;
- coding responses were generally useful, but exact constraints were not always followed on the first attempt;
- an explicit review prompt corrected functional errors and produced a passing five-test suite;
- visible reasoning can consume substantial context;
- the optional Aider integration completed a focused coding task with
  limitations; see [`integrations/aider/README.md`](../../../../integrations/aider/README.md)
  for the workflow evidence.

The reported process VRAM does not include memory used by the desktop or other GPU processes. The 24-layer configuration is recorded as a stable experimental profile, not as a replacement for the conservative Qwen2.5 7B defaults.

## Flash Attention comparison

Qwen2.5 7B Instruct Q4_K_M:

| Flash Attention | `pp512` | `tg128` |
|---|---:|---:|
| Off | 424.68 t/s | 24.23 t/s |
| On | 414.41 t/s | 24.20 t/s |

## Reference command

The original direct `llama.cpp` profile was:

```bash
llama-cli \
  --model /path/to/model.gguf \
  --n-gpu-layers 99 \
  --ctx-size 4096 \
  --flash-attn off \
  --conversation
```

For comparable results through this repository:

```bash
./scripts/benchmark /path/to/model.gguf
```

Benchmark output can vary with:

- free VRAM;
- desktop activity;
- driver and CUDA versions;
- `llama.cpp` revision;
- power and thermal conditions;
- model metadata and GGUF build.
