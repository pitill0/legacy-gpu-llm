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

## Runtime configuration

- Exact command:

```bash
<command>
```

- Context: <tokens>
- Batch / micro-batch: <values>
- GPU layers or offload: <value>
- CPU offload: <value>
- Flash Attention: <on/off/Not applicable>
- KV cache configuration: <configuration or Not recorded>

## Memory and loading

- Free VRAM before loading: <value or Not recorded>
- Peak observed VRAM: <value or Not recorded>
- Process VRAM: <value or Not recorded>
- Model load time: <value or Not recorded>
- Desktop or competing load: <description>

## Stability observations

- Observation duration: <duration>
- Short generation: <pass/fail>
- UTF-8 generation: <pass/fail/Not tested>
- Repeated requests: <count or Not tested>
- OOM boundary: <configuration or Not established>
- Backend warnings: <warnings or None observed>
- Crash or restart: <details or None observed>
- Accidental CPU fallback: <not observed / observed / Not recorded>

## Failed configurations

| Configuration | Outcome | Evidence |
|---|---|---|
| <settings> | <OOM, crash, fallback, unstable, other> | <path or summary> |

Use `None recorded` when no failed configuration was tested. Do not omit known
failed attempts.

## Assessment

- Runtime status: <functional / functional with limitations / failed>
- Stable configuration: <settings>
- Scope: <what this result does and does not establish>

## Evidence

- Sanitized runtime log: <path or link>
- Sanitized device and memory evidence: <path or link>
- Raw evidence retained privately: <yes/no>
- Missing evidence: <fields or None>
