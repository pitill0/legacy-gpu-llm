# <Result title>

- Validation status: <Maintainer tested / Community tested / Expected / Unverified / Unsupported>
- Evidence maturity: <Experimental / Reproduced / Independently reproduced / Reference>
- Primary evidence category: <category>
- Additional evidence categories: <categories or Not applicable>
- Contributor: <name or handle>
- Date: <YYYY-MM-DD>
- Repository commit: `<commit>`
- Project version: `<version>`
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
- `llama.cpp` revision: `<revision>`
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

## Observation scope

- Observation period: <start and end>
- Service or workflow: <description>
- Runtime configuration: <context, offload, batch, concurrency>
- Telemetry type: <raw / sampled / aggregated>
- Sampling or aggregation method: <method>

## Workload

- Request count: <count>
- Concurrent requests: <distribution or Not recorded>
- Input tokens: <distribution or Not recorded>
- Output tokens: <distribution or Not recorded>
- Request types: <description>

## Latency and throughput

| Metric | Value |
|---|---:|
| Median latency | <value> |
| p95 latency | <value or Not recorded> |
| p99 latency | <value or Not recorded> |
| Throughput | <value and unit> |

## Reliability

- Successful requests: <count or rate>
- Failures: <count and categories>
- OOM events: <count>
- Restarts: <count>
- Time unavailable: <duration or Not recorded>
- Degraded periods: <description or None observed>

## Resource observations

- VRAM distribution: <values or Not recorded>
- Temperature: <values or Not recorded>
- Power: <values or Not recorded>
- Competing load: <description or Not recorded>

## Interpretation

<Describe operational behaviour without presenting telemetry as a controlled
benchmark or generalizing beyond the observation period.>

## Evidence

- Sanitized telemetry export: <path or link>
- Dashboard or query definition: <path or link>
- Raw evidence retained privately: <yes/no>
- Missing evidence: <fields or None>

## Limitations

<Sampling, missing data, workload changes, outages, and comparison limitations.>
