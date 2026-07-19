# Validation results

This directory stores normalized evidence collected under
[`docs/validation-standard.md`](../docs/validation-standard.md).

A result records one test or observation under specific conditions. It does
not automatically create or change a hardware profile, and it does not expand
the project's support claims beyond the reproduced scope.

## Choose a template

Use the template that matches the primary evidence category:

| Category | Template | Purpose |
|---|---|---|
| Reproducible benchmark | [`benchmark.md`](templates/benchmark.md) | Controlled prompt-processing and generation measurements |
| Runtime profile | [`runtime-profile.md`](templates/runtime-profile.md) | Fit, offload, memory, stability, and failure boundaries |
| Workflow validation | [`workflow-validation.md`](templates/workflow-validation.md) | CLI, server, Aider, OpenCode, or another integration |
| Production telemetry | [`production-telemetry.md`](templates/production-telemetry.md) | Repeated real-world use over an observation period |
| Capability validation | [`capability-validation.md`](templates/capability-validation.md) | Reproducible task quality and acceptance criteria |

A submission may contain more than one category. Use one primary template and
add clearly separated sections from the other applicable templates rather than
mixing unlike measurements in one table.

## Suggested result location

Community results should use a stable, descriptive path:

```text
results/community/<vendor>/<architecture>/<gpu>/<result-id>/README.md
```

Use lowercase path components and hyphens. The result identifier should remain
meaningful without relying on an issue number alone.

Example:

```text
results/community/amd/rdna4/radeon-ai-pro-r9700/qwen2.5-7b-vulkan-windows/README.md
```

This path records where the evidence came from; it does not imply that the
backend, operating system, or GPU is supported by repository scripts.

Maintainer reference results may remain with their hardware profile when they
define that profile's maintained baseline. Model-specific, workflow-specific,
or external results should normally use `results/`.

## Submission rules

1. Start from the closest template and keep all required headings.
2. Use `Not recorded` for evidence that was not captured.
3. Use `Not applicable` only when a field genuinely does not apply.
4. Preserve exact benchmark parameters and commands.
5. Record failed attempts, warnings, fallback, OOM, and crashes.
6. Separate measured observations from interpretation.
7. Use navigable Markdown links for the source issue, discussion, pull request,
   or other public submission and for every published evidence attachment.
   Describe private evidence without inventing a link.
8. Prefer stable repository or GitHub attachment URLs over copied filenames
   without destinations.
9. Credit every contributor who collected or prepared the evidence.
10. Do not turn one result into a vendor-wide or backend-wide support claim.
11. Do not require a rerun solely to fill fields that did not exist when a
    valuable historical result was collected.

## Review flow

Before accepting a result:

- verify its model identity and Dense or MoE metadata;
- verify validation status and evidence maturity separately;
- check that the selected template matches the evidence;
- check commands, revisions, device selection, and fallback evidence;
- check comparison limitations;
- inspect sanitization;
- confirm that README support statements remain unchanged unless a separate,
  fully reproduced implementation justifies changing them.

Templates define the expected shape of new evidence. They are not a substitute
for reviewing the actual logs, outputs, and limitations.
