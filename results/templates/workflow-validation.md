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

## Integration

- Integration: <CLI / HTTP server / Aider / OpenCode / other>
- Integration version: <version or repository revision>
- Security boundaries: <mounts, networking, command permissions>
- Runtime configuration: <context, offload, batch, Flash Attention>

## Task

- Repository or fixture: <description>
- Initial state: <clean worktree, existing tests, relevant files>
- Files provided to the model: <files>
- Exact or preserved prompt:

```text
<prompt>
```

- Edit or output format: <format>
- Permitted commands: <commands or None>
- Acceptance criteria:

  - <criterion>
  - <criterion>

## First attempt

- Output parsed or applied: <yes/no>
- Functional result: <pass/fail>
- Instruction-following result: <pass/fail>
- Tests: <result or Not run>
- Lint/static checks: <result or Not run>
- `git diff --check`: <result or Not run>
- Inaccurate explanations: <details or None observed>
- Context exhaustion: <yes/no>
- Observations: <details>

## Correction, when required

- Corrective prompt: <prompt or Not applicable>
- Files changed during correction: <files or Not applicable>
- Self-correction result: <result or Not applicable>

## Final result

- Changes produced: <summary>
- Tests: <command and result>
- Lint/static checks: <command and result>
- `git diff --check`: <result>
- Acceptance criteria met: <yes/no, with exceptions>
- Final assessment: <functional / functional with limitations / failed>

## Evidence

- Sanitized conversation or transcript: <path or link>
- Sanitized diff: <path or link>
- Test output: <path or link>
- Raw evidence retained privately: <yes/no>
- Missing evidence: <fields or None>

## Limitations

<Separate runtime, edit-format, instruction-following, factual, and code-quality limitations.>
