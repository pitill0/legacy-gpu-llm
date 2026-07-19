# Aider integration

This optional integration runs Aider in a separate container and connects it
to the project's existing CUDA-enabled `llama-server` container through a
private Podman pod network.

The initial profile uses the already validated Qwen2.5 7B Instruct Q4_K_M
model. Aider communicates with `llama-server` through its OpenAI-compatible
API and does not require direct GPU access.

## Architecture

```text
Podman pod
├── llama-server
│   ├── NVIDIA CDI device
│   ├── model directory mounted read-only
│   └── OpenAI-compatible API on 127.0.0.1:8080 inside the pod
└── Aider
    ├── project mounted read-write at /workspace
    ├── no GPU access
    └── no host port publication
```

The `llama.cpp` image remains unchanged. Aider is built from its own
`Containerfile` and is pinned independently.

## Build

Build the existing inference image first:

```bash
./scripts/build
```

Then build the Aider image:

```bash
./scripts/build-aider
```

The default Aider version is pinned in `integrations/aider/Containerfile`.
Override it explicitly when testing an upgrade:

```bash
AIDER_VERSION=0.86.2 ./scripts/build-aider
```

## Run

Pass the validated GGUF model and the project to expose as the workspace:

```bash
./scripts/run-aider \
  "$HOME/models/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf" \
  /absolute/path/to/project
```

For split GGUF models, all shards must remain in the same directory. The
model directory is mounted read-only.

The workspace is mounted read-write because Aider edits files directly.
Start with a clean Git worktree and review the resulting diff before
committing. Automatic commits are disabled by default.

## Defaults and overrides

| Variable | Default | Purpose |
|---|---|---|
| `AIDER_IMAGE_NAME` | `localhost/legacy-gpu-aider:0.86.2` | Local Aider image |
| `AIDER_VERSION` | `0.86.2` | Aider package version used during build |
| `AIDER_MODEL_ID` | `qwen2.5-7b-instruct` | Stable alias exposed by `llama-server` |
| `AIDER_CONTEXT_SIZE` | `12288` | Context window used by the Aider server |
| `AIDER_N_GPU_LAYERS` | `24` | GPU layers used by the initial Aider profile |
| `AIDER_EDIT_FORMAT` | `diff` | Aider edit format used by the entrypoint |
| `LLAMA_SERVER_WAIT_SECONDS` | `120` | Maximum startup wait before Aider exits |
| `KEEP_POD` | `0` | Set to `1` to preserve the pod after Aider exits |

Most inference settings still come from the selected hardware profile. Aider
uses integration-specific defaults for context size and GPU offload:

```bash
AIDER_CONTEXT_SIZE=12288 AIDER_N_GPU_LAYERS=24 \
  ./scripts/run-aider /path/to/model.gguf /path/to/project
```

The validated edit format defaults to `diff`. It can be changed explicitly for
testing or for another model:

```bash
AIDER_EDIT_FORMAT=whole \
  ./scripts/run-aider /path/to/model.gguf /path/to/project
```

Additional arguments after the workspace path are passed directly to Aider:

```bash
./scripts/run-aider /path/to/model.gguf /path/to/project --help
```

The entrypoint starts Aider with the currently validated defaults:

- diff edit format;
- a 1024-token repository map;
- no automatic or dirty-worktree commits;
- no automatic `.gitignore` changes;
- no analytics or update checks;
- no shell-command suggestions.

The edit format is configured with `AIDER_EDIT_FORMAT`. Other options can be
overridden by passing a later command-line option when Aider supports the
corresponding inverse flag.

## Validated profile and known limitations

The default configuration reflects the profile currently validated on legacy
hardware with Qwen2.5 7B Instruct Q4_K_M and the pinned `llama.cpp`
revision used by this project.

The `diff` edit format is the validated default. The `whole` edit format was
tested during integration work but frequently produced unreliable or
destructive edits, including unnecessary rewrites of unrelated sections.

Current observations from validation:

