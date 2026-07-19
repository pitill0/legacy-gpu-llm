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

## Capability area

- Capability: <coding / instruction following / JSON / tool use / multilingual / reasoning / long context / factual accuracy / other>
- Task identifier: <stable name>
- Task version: <version>
- Runtime configuration: <context, offload, temperature, seed when available>

## Task definition

- Inputs and files: <inputs>
- Exact prompt:

```text
<prompt>
```

- Permitted tools: <tools or None>
- Acceptance criteria:

  - <objective criterion>
  - <objective criterion>

- Evaluation method: <automated / human-reviewed / mixed>
- Evaluator: <person, script, or test suite>

## First attempt

- Output: <path, link, or preserved output>
- Criteria passed: <count or list>
- Criteria failed: <count or list>
- Invalid or malformed output: <details or None>
- Factual errors: <details or None observed>
- Instruction-following failures: <details or None observed>

## Correction, when allowed

- Correction allowed by task: <yes/no>
- Corrective prompt: <prompt or Not applicable>
- Corrected output: <path, link, or Not applicable>
- Criteria passed after correction: <count or list>

## Assessment

- First-attempt result: <pass/fail/partial>
- Corrected result: <pass/fail/partial/Not applicable>
- Reproducibility: <repeat count and consistency>
- Final assessment: <evidence-based assessment>

## Evidence

- Sanitized inputs: <path or link>
- Saved outputs: <path or link>
- Evaluation script or tests: <path or link>
- Raw evidence retained privately: <yes/no>
- Missing evidence: <fields or None>

## Limitations

<Limits of the task, evaluator, sample size, and generalization.>
