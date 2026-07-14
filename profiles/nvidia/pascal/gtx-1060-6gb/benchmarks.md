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
