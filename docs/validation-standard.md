# Validation result standard

This document defines the project-wide format for recording benchmark,
runtime, workflow, production, and capability evidence.

It complements, rather than replaces, backend- and profile-specific
procedures. [`validation.md`](validation.md) remains the end-to-end CUDA
procedure for the maintainer-tested GTX 1060 6 GB profile.

The standard is designed to answer more than how many tokens per second a
model produces:

> Does the model fit, run reliably, integrate into a real workflow, follow the
> requested constraints, and produce evidence that another person can
> reproduce on the documented hardware?

## Core rules

1. Record measured facts separately from assumptions.
2. Do not describe hardware, a backend, a model, or a workflow as supported
   before it has been validated at the claimed scope.
3. Do not silently change benchmark parameters when comparing results.
4. Keep controlled benchmarks, runtime observations, workflow validation,
   production telemetry, and capability validation separate.
5. Preserve failures and limits as evidence.
6. Use `Not recorded` instead of estimating unavailable values.
7. Keep raw evidence private by default and publish only reviewed, sanitized
   copies.
8. Passing tests or a clean patch validate the resulting change, not every
   explanation produced by the model.

## Model identity and architecture

Every result must record:

- model family and variant;
- canonical source;
- source revision when available;
- GGUF filename and file size;
- SHA-256 for each GGUF file when practical;
- quantization;
- licence or relevant usage constraints;
- architecture: `Dense` or `MoE`;
- total parameters;
- active parameters per token.

Unknown metadata must be recorded as `Not recorded`. It must not be inferred
from a model name alone.

### Dense models

Dense models execute all model parameters for each token.

Canonical display examples:

```text
Qwen2.5 7B Instruct Q4_K_M
Ornith 1.0 9B Q4_K_M
```

Required architecture metadata:

```text
Architecture: Dense
Total parameters: 9B
Active parameters per token: 9B
```

Do not invent active-parameter labels such as `A9B` for dense models.

### Mixture-of-Experts models

Mixture-of-Experts models store many experts but activate only a subset for
each token.

Canonical display example:

```text
Model family 35B A3B Q4_K_M
```

This means approximately 35 billion total stored parameters and approximately
3 billion active parameters per token.

Record the expert count and experts active per token when known. Memory
requirements are driven largely by total stored parameters, while compute
throughput may be closer to the active parameter count. A `35B A3B` model must
not be described as equivalent to a dense 3B model: routing, memory bandwidth,
quantization, backend implementation, offload, context, cache layout, and
kernel efficiency also affect real performance.

The `A3B` label is architecture metadata, not a performance guarantee.

## Validation status

Validation status describes who reproduced the result and whether it belongs
inside the current project scope.

| Status | Meaning |
|---|---|
| Maintainer tested | Reproduced by the maintainer on documented hardware |
| Community tested | Reproduced by a contributor with sufficient evidence |
| Expected | Technically plausible but not measured |
| Unverified | Not tested and not assumed to work |
| Unsupported | Outside current scope or known not to work |

A community result does not automatically make its backend or hardware
supported by the repository scripts.

## Evidence maturity

Evidence maturity is separate from validation status.

| Maturity | Meaning |
|---|---|
| Experimental | One preliminary run or incomplete evidence |
| Reproduced | Repeated consistently in one environment |
| Independently reproduced | Repeated by another contributor |
| Reference | Maintained project baseline |

For example:

```text
Validation status: Community tested
Evidence maturity: Experimental
```

Do not collapse status and maturity into one ambiguous label.

## Evidence categories

A result may contain more than one category. Each category must keep its own
observations, acceptance criteria, and assessment.

### Category A — Reproducible benchmark

Purpose: measure prompt processing and generation under a controlled workload,
normally with `llama-bench`.

Record:

- exact command or commands and execution count;
- repository revision and project version, or an explicit `Not applicable`
  when repository code was not used;
- runtime source, `llama.cpp` revision, and build;
- backend and selected device;
- GPU, VRAM, host OS, and driver;
- model identity, hashes, quantization, and architecture;
- context, GPU layers, and Flash Attention;
- prompt-processing and generation workloads;
- repetitions, mean, and deviation;
- desktop or competing GPU load;
- warnings, CPU fallback evidence, OOM, crash, or successful completion.

A benchmark does not prove coding quality, instruction following, semantic
correctness, long-session stability, or production latency.

Results are directly comparable only when material workload and runtime
parameters match. Cross-backend, cross-OS, cross-driver, cross-revision, or
different-load comparisons must be labelled approximate.

### Category B — Runtime profile

Purpose: establish whether a model runs reliably under a practical
configuration.

Record:

