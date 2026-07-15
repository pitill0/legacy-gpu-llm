# OpenCode integration

This optional integration runs OpenCode in a separate container and connects it to the project's existing CUDA-enabled `llama-server` container through a private Podman pod network.

The first integration deliberately uses the already validated Qwen2.5 7B Instruct Q4_K_M model. A future Qwen2.5-Coder 7B profile can reuse the same architecture by changing the model file, stable model alias, and OpenCode model metadata.

## Architecture

```text
Podman pod
├── llama-server
│   ├── NVIDIA CDI device
│   ├── model directory mounted read-only
│   └── OpenAI-compatible API on 127.0.0.1:8080 inside the pod
└── OpenCode
    ├── project mounted read-write at /workspace
    ├── no GPU access
    └── no host port publication
```

The `llama.cpp` image remains unchanged. OpenCode is built from its own `Containerfile` and is pinned independently.

## Build

Build the existing inference image first:

```bash
./scripts/build
```

Then build the OpenCode image:

```bash
./scripts/build-opencode
```

The default OpenCode version is pinned in `integrations/opencode/Containerfile`. Override it explicitly when testing an upgrade:

```bash
OPENCODE_VERSION=1.17.20 ./scripts/build-opencode
```

## Run

Pass the validated GGUF model and the project to expose as the workspace:

```bash
./scripts/run-opencode \
  "$HOME/models/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf" \
  /absolute/path/to/project
```

For split GGUF models, all shards must remain in the same directory. The model directory is mounted read-only.

The project is mounted read-write because OpenCode must be able to prepare edits. Start with a clean Git worktree and review every requested shell command or edit before approving it.

## Defaults and overrides

| Variable | Default | Purpose |
|---|---|---|
| `OPENCODE_IMAGE_NAME` | `localhost/legacy-gpu-opencode:1.17.20` | Local OpenCode image |
| `OPENCODE_VERSION` | `1.17.20` | OpenCode package version used during build |
| `OPENCODE_MODEL_ID` | `qwen2.5-7b-instruct` | Stable alias exposed by `llama-server` |
| `OPENCODE_CONTEXT_SIZE` | `12288` | Context window used by the OpenCode server |
| `OPENCODE_N_GPU_LAYERS` | `24` | GPU layers used by the validated OpenCode profile |
| `LLAMA_SERVER_WAIT_SECONDS` | `120` | Maximum startup wait before OpenCode exits |
| `KEEP_POD` | `0` | Set to `1` to preserve the pod after OpenCode exits |

Most inference settings still come from the selected hardware profile.
OpenCode uses integration-specific defaults for context size and GPU
offload, which can be overridden explicitly:

```bash
OPENCODE_CONTEXT_SIZE=12288 OPENCODE_N_GPU_LAYERS=24 \
  ./scripts/run-opencode /path/to/model.gguf /path/to/project
```

Additional arguments after the workspace path are passed to OpenCode:

```bash
./scripts/run-opencode /path/to/model.gguf /path/to/project --help
```

## Security boundaries

The integration intentionally:

- mounts only the selected model directory and workspace;
- gives the GPU device only to `llama-server`;
- does not publish the model API on a host port;
- does not mount the host home directory, SSH keys, Git credentials, or Podman socket;
- disables OpenCode web access in its default configuration;
- asks before shell commands and file edits;
- denies access outside `/workspace` through OpenCode permissions.

Container isolation does not make an untrusted repository safe. Inspect the repository and its instructions before allowing commands.

## Initial validation tasks

Use small, observable tasks before attempting autonomous changes:

1. Ask OpenCode to describe the repository structure.
2. Ask it to explain one named file.
3. Ask it to locate where one option is defined.
4. Request a one-file change and inspect the proposed edit.
5. Allow one test command and verify the output.
6. Ask it to interpret and correct a deliberately simple failure.

Record tool-call failures separately from code-quality failures. This helps distinguish model limitations from integration problems.
