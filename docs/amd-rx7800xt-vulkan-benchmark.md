# AMD Radeon RX 7800 XT Vulkan benchmark

## Result status

- Validation type: contributor benchmark
- GPU: AMD Radeon RX 7800 XT
- Vulkan device: `AMD Radeon RX 7800 XT (RADV NAVI32)`
- Runtime profile: `mesa-dri`
- Container runtime: Podman
- Backend: `llama.cpp` Vulkan
- Repository version: `v0.2.0`
- Repository commit: `9133cb219a64baf590011ae09d835edd0efe9ec1`
- Repository state: clean
- `llama.cpp` revision:
  `657e01125aa49577a62a5531fde24cbcc007006d`
- `llama.cpp` build: `10001`

## Why this result matters

The earlier RX 7800 XT contribution established host discovery, DRM render-node
passthrough, RADV discovery inside the container, and `llama.cpp` Vulkan backend
initialization.

This benchmark extends that evidence to the model path. It confirms that the
same pinned Vulkan image can load the selected model, offload every model layer
to the RX 7800 XT, and complete controlled prompt-processing and
token-generation measurements.

It remains a benchmark result rather than a complete application-validation
claim. OpenCode, Aider, interactive conversations, extended sessions, and
long-running stability were not tested by this run.

## Model and benchmark configuration

- Model: Qwen2.5 7B Instruct
- Quantization: Q4_K_M
- GGUF packaging: single file
- Reported model size: 4.36 GiB
- Reported parameter count: 7.62 B
- Requested GPU layers: 99
- Prompt tokens: 512
- Generation tokens: 128
- Batch size: 128
- Micro-batch size: 64
- Flash Attention: off
- CPU threads: 4
- Repetitions: 3

The benchmark was executed through the repository script:

```bash
VULKAN_RUNTIME=mesa-dri   ./scripts/benchmark-vulkan   /absolute/path/to/Qwen2.5-7B-Instruct-Q4_K_M.gguf
```

## Model placement

The benchmark log records:

```text
load_tensors: offloaded 29/29 layers to GPU
load_tensors: CPU_Mapped model buffer size = 292.36 MiB
load_tensors: Vulkan0 model buffer size = 4168.09 MiB
llama_kv_cache: Vulkan0 KV buffer size = 28.00 MiB
sched_reserve: Vulkan0 compute buffer size = 38.00 MiB
```

Every model layer was assigned to `Vulkan0`. The KV cache and compute buffer
were also placed on the Vulkan device.

## Measured performance

```text
pp512: 944.51 ± 8.64 tokens/s
tg128:  99.23 ± 0.20 tokens/s
```

The low variation across three repetitions indicates that the controlled run
was internally consistent. It does not by itself prove thermal behaviour or
stability over extended sessions.

## Comparison with the maintainer GTX 1060 Vulkan result

Both results use:

- Qwen2.5 7B Instruct Q4_K_M;
- the same pinned `llama.cpp` revision;
- 99 requested GPU layers;
- batch size 128;
- micro-batch size 64;
- Flash Attention disabled;
- three benchmark repetitions.

The GGUF packaging differs: the maintainer GTX 1060 result used a two-shard
GGUF, while the RX 7800 XT result used a single GGUF file.

| GPU | `pp512` | `tg128` |
|---|---:|---:|
| NVIDIA GTX 1060 6 GB | 151.15 ± 1.57 t/s | 29.83 ± 0.02 t/s |
| AMD RX 7800 XT | 944.51 ± 8.64 t/s | 99.23 ± 0.20 t/s |

For these recorded runs, the RX 7800 XT measured approximately:

- 6.25 times the GTX 1060 prompt-processing throughput;
- 3.33 times the GTX 1060 token-generation throughput.

These ratios compare only the documented runs. They are not a general
CUDA-versus-Vulkan, NVIDIA-versus-AMD, or architecture-wide conclusion.

## Evidence boundaries

This contribution validates:

- the specific RX 7800 XT and RADV environment reported by the contributor;
- the `mesa-dri` container runtime path;
- the repository's pinned Vulkan image;
- model loading;
- full `29/29` GPU-layer offload;
- KV-cache and compute-buffer placement on the Vulkan device;
- completion of `pp512` and `tg128` across three repetitions.

It does not validate:

- OpenCode or Aider;
- interactive response quality;
- long context behaviour;
- extended thermal or memory stability;
- multiple simultaneous clients;
- other models or quantizations;
- other AMD GPUs;
- Intel Vulkan devices;
- proprietary AMD Vulkan drivers.

## Reproducibility and evidence handling

The sanitized evidence bundle recorded:

```text
Repository commit: 9133cb219a64baf590011ae09d835edd0efe9ec1
Repository dirty: no
Runtime profile: mesa-dri
```

The collector bundle contained metadata and the benchmark log. Model files were
not included. Contributors should always review generated evidence before
publishing it.