- context, batch, and micro-batch;
- GPU and CPU offload;
- free and peak observed VRAM;
- desktop activity;
- temperatures, power, and load time when available;
- session stability;
- OOM boundary or failed configurations;
- backend warnings;
- selected-device and CPU-fallback evidence.

Interactive prompt-processing values depend on the prompt and accumulated
history. They must not be presented as equivalent to controlled `pp512`
results.

### Category C — Workflow validation

Purpose: validate a real integration such as CLI, HTTP server, Aider, OpenCode,
or a future editor or agent workflow.

Record:

- integration and version;
- runtime configuration;
- task description and preserved prompt;
- files made available to the model;
- edit or output format;
- permitted commands and security boundaries;
- generated changes;
- tests, lint, and `git diff --check`;
- self-correction;
- instruction-following failures;
- context exhaustion;
- inaccurate explanations;
- final assessment.

Runtime success, valid edit syntax, instruction following, factual accuracy,
and code quality are separate observations.

### Category D — Production telemetry

Purpose: describe repeated real use over time.

Record:

- observation period and request count;
- input and output token distribution;
- median and tail latency;
- failures, OOM events, and restarts;
- throughput and concurrency;
- temperature and power when available;
- runtime configuration and model version;
- whether telemetry is raw, sampled, or aggregated.

Production telemetry must never be presented as a controlled benchmark.

### Category E — Capability validation

Purpose: measure what a model can do rather than how fast it runs.

Possible areas include coding, instruction following, structured output, JSON,
tool use, multilingual behaviour, reasoning, long context, and factual
accuracy.

Use small reproducible tasks, explicit acceptance criteria, saved outputs, and
separate observations for first-attempt and corrected success. Avoid vague
claims such as “good”, “smart”, or “production ready”.

## Common result metadata

Every published result must include:

```markdown
# Result title

- Validation status:
- Evidence maturity:
- Evidence categories:
- Contributor:
- Date:
- Repository commit:
- Project version:
- Source submission:

## Hardware and host

- GPU:
- GPU architecture:
- VRAM:
- CPU:
- System RAM:
- Host OS:
- Kernel:
- Driver:
- Container runtime:
- Desktop active:
- Free VRAM before testing:

## Backend

- Backend:
- Selected device:
- Device-selection evidence:
- CPU fallback evidence:
- llama.cpp revision:
- llama.cpp build:

## Model

- Display name:
- Source:
- Source revision:
- GGUF filename:
- File size:
- SHA-256:
- Quantization:
- Architecture:
- Total parameters:
- Active parameters per token:
- Expert count:
- Experts active per token:
- Licence notes:

## Result categories

Record each applicable category in its own section.

## Warnings, failures, and limitations

- Warnings:
- Failed configurations:
- OOM or crash:
- Missing evidence:
- Comparison limitations:

## Evidence

- Sanitized files:
- Raw evidence retained privately:
```

Use `Not applicable` when a field does not apply and `Not recorded` when it was
not captured.

## Evidence handling and sanitization

Keep original evidence unchanged in private local storage. A sanitized copy may
remove usernames, private paths, hostnames, credentials, tokens, hardware
identifiers, private runtime locations, and unrelated process information.

Sanitization must not change benchmark values, material commands, warnings,
failures, revisions, model identity, or acceptance outcomes.

Do not commit model files, credentials, generated validation archives, or raw
logs containing private system information.

## Hardware profiles and result submissions

A hardware profile and a result submission are related but different:

- a profile describes a maintained, tested, or expected configuration;
- a result records one piece of evidence obtained under specific conditions.

One community benchmark must not be copied into a profile as though repository
scripts reproduced it. Likewise, one validated device must not be used to
claim support for an entire vendor or backend.

Use the category templates under [`results/templates/`](../results/templates/)
for new submissions. Community evidence should normally be stored under the
hierarchy documented in [`results/README.md`](../results/README.md).

## Review checklist

- [ ] Model identity and architecture are explicit.
- [ ] Dense and MoE naming follows this standard.
- [ ] Validation status and evidence maturity are separate.
- [ ] Evidence categories are identified.
- [ ] Benchmark parameters are complete and unchanged when compared.
- [ ] Backend and selected-device evidence are present.
- [ ] CPU fallback, OOM, crashes, and warnings are recorded.
- [ ] Runtime observations are not presented as controlled benchmarks.
- [ ] Workflow success is separated from instruction following and quality.
- [ ] Production telemetry is not presented as `llama-bench`.
- [ ] Missing values are not estimated.
- [ ] Published evidence is sanitized without altering material results.
- [ ] Support claims remain limited to the reproduced scope.
