# <Result title>

- Validation status: <Maintainer tested / Community tested / Expected / Unverified / Unsupported>
- Evidence maturity: <Experimental / Reproduced / Independently reproduced / Reference>
- Primary evidence category: <category>
- Additional evidence categories: <categories or Not applicable>
- Contributor: <name or handle>
- Date: <YYYY-MM-DD>
- Repository commit: `<commit or Not applicable when repository code was not used>`
- Project version: `<version or Not applicable>`
- Repository workflow used: <yes/no and explanation>
- Source submission: <navigable Markdown link or Not applicable>

## Hardware and host

- GPU: <vendor and exact model>
- GPU architecture: <architecture>
- VRAM: <capacity>
- CPU: <model or Not recorded>
- System RAM: <capacity or Not recorded>
- Host OS: <name and version>
- Kernel: <version or Not applicable>
- Driver: <driver and version>
- Container runtime: <runtime and version or Not applicable>
- Desktop active: <yes/no/Not recorded>
- Free VRAM before testing: <value or Not recorded>

## Backend

- Backend: <CUDA / Vulkan / CPU / other>
- Selected device: <device>
- Device-selection evidence: <log, command, or attachment>
- CPU fallback evidence: <how fallback was excluded or observed>
- Runtime source: <repository, release, package, or existing build>
- `llama.cpp` revision: `<full revision or Not recorded>`
- `llama.cpp` build: `<build>`

## Model

- Display name: <family + total size [+ active size for MoE] + quantization>
- Source: <canonical source>
- Source revision: <revision or Not recorded>
- GGUF filename: `<filename>`
- File size: <size>
- SHA-256: `<hash or Not recorded>`
- Quantization: <quantization>
- Architecture: <Dense / MoE>
- Total parameters: <value>
- Active parameters per token: <value>
- Expert count: <value or Not applicable / Not recorded>
- Experts active per token: <value or Not applicable / Not recorded>
- Licence notes: <notes or Not recorded>

## Benchmark configuration

- Exact command or commands:

```text
<command for each configuration>
```

- Command executions: <count per command>
- Tool repetitions per workload: <count>
- Context: <tokens or Not applicable>
- GPU layers or offload: <value>
- Flash Attention: <on/off/Not applicable>
- Batch / micro-batch: <values>
- Prompt-processing workload: <for example pp512>
- Generation workload: <for example tg128>
- Competing GPU load: <description or Not recorded>

## Results

| Workload | Mean | Deviation | Unit |
|---|---:|---:|---|
| <prompt workload> | <value> | <value> | t/s |
| <generation workload> | <value> | <value> | t/s |

## Runtime outcome

- Selected backend confirmed: <yes/no and evidence>
- Accidental CPU fallback: <not observed / observed / Not recorded>
- OOM: <not observed / observed>
- Crash: <not observed / observed>
- Warnings: <warnings or None observed>

## Comparison scope

- Directly comparable baseline: <result or None>
- Material differences: <OS, backend, driver, revision, load, or settings>
- Interpretation: <measured interpretation without support overclaim>

## Evidence

- Sanitized command output: <path or link>
- Sanitized environment evidence: <path or link>
- Raw evidence retained privately: <yes/no>
- Missing evidence: <fields or None>

## Limitations

<Limitations, failed configurations, and values that must not be inferred.>
