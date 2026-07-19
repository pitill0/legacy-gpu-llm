# Ornith 1.0 9B and Bonsai 27B Q1_0 on GTX 1060 6 GB

- Validation status: Maintainer tested
- Evidence type: Documentary comparison
- Date: 2026-07-19
- Hardware: NVIDIA GeForce GTX 1060 6 GB
- Backend: CUDA
- New runtime tests performed for this comparison: No

## Purpose

This document compares two experimental model validations already present in
the repository. It does not introduce new measurements and does not select a
single overall winner.

The evidence was collected with different objectives:

- Ornith 1.0 9B focused on interactive coding behavior and an Aider workflow;
- Bonsai 27B Q1_0 focused on reproducible throughput, context, loading
  stability, persistent serving, and a bounded direct coding task.

Values produced by different methods are kept separate rather than presented
as directly interchangeable benchmarks.

## At a glance

| Area | Ornith 1.0 9B Q4_K_M | Bonsai 27B Q1_0 |
|---|---|---|
| Model file size | Approximately 5.63 GB | Approximately 3.8 GB |
| Quantization | Q4_K_M | Q1_0 |
| Validated context | 4096 | 4096 |
| GPU offload | Partial, 24 layers | 99 layers requested |
| Flash Attention | Off | Off |
| Batch / micro-batch | 128 / 64 | 128 / 64 |
| Main throughput evidence | Interactive `llama-cli` | Controlled `llama-bench` |
| Generation result | Approximately 10.0–10.2 t/s | 9.50 ± 0.16 t/s |
| Prompt result | Prompt-dependent interactive range | `pp512`: 111.48 ± 0.45 t/s |
| Reproduction | Not independently benchmarked | Baseline reproduced in a second session |
| Repeated cold starts | Not recorded | 5/5 |
| Persistent server requests | Not recorded | 5/5 |
| Aider workflow | Functional with limitations | Not evaluated |
| Direct coding task | Useful responses and self-correction observed | Correct algorithm; invalid unified diff in 3/3 attempts |
| Evidence maturity | Experimental workflow evidence | Reproduced runtime and benchmark evidence |

## Performance evidence

### Ornith 1.0 9B

The maintained Ornith result used:

```text
Context:          4096
GPU layers:       24
Batch:            128
Micro-batch:      64
Flash Attention:  off
```

Interactive `llama-cli` observations recorded:

- generation: approximately 10.0–10.2 tokens/s;
- prompt processing: approximately 84.6–158.4 tokens/s, depending on the
  prompt and accumulated conversation;
- `llama-cli` process VRAM: 3974 MiB.

These values were not produced by `llama-bench`. Prompt-processing throughput
must not be compared directly with Bonsai's controlled `pp512` result.

### Bonsai 27B Q1_0

The maintained Bonsai result used:

```text
Context:          4096 maintained profile
GPU layers:       99 requested
Batch:            128
Micro-batch:      64
Flash Attention:  off
```

Controlled `llama-bench` evidence recorded:

| Test | First session | Second session |
|---|---:|---:|
| `pp512` | 111.48 ± 0.45 t/s | 111.22 ± 0.48 t/s |
| `tg128` | 9.50 ± 0.16 t/s | 9.60 ± 0.13 t/s |
| `pp3584+tg64` | Not tested | 87.67 ± 0.86 t/s |

The baseline differences between sessions were approximately -0.23% for
`pp512` and +1.05% for `tg128`.

## Runtime and stability

### Ornith

Validated facts:

- the model loaded with the pinned `llama.cpp` revision;
- CPU-only execution and partial CUDA offload worked;
- context 4096 was stable with 16 and 24 GPU layers;
- the 24-layer configuration improved generation throughput over 16 layers;
- no repeated cold-start or persistent-server campaign was recorded.

### Bonsai

Validated facts:

- context 4096 completed short, long-prompt, and controlled high-context work;
- five consecutive cold starts completed successfully;
- one persistent `llama-server` process completed five consecutive requests;
- no OOM, CUDA error, crash, restart, or blocked slot was observed in those
  tests;
- concurrency, multi-user load, long-duration uptime, and the OOM boundary
  remain untested.

## Coding and workflow evidence

### Ornith with Aider

Ornith completed a small Aider task using context 4096, 24 GPU layers, and
`diff` edit format.

Observed result:

- Aider connected successfully;
- generated SEARCH/REPLACE edits were applied automatically;
- the implementation was functionally correct;
- an initial strict test-count requirement was missed;
- a corrective prompt produced exactly five new test functions;
- the final suite completed with `7 passed`;
- `git diff --check` passed.

A longer preliminary conversation exhausted the validated context before
returning an edit. Small sessions containing only necessary files are
recommended.

Assessment: functional with limitations.

### Bonsai direct coding task

Bonsai was asked to repair a small Python iterator bug and return a directly
applicable unified git diff.

Observed result across three attempts:

- the batching algorithm was correct;
- generator support and lazy consumption were handled correctly;
- explicit feedback corrected generated-test defects;
- all three attempts failed the required directly applicable patch contract;
- the repeated failure was omission of required unified-diff headers.

Assessment: useful for candidate implementations and reviewable complete-file
output, but unreliable for direct `git apply` output in this task.

## Interpretation

The existing evidence supports different practical roles:

- **Ornith** has the stronger demonstrated integration workflow because it
  completed a focused Aider edit with automatic patch application and passing
  tests.
- **Bonsai** has the stronger runtime evidence because its throughput was
  measured with controlled workloads, reproduced, and supplemented by repeated
  loading and persistent-session tests.
- Their observed generation speeds are in a similar range on this machine, but
  the runs used different model formats, offload strategies, prompts, and
  measurement methods.
- Model size, parameter count, quantization label, and token throughput alone
  are insufficient to declare one model better.

## What this comparison does not establish

This document does not establish:

- a common quality score;
- a common coding benchmark;
- equivalent prompt-processing throughput;
- equivalent memory accounting;
- an OOM boundary;
- concurrent serving behavior;
- performance on another GPU or backend;
- Vulkan support;
- a general model ranking.

A stricter head-to-head comparison would require new tests with identical
prompts, context, output budgets, benchmark commands, session state, telemetry,
and scoring rules. That work is intentionally outside this documentary
comparison.

## Evidence

### Ornith

- [GTX 1060 benchmark notes](../profiles/nvidia/pascal/gtx-1060-6gb/benchmarks.md#ornith-10-9b-interactive-validation)
- [Aider validation](../integrations/aider/README.md#ornith-10-9b-validation)

### Bonsai

- [Experimental integration](../experiments/bonsai-27b/)
- [Runtime profile](../results/maintainer/nvidia/pascal/gtx-1060-6gb/bonsai-27b-q1_0/runtime-profile.md)
- [Controlled benchmark](../results/maintainer/nvidia/pascal/gtx-1060-6gb/bonsai-27b-q1_0/benchmark.md)
- [Coding evaluation](../results/maintainer/nvidia/pascal/gtx-1060-6gb/bonsai-27b-q1_0/coding-evaluation.md)
