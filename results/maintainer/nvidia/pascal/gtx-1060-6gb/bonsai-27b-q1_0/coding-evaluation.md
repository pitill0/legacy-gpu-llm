# Bonsai 27B Q1_0 coding evaluation on NVIDIA GTX 1060 6 GB

- Validation status: Maintainer tested
- Evidence maturity: Experimental
- Primary evidence category: Capability evaluation
- Additional evidence categories: Runtime profile
- Contributor: `pitill0`
- Date: 2026-07-19
- Repository commit: `455e806217b7766faf17a70d438abf7fb3d6f24d`
- Project version: `0.1.0`
- Source submission: Not applicable

## Scope

This evaluation measures a small, verifiable Python bug-fixing task. It is not a
general coding benchmark and does not establish broad software-engineering
capability.

The model was asked to:

- fix a batching function that incorrectly required `len()` and slicing;
- support arbitrary iterables, including generators;
- preserve input order;
- yield the final incomplete batch;
- validate `batch_size`;
- preserve lazy consumption;
- add useful tests;
- return a directly applicable unified git diff.

Hidden tests covered generator input, incomplete batches, falsey values, batch
sizes larger than the input, invalid batch sizes, and lazy consumption.

## Runtime

- Model: Bonsai 27B Q1_0
- Runtime: `llama.cpp` build `10001`, revision `657e0112`
- Backend: CUDA
- GPU: NVIDIA GeForce GTX 1060 6 GB
- Context: 4096
- GPU layers requested: 99
- Flash Attention: off
- Persistent server session: Yes
- Reasoning: off

## Attempt 1: baseline prompt

The first response returned a complete Python file instead of a unified diff.

Observed outcome:

- bug identification: Pass;
- lazy iterable implementation: Pass;
- final incomplete batch: Pass;
- input order preservation: Pass;
- invalid batch-size logic: Pass when the generator is consumed;
- unified diff format: Fail;
- direct applicability with `git apply`: Fail;
- generated tests: Fail.

The generated implementation was logically correct, but the response mixed
implementation and tests in one Python block. The tests also omitted
`import pytest` and did not consume the generator when checking `ValueError`.

## Attempt 2: strict patch contract

The second prompt required the response to begin with an exact `diff --git`
header, prohibited Markdown and prose, and explicitly required normal
`--- a/...` and `+++ b/...` headers.

Observed outcome:

- response started with the required `diff --git` header: Pass;
- Markdown or prose removed: Pass;
- files separated into distinct diff sections: Pass;
- implementation logic: Pass;
- unified diff syntax: Fail;
- direct applicability with `git apply`: Fail;
- generated tests: Fail.

The response omitted both `--- a/...` headers. It also used `pytest` without
importing it and created a generator test whose input and expected values did
not match.

## Attempt 3: feedback-driven repair

The third prompt included the previous response and explicit validation
feedback:

1. add the missing `--- a/...` headers;
2. import `pytest`;
3. correct the generator test range.

Observed outcome:

- imported `pytest`: Pass;
- corrected generator input and expected values: Pass;
- preserved the correct lazy implementation: Pass;
- consumed the generator inside `pytest.raises`: Pass;
- repaired missing `--- a/...` headers: Fail;
- direct applicability with `git apply`: Fail.

The model corrected two of the three concrete issues but repeated the same
unified-diff header failure.

## Evaluation summary

| Criterion | Result |
|---|---:|
| Bug identification | Pass |
| Correct batching algorithm | Pass |
| Arbitrary iterable support | Pass |
| Generator support | Pass |
| Lazy consumption | Pass |
| Final incomplete batch | Pass |
| Input-order preservation | Pass |
| Invalid batch-size handling | Pass |
| Feedback-driven correction | Partial pass |
| Generated tests | Fail |
| Unified diff syntax | Fail consistently |
| Direct `git apply` workflow | Fail consistently |

## Assessment

- Coding-reasoning status: Functional on this small task
- Patch-generation status: Not reliable
- Practical use: Suitable for explanations, candidate implementations, and
  complete-file output that is reviewed before use
- Unsafe workflow: Passing model output directly to `git apply` without
  validation
- Overall task result: Fail, because the required deliverable was a directly
  applicable patch

The evaluation supports the following bounded conclusion:

> Bonsai 27B Q1_0 can identify and solve a small Python iterator bug on a GTX
> 1060 6 GB, and can partially correct its own output from explicit feedback.
> It did not produce a syntactically valid unified git diff in three attempts,
> so direct patch application is not a reliable workflow for this model and
> quantization.

## Evidence

- Attempt 1 raw response and API result: Retained locally
- Attempt 2 raw response, patch, and API result: Retained locally
- Attempt 3 raw response and API result: Retained locally
- Hidden tests: Retained locally
- Raw evidence retained privately: Yes
- Missing evidence: Additional tasks, languages, repositories, larger code
  context, compilation tasks, refactoring tasks, and evaluation by another
  contributor
