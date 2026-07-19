# AMD Radeon AI PRO R9700 — Qwen2.5 7B Vulkan benchmark on Windows

- Validation status: Community tested
- Evidence maturity: Experimental
- Primary evidence category: Reproducible benchmark
- Additional evidence categories: Not applicable
- Contributor: `davidtaylor6130`
- Date: 2026-07-19
- Repository commit: Not applicable — repository code and scripts were not used
- Project version: Not applicable
- Repository workflow used: No — an existing Vulkan-enabled Windows build of `llama-bench` was used
- Source submission: [GitHub issue #1](https://github.com/pitill0/legacy-gpu-llm/issues/1)

## Hardware and host

- GPU: AMD Radeon AI PRO R9700
- GPU architecture: RDNA 4 / `gfx1201`
- VRAM: 32 GB GDDR6; 32,624 MiB reported by preflight enumeration
- CPU: AMD Ryzen 9 5950X 16-Core Processor
- System RAM: 32 GB
- Host OS: Windows 11 Pro 25H2, build 26200.8875
- Kernel: Not applicable
- Driver: Radeon Software 26.5.1; Windows display driver 32.0.23002.1006
- Container runtime: Not applicable
- Desktop active: Not recorded
- Free VRAM before testing: 31,253 MiB

## Backend

- Backend: Vulkan
- Selected device: `Vulkan0: AMD Radeon AI PRO R9700`
- Device-selection evidence: benchmark logs report the Vulkan backend, `Vulkan0`, and the selected R9700
- CPU fallback evidence: both result rows reported Vulkan, `Vulkan0`, and `ngl 99`; no fallback warning appeared
- Runtime source: existing Vulkan-enabled Windows build; private loader path sanitized as `<existing-vulkan-runtime>`
- `llama.cpp` revision: `b65bb4baa` (full revision not recorded)
- `llama.cpp` build: `9276`

## Model

- Display name: Qwen2.5 7B Instruct Q4_K_M
- Source: official Qwen GGUF source; repository name not recorded in the submission
- Source revision: `293ca9a10157b0e5fc5cb32af8b636a88bede891`
- GGUF filename:
  - `qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf`
  - `qwen2.5-7b-instruct-q4_k_m-00002-of-00002.gguf`
- File size:
  - shard 1: 3,993,201,344 bytes
  - shard 2: 689,872,288 bytes
- SHA-256:
  - shard 1: `dfce12e3862a5283ccfb88221b48480e58745165de856439950d0f22590580db`
  - shard 2: `539cf93f78e887edea1c04e2d7d8cdaca9d01dae9c9025bcb8accbe29df3d72a`
- Quantization: Q4_K_M
- Architecture: Dense
- Total parameters: 7.62B
- Active parameters per token: 7.62B
- Expert count: Not applicable
- Experts active per token: Not applicable
- Licence notes: Not recorded

The model hashes match the Qwen2.5 7B reference model already documented by
this project. The first shard was passed to `llama-bench`, with both shards
stored in the same directory.

## Benchmark configuration

- Exact commands:

```powershell
& "<existing-vulkan-runtime>\llama-bench.exe" -m "model\qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf" -ngl 99 -fa 0 -p 512 -n 128 -r 5 -dev Vulkan0
& "<existing-vulkan-runtime>\llama-bench.exe" -m "model\qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf" -ngl 99 -fa 1 -p 512 -n 128 -r 5 -dev Vulkan0
```

- Command executions: one execution per command
- Tool repetitions per workload: five
- Context: Not applicable to the recorded `llama-bench` workload
- GPU layers or offload: `-ngl 99`
- Flash Attention: separate off (`-fa 0`) and on (`-fa 1`) runs
- Batch / micro-batch: Not recorded
- Prompt-processing workload: `pp512`
- Generation workload: `tg128`
- Competing GPU load: Not recorded

## Results

| Configuration | `pp512` | `tg128` |
|---|---:|---:|
| Flash Attention off | 3299.81 ± 68.95 t/s | 120.65 ± 0.10 t/s |
| Flash Attention on | 3328.31 ± 15.32 t/s | 121.93 ± 0.06 t/s |

Relative to the Flash Attention off run, the on run was approximately 0.86%
faster for `pp512` and 1.06% faster for `tg128` in this test.

## Runtime outcome

- Selected backend confirmed: Yes — both runs reported Vulkan and `Vulkan0`
- Accidental CPU fallback: Not observed
- OOM: Not observed
- Crash: Not observed
- Warnings: no allocation warning, validation error, or material backend warning was reported
- Completed workloads: both `pp512` and `tg128` completed in both configurations

## Comparison scope

- Directly comparable baseline: None
- Approximate reference observation: GTX 1060 6 GB CUDA/Linux results documented by this project
- Material differences:
  - Vulkan on Windows versus CUDA on Linux/Podman;
  - `llama.cpp` build `b65bb4baa (9276)` versus project reference commit
    `657e01125aa49577a62a5531fde24cbcc007006d`, build `10001`;
  - different CPU, driver, desktop load, thermal state, power state, and
    software stack.
- Interpretation: the reported GTX 1060 ratios are approximate cross-platform
  observations, not normalized hardware scores or an apples-to-apples software
  comparison.

The issue reported approximate ratios of 7.77× to 8.03× for `pp512` and 4.98×
to 5.04× for `tg128`. They are retained only as contextual observations and
must not be used as direct normalized comparisons.

## Evidence

- Sanitized detailed report: [`REPORT.md`](https://github.com/user-attachments/files/30158421/REPORT.md)
- Sanitized benchmark output:
  - [`benchmark-fa-off.txt`](https://github.com/user-attachments/files/30158418/benchmark-fa-off.txt)
  - [`benchmark-fa-on.txt`](https://github.com/user-attachments/files/30158419/benchmark-fa-on.txt)
- Sanitized environment evidence: [`system-info-sanitized.txt`](https://github.com/user-attachments/files/30158420/system-info-sanitized.txt)
- Raw evidence retained privately: Yes, according to the contributor
- Missing evidence:
  - full `llama.cpp` revision;
  - exact upstream runtime source or release;
  - desktop and competing GPU load;
  - batch and micro-batch values;
  - temperature, power, live utilization, and peak VRAM telemetry;
  - licence notes.

The sanitized logs replace the private absolute backend-loader directory with
`<existing-vulkan-runtime>` and normalize the plus/minus character to `+/-`.
Measured values and material warnings were not altered.

## Limitations

This result validates a community-run Qwen2.5 7B `llama-bench` workload on one
AMD Radeon AI PRO R9700 using an external Vulkan-enabled Windows runtime.

It does not establish:

- support for AMD or Vulkan in repository scripts;
- support for Windows as a maintained project runtime;
- a Linux Vulkan path;
- a runtime profile or production-stability result;
- peak VRAM, thermal, power, or utilization behaviour;
- vendor-wide support for RDNA 4 or other AMD GPUs.

No rerun is required merely to populate fields introduced after this
benchmark was collected. A future rerun may be useful after the project has a
defined Linux Vulkan process.
