# Bonsai 27B Q1_0 benchmark on NVIDIA GTX 1060 6 GB

- Validation status: Maintainer tested
- Evidence maturity: Reproduced
- Primary evidence category: Reproducible benchmark
- Additional evidence categories: Runtime profile
- Contributor: `pitill0`
- Date: 2026-07-19
- Repository commit: `cee590d940ca950d9bf8591e1efe3f02c2842061`
- Project version: `0.1.0`
- Source submission: Not applicable

## Hardware and host

- GPU: NVIDIA GeForce GTX 1060 6 GB
- GPU architecture: Pascal, compute capability 6.1
- VRAM: 6144 MiB nominal; 6065 MiB reported available to the CUDA runtime
- CPU: Intel Core i7-7700
- System RAM: 31 GiB reported by the host
- Host OS: CRUX Linux
- Kernel: Not recorded
- Driver: NVIDIA 580.126.18
- Container runtime: Podman 6.0.1 with NVIDIA CDI
- Desktop active: Yes
- Competing GPU load: Active Wayland desktop and graphical applications

## Backend

- Backend: CUDA
- Selected device: NVIDIA GeForce GTX 1060 6 GB
- Device-selection evidence: `llama-bench` initialized one CUDA device and
  reported compute capability 6.1.
- CPU fallback evidence: Benchmark table reported backend `CUDA`, `ngl 99`,
  and no fallback warning was observed.
- `llama.cpp` revision: `657e01125aa49577a62a5531fde24cbcc007006d`
- `llama.cpp` build: `10001`

## Model

- Display name: Bonsai 27B Q1_0
- Benchmark-reported model: `qwen35 27B Q1_0`
- Source: `prism-ml/Bonsai-27B-gguf`
- Source revision: Not recorded
- GGUF filename: `Bonsai-27B-Q1_0.gguf`
- Benchmark-reported file size: 3.53 GiB
- Benchmark-reported parameters: 26.90 B
- SHA-256: `17ef842e47450caeb8eaa3ebfbbab5d2f2278b62b79be107985fb69a2f819aa0`
- Quantization: Q1_0
- Architecture: Dense
- Total parameters: 26.90 B reported by `llama-bench`
- Active parameters per token: 26.90 B
- Licence notes: Apache-2.0 according to the canonical model repository

## Benchmark configuration

- Exact command:

```bash
bash -o pipefail -c '
  sudo PROFILE="$PWD/experiments/bonsai-27b/profile.env" \
    ./scripts/benchmark \
    "$HOME/models/bonsai-27b/Bonsai-27B-Q1_0.gguf" \
    -p 512 \
    -n 128 \
    -r 5 \
    2>&1 | tee bonsai-27b-benchmark-pp512-tg128.log
'
```

- Prompt-processing workload: `pp512`
- Token-generation workload: `tg128`
- Repetitions: 5
- Context configured by profile: 2048 tokens
- GPU layers: 99
- Flash Attention: off
- Batch / micro-batch: 128 / 64
- Desktop active: Yes

## Results

| Test | Mean throughput | Standard deviation | Repetitions |
|---|---:|---:|---:|
| `pp512` | 111.48 tokens/s | 0.45 tokens/s | 5 |
| `tg128` | 9.50 tokens/s | 0.16 tokens/s | 5 |

The relative standard deviation was approximately 0.40% for `pp512` and 1.68%
for `tg128`.

## Telemetry

Telemetry was sampled with `nvidia-smi` every 500 ms during the benchmark.

- Samples: 217
- Observation duration: 110.16 seconds
- Minimum observed total GPU memory use: 1270 MiB
- Maximum observed total GPU memory use: 5540 MiB
- Minimum observed free GPU memory: 526 MiB
- Mean GPU utilization: 87.11%
- Median GPU utilization: 100%
- Maximum GPU utilization: 100%
- Mean power draw: 96.01 W
- Median power draw: 104.54 W
- Maximum observed power draw: 129.83 W
- Minimum temperature: 47 °C
- Maximum temperature: 78 °C

The maximum power value is recorded as an observed telemetry sample only. This
result does not infer a sustained board-power level or explain the transient.

## Stability observations

- Benchmark completion: Pass
- Exit status: 0
- OOM: Not observed
- Crash or restart: Not observed
- Backend warnings: None observed
- Five internal repetitions: Completed
- Independent session reproduction: Pass

## Independent reproduction and high-context workload

A second benchmark session reproduced the baseline workloads and added a
high-context combined workload:

| Test | First session | Second session |
|---|---:|---:|
| `pp512` | 111.48 ± 0.45 tokens/s | 111.22 ± 0.48 tokens/s |
| `tg128` | 9.50 ± 0.16 tokens/s | 9.60 ± 0.13 tokens/s |
| `pp3584+tg64` | Not tested | 87.67 ± 0.86 tokens/s |

The second session used three repetitions, context 4096, CUDA, 99 GPU layers,
Flash Attention off, batch 128, and micro-batch 64. It completed with exit
status `0` and no OOM, crash, or backend error.

The baseline differences between sessions were approximately -0.23% for
`pp512` and +1.05% for `tg128`, supporting evidence maturity `Reproduced`.

## Assessment

- Benchmark status: Functional
- Result: `pp512 111.48 ± 0.45 tokens/s`; `tg128 9.50 ± 0.16 tokens/s`
- Scope: This result establishes controlled prompt-processing and
  token-generation throughput for the documented model, runtime, hardware, and
  workload. It does not establish instruction-following quality, coding
  capability, long-session stability, 4096-token context viability, or an OOM
  boundary.
- Comparability: Compare directly only with results using materially equivalent
  model identity, runtime revision, backend, offload, Flash Attention, workload,
  repetition count, and desktop-load conditions.

## Evidence

- Sanitized benchmark log: Retained locally as
  `bonsai-27b-benchmark-pp512-tg128.log`
- Sanitized telemetry: Retained locally as
  `bonsai-27b-benchmark-telemetry.csv`
- Raw evidence retained privately: Yes
- Missing evidence: Kernel version, exact source revision, OOM boundary,
  long-session stability, and independent reproduction by another contributor
  reproduction, 4096-token context, and OOM boundary