- file and documentation analysis works well when the relevant files are
  explicitly added to the chat;
- focused edits are significantly more reliable with the `diff` edit format;
- generated diffs should always be reviewed before accepting changes;
- the model may invent implementation details when asked about files that
  have not been added to the current conversation context;
- explanations of existing code are generally useful but should still be
  verified against the actual source when making important changes.

For code analysis, explicitly add every relevant file before asking the
question:

```text
/add prt-snapshot
/ask Explain exactly how restore is implemented. Base the answer only on the
file contents and do not invent missing behavior.
```

Using `/ask` avoids requesting an edit, but its answer is only grounded in the
files available in the current conversation context.

The recommended workflow is to add only the files relevant to the task,
perform small edits, and review the resulting Git diff after every change.

## Ornith 1.0 9B validation

Ornith 1.0 9B Q4_K_M was also validated with Aider on the maintainer-tested
GTX 1060 6 GB profile. This was an experimental model-specific run rather
than a change to the integration defaults.

The validation used:

| Setting | Value |
|---|---|
| GPU | NVIDIA GTX 1060 6 GB |
| Aider | 0.86.2 |
| Edit format | `diff` |
| Context size | 4096 |
| GPU layers | 24 |
| Prompt batch size | 128 |
| Micro-batch size | 64 |
| Flash Attention | off |

The model was launched with explicit overrides:

```bash
AIDER_MODEL_ID=ornith-1.0-9b \
AIDER_CONTEXT_SIZE=4096 \
AIDER_N_GPU_LAYERS=24 \
AIDER_EDIT_FORMAT=diff \
BATCH_SIZE=128 \
UBATCH_SIZE=64 \
FLASH_ATTENTION=off \
./scripts/run-aider \
  /path/to/ornith-1.0-9b-Q4_K_M.gguf \
  /path/to/test-repository
```

The test repository contained one small Python function and two existing
pytest tests. Ornith was asked to add strict TCP port validation and exactly
five new test functions.

Observed results:

- Aider startup and the OpenAI-compatible connection succeeded;
- both files were added to the chat and edited through valid SEARCH/REPLACE
  blocks;
- Aider applied the generated patches automatically;
- the implementation correctly restricted input to ASCII decimal digits and
  ports from 1 through 65535;
- the first edit interpreted the exact test-count requirement too loosely by
  creating one parametrized test;
- after a short corrective prompt, Ornith changed only the requested test file
  and produced exactly five new test functions;
- the final test suite completed with `7 passed in 0.01s`;
- `git diff --check` completed without errors.

A longer preliminary conversation exhausted the validated 4096-token context
before the model returned a diff. Starting a fresh session and issuing the
compact edit request directly completed successfully. At this context size,
small sessions with only the necessary files are therefore recommended.

The model also made inaccurate claims while explaining Python's `int()`
behaviour during the preliminary analysis. Generated explanations and edits
must still be reviewed against the source and tested independently.

**Assessment:** functional with limitations. Ornith can complete small,
focused Aider workflows on this profile, and it responds well to precise
corrective prompts. First-attempt compliance with strict constraints is less
reliable, and verbose conversations can exhaust the 4096-token context.

## Security boundaries

The integration intentionally:

- mounts only the selected model directory and workspace;
- gives the GPU device only to `llama-server`;
- does not publish the model API on a host port;
- does not mount the host home directory, SSH keys, Git credentials, or
  Podman socket;
- disables analytics, update checks, and shell-command suggestions;
- leaves commits under the user's control.

Container isolation does not make an untrusted repository safe. Inspect the
repository and review every generated diff before committing it.

## Initial validation tasks

Start with small, observable tasks:

1. Ask Aider to explain one explicitly added file without editing it.
2. Add one small source file and request a one-line change.
3. Inspect the generated diff before accepting further work.
4. Run the project's tests manually outside Aider.
5. Record context failures separately from edit-format failures.
6. Compare response quality and resource usage with OpenCode.
