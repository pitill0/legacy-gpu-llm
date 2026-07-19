# NVIDIA GeForce GTX 1060 6 GB profile

Status: **maintainer tested**

This is the first reference profile for `legacy-gpu-llm`.

## Hardware and environment

| Component | Tested value |
|---|---|
| GPU | NVIDIA GeForce GTX 1060 6 GB |
| Architecture | Pascal |
| Compute capability | 6.1 (`sm_61`) |
| Host CPU | Intel Core i7-7700 |
| Host RAM | 32 GB |
| NVIDIA driver | 580.126.18 |
| Runtime | Podman + NVIDIA CDI |
| Backend | `llama.cpp` with CUDA |
| `llama.cpp` revision | `657e01125aa49577a62a5531fde24cbcc007006d` |
| `llama.cpp` build version | `10001` |
| Desktop | Wayland/Niri active during normal tests |

A graphical desktop consumed approximately 1 GB of VRAM during the tests. Results may differ in a text-only session.

The repository pins the full commit above by default so the profile has a reproducible software baseline. Builds made with another `llama.cpp` revision should record that revision separately.

## Stable configuration

```text
N_GPU_LAYERS=99
CONTEXT_SIZE=4096
FLASH_ATTENTION=off
BATCH_SIZE=512
UBATCH_SIZE=128
CUDA_ARCHITECTURES=61
```

This configuration provided a useful balance of speed and stability with a 7B Q4_K_M model.

## Known limits

### 8192-token context

An 8192-token context was not stable with the desktop active. CUDA allocation failed while preparing compute buffers and the tested `llama.cpp` build subsequently terminated with a segmentation fault.

This is recorded as a failed configuration, not as a universal limit. A text-only session with more free VRAM may behave differently.

### Flash Attention

Flash Attention did not improve throughput on the tested Pascal GPU:

| Setting | Prompt processing (`pp512`) | Generation (`tg128`) |
|---|---:|---:|
| Off | 424.68 t/s | 24.23 t/s |
| On | 414.41 t/s | 24.20 t/s |

The profile therefore defaults to `off`.

### Quantized KV cache

The tested `llama.cpp` build required Flash Attention when using a quantized V cache. Since Flash Attention offered no performance benefit in this profile, quantized KV cache is not enabled by default.

## Recommended model range

The best validated quality/performance balance was Qwen2.5 7B Instruct Q4_K_M at approximately 24 tokens per second for generation.

Smaller models were faster, but the tested 0.5B, 1.5B, and 3B variants produced less reliable technical answers. This is a quality observation from a small local test set, not a general model ranking.

Ornith 1.0 9B Q4_K_M was also validated with partial GPU offload. Using 24 GPU layers and a 4096-token context, it generated at approximately 10 tokens per second while the `llama-cli` process used 3974 MiB of VRAM.

It produced promising coding responses and corrected its own functional and test-suite errors when given an explicit review prompt. Exact instruction following was inconsistent on first attempts, and its visible reasoning can consume substantial context.

Ornith is therefore recorded as an experimental coding model rather than the
default recommendation. The optional Aider integration was validated
separately and assessed as functional with limitations.

See [`benchmarks.md`](benchmarks.md) for measured results.
