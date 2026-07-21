# legacy-gpu-llm

Give older GPUs a second life running local LLMs with reproducible containers, hardware profiles, and practical low-VRAM configurations.

> [!IMPORTANT]
> Version 0.2.0 keeps the NVIDIA GeForce GTX 1060 6 GB CUDA profile as the primary maintainer-tested configuration while adding evidence-scoped Vulkan validation, experimental coding-model tracks, and optional OpenCode and Aider integrations. Contributor results validate only the reported hardware and software combination; they do not imply universal vendor or GPU support.

## Why this project exists

Most local-LLM guides assume recent hardware and generous VRAM. Others stop
when a model technically loads or produces a response.

`legacy-gpu-llm` starts from a more demanding question:

> **We do not ask only "Can it run?"**
>
> **We ask "Can it run well?"**

The project is not about fitting the largest possible model into an older GPU
or treating a successful launch as proof of practical support. It is about
finding configurations that provide useful, efficient, measurable, and
reproducible results on constrained hardware.

The project aims to collect:

- hardware-specific profiles;
- repeatable container builds;
- conservative low-VRAM defaults;
- measured benchmarks;
- clearly labelled community results.

“Legacy” does not mean useless or necessarily unsupported. It refers to hardware that is no longer considered high-end but can still provide useful local inference performance.

## Project philosophy

### Efficiency over mere compatibility

Running a model is not the objective. Running it efficiently is.

The useful result is the balance between model quality, prompt processing,
generation speed, memory use, thermal stability, and sustained reliability.

### Fit is not performance

A model fitting into RAM or VRAM does not mean the system can execute it
efficiently. Capacity is only one constraint; memory bandwidth, latency,
offload behaviour, architecture, and data movement may become the real
bottlenecks.

### Measure, do not assume

Recommendations should be supported by recorded evidence rather than isolated
screenshots, undocumented settings, or claims that a configuration "works."

### Reproducibility is part of the result

Pinned revisions, exact commands, hardware details, runtime settings, and known
limits are not incidental metadata. They are required for a result to be useful
to anyone else.

### Knowledge is the product

Containers, scripts, profiles, and integrations are the laboratory. The lasting
value of the project is the verified knowledge produced by systematic testing
and, where possible, improvements contributed upstream.

## Current support

| Hardware | Backend | Runtime | Status |
|---|---|---|---|
| NVIDIA GTX 1060 6 GB | `llama.cpp` CUDA | Podman + NVIDIA CDI | Maintainer tested |
| NVIDIA GTX 1060 6 GB | `llama.cpp` Vulkan | Podman + NVIDIA CDI | Maintainer tested |
| Other NVIDIA Pascal GPUs | `llama.cpp` CUDA | Podman + NVIDIA CDI | Unverified |
| AMD RX 7800 XT | `llama.cpp` Vulkan | Podman + Mesa/RADV | Contributor benchmark validated |
| Other Vulkan-capable GPUs | `llama.cpp` Vulkan | Backend-specific runtime | Unverified |
| Other AMD / Intel GPUs | `llama.cpp` Vulkan | Mesa/DRI candidate path | Unverified |

The RX 7800 XT result includes model loading, full `29/29` GPU-layer offload,
and a controlled Qwen2.5 7B Instruct Q4_K_M benchmark. It does not yet validate
interactive coding-agent use or long-running application stability. See
[AMD Radeon RX 7800 XT Vulkan benchmark](docs/amd-rx7800xt-vulkan-benchmark.md).

## Tested host

The initial profile was validated with:

- Intel Core i7-7700;
- 32 GB system RAM;
- NVIDIA GeForce GTX 1060 6 GB;
- NVIDIA driver 580.126.18;
- Podman with NVIDIA CDI;
- a Wayland desktop using part of the available VRAM.

The host distribution is not part of the container contract. CRUX Linux was used during development, but any Linux system with a working Podman and NVIDIA CDI setup may be able to use the profile.

## Quick start

### 1. Check the host

```bash
./scripts/check-host
```

This verifies the required commands, the NVIDIA driver, and the presence of the CDI device `nvidia.com/gpu=all`.

### 2. Build the image

```bash
./scripts/build
```

The default image is built for CUDA architecture `61`, which corresponds to the tested Pascal GPU.

The default build is pinned to the `llama.cpp` revision used for the reference profile:

```text
657e01125aa49577a62a5531fde24cbcc007006d
```

A different commit or tag can still be selected explicitly:

```bash
LLAMA_CPP_REF=<commit-or-tag> ./scripts/build
```

Results obtained with another revision should not be assumed to match the published reference benchmarks.

### 3. Run an interactive conversation

```bash
./scripts/run-cli /absolute/path/to/model.gguf
```

Example with the tested Qwen model:

```bash
./scripts/run-cli \
  "$HOME/models/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf"
```

For split GGUF models, place every shard in the same directory. The complete model directory is mounted read-only into the container.

### 4. Run a benchmark

```bash
./scripts/benchmark /absolute/path/to/model.gguf
```

<!-- vulkan-benchmark-quickstart -->

For the experimental Vulkan image:

```bash
./scripts/benchmark-vulkan /absolute/path/to/model.gguf
```

The Vulkan benchmark uses the separately built
`localhost/legacy-gpu-llm:vulkan` image and stores timestamped logs under
`vulkan-result/`.

### 5. Start the HTTP server

```bash
./scripts/run-server /absolute/path/to/model.gguf
```

The server listens on `http://127.0.0.1:8080` by default.

```bash
PORT=9090 ./scripts/run-server /absolute/path/to/model.gguf
```

### 6. Use the model with OpenCode

Build the optional OpenCode integration and launch it with a project workspace:

```bash
./scripts/build-opencode
./scripts/run-opencode \
  /absolute/path/to/model.gguf \
  /absolute/path/to/project
```

This creates a private Podman pod containing the existing GPU-enabled
`llama-server` container and a separate OpenCode container. The model API is
shared only inside the pod and is not published on a host port.

See [`integrations/opencode/`](integrations/opencode/) for architecture,
security boundaries, configuration, and initial validation tasks.

### 7. Use the model with Aider

Build the optional Aider integration and launch it with a project workspace:

```bash
./scripts/build-aider
./scripts/run-aider \
  /absolute/path/to/model.gguf \
  /absolute/path/to/project
```

Aider runs in a separate container, while the GPU-enabled `llama-server`
remains private inside the same Podman pod. The validated edit format defaults
to `diff` and can be overridden with `AIDER_EDIT_FORMAT`. Automatic Aider
commits are disabled so generated changes can be reviewed before committing.

See [`integrations/aider/`](integrations/aider/) for architecture,
configuration, security boundaries, and initial validation tasks.

## GTX 1060 6 GB defaults

The initial profile uses deliberately conservative settings:

```text
CUDA architecture:       61
GPU layers:               99
Context size:             4096
Flash Attention:          off
Prompt batch size:        512
Micro-batch size:         128
```

Why:

- full GPU offload works with the tested 7B Q4_K_M model;
- 4096 context remains stable with the desktop active;
- Flash Attention did not improve Pascal performance in the tests;
- 8192 context exhausted available VRAM in the tested desktop session.

See [`profiles/nvidia/pascal/gtx-1060-6gb/`](profiles/nvidia/pascal/gtx-1060-6gb/) for the profile and measurements.

Read [`docs/validation-standard.md`](docs/validation-standard.md) for the
project-wide evidence categories and metadata. To reproduce the complete
GTX 1060/CUDA procedure, follow [`docs/validation.md`](docs/validation.md).

## Experimental model integrations

Experimental model work is kept separate from the primary
maintainer-tested hardware profile and carries its own scoped evidence.

The first integration targets the official binary
[Bonsai 27B Q1_0](experiments/bonsai-27b/) model using the existing pinned
upstream `llama.cpp` CUDA build. On the maintainer GTX 1060 6 GB it has
reproduced benchmark evidence, a validated 4096-token context, repeated cold
starts, a persistent single-slot server session, and a bounded coding
evaluation. See the integration documentation for exact results and remaining
limitations.

A documentary comparison of the two completed experimental coding-model
tracks is available in
[`docs/ornith-vs-bonsai.md`](docs/ornith-vs-bonsai.md). It uses only existing
evidence and keeps interactive and controlled measurements explicitly
separate.

## Vulkan validation

The NVIDIA Vulkan path has been validated separately from the maintained CUDA
profile on the maintainer GTX 1060 6 GB. The pinned container build detects the
GPU through NVIDIA CDI, loads the split Qwen2.5 7B Instruct Q4_K_M model with
full `29/29` GPU offload, and provides a reproducible `llama-bench` workflow.

The NVIDIA model path is maintainer validated. Contributor evidence also
validated host discovery, DRM render-node passthrough, RADV device discovery,
and `llama.cpp` Vulkan backend initialization on an AMD Radeon RX 7800 XT.
Model loading, GPU offload, throughput, and wider AMD or Intel compatibility
remain contributor-validation targets.

See [`docs/vulkan-validation.md`](docs/vulkan-validation.md) for the evidence
status and [`docs/vulkan-contributor-test.md`](docs/vulkan-contributor-test.md)
for the public test workflow.

## Configuration

All runtime scripts load:

```text
profiles/nvidia/pascal/gtx-1060-6gb/profile.env
```

Environment variables can override profile values without editing the file:

```bash
CONTEXT_SIZE=2048 N_GPU_LAYERS=40 ./scripts/run-cli /path/to/model.gguf
```

Useful variables include:

| Variable | Default | Purpose |
|---|---:|---|
| `IMAGE_NAME` | `localhost/legacy-gpu-llm:0.2.0` | Local container image |
| `LLAMA_CPP_REF` | `657e01125aa49577a62a5531fde24cbcc007006d` | Tested `llama.cpp` revision |
| `CUDA_ARCHITECTURES` | `61` | CUDA architecture passed to CMake |
| `N_GPU_LAYERS` | `99` | Layers offloaded to the GPU |
| `CONTEXT_SIZE` | `4096` | Context window |
| `FLASH_ATTENTION` | `off` | `llama.cpp` Flash Attention setting |
| `BATCH_SIZE` | `512` | Logical prompt batch size |
| `UBATCH_SIZE` | `128` | Physical micro-batch size |
| `GPU_DEVICE` | `nvidia.com/gpu=all` | CDI device name |
| `PORT` | `8080` | Host port used by `run-server` |

Additional `llama.cpp` arguments can be appended after the model path:

```bash
./scripts/run-cli /path/to/model.gguf --temp 0.3 --top-p 0.9
```

## Repository layout

```text
.
├── .github/
│   └── ISSUE_TEMPLATE/
│       └── vulkan-hardware-validation.yml
├── Containerfile
├── Containerfile.vulkan
├── CHANGELOG.md
├── LICENSE
├── README.md
├── VERSION
├── integrations/
│   ├── aider/
│   │   ├── Containerfile
│   │   ├── README.md
│   │   └── entrypoint.sh
│   └── opencode/
│       ├── Containerfile
│       ├── README.md
│       ├── entrypoint.sh
│       └── opencode.json
├── docs/
│   ├── adding-a-profile.md
│   ├── amd-rx7800xt-vulkan-benchmark.md
│   ├── troubleshooting.md
│   ├── validation-standard.md
│   ├── validation.md
│   ├── vulkan-contributor-test.md
│   └── vulkan-validation.md
├── profiles/
│   ├── nvidia/pascal/gtx-1060-6gb/
│   │   ├── README.md
│   │   ├── benchmarks.md
│   │   └── profile.env
│   └── vulkan/
│       ├── mesa-dri.env
│       └── nvidia-cdi.env
└── scripts/
    ├── benchmark
    ├── benchmark-vulkan
    ├── build
    ├── build-aider
    ├── build-opencode
    ├── build-vulkan
    ├── check-host
    ├── check-host-vulkan
    ├── check-vulkan-container
    ├── collect-vulkan-result
    ├── common.sh
    ├── run-aider
    ├── run-cli
    ├── run-opencode
    ├── run-server
    └── vulkan-runtime.sh
```

## Working principles

1. **Efficiency before spectacle.** The largest model that fits is not necessarily the best model the hardware can run.
2. **Measured before claimed.** A profile must distinguish tested results from expectations.
3. **Conservative defaults.** Stable, useful settings matter more than impressive-looking maximums.
4. **Real-world usability.** Throughput is evaluated alongside prompt processing, memory pressure, stability, and practical model quality.
5. **Reproducibility first.** Versions, commands, parameters, and environment details are part of every result.
6. **No model redistribution.** Users provide their own GGUF files and comply with each model licence.
7. **Backend independence over time.** The repository name and profile concept are intentionally broader than a single runtime or vendor.
8. **Community profiles are labelled.** A contributed profile is not automatically maintainer-verified.

## Contributing

The most useful future contributions are reproducible hardware profiles with:

- exact GPU and VRAM;
- driver and runtime information;
- build architecture;
- model filename and quantization;
- context size and offload settings;
- benchmark command and output;
- known failures or limits.

Read [`docs/validation-standard.md`](docs/validation-standard.md) and choose
a template from [`results/templates/`](results/templates/) before submitting
results. Read [`docs/adding-a-profile.md`](docs/adding-a-profile.md) before
proposing a new profile. Vulkan hardware reports can start with the lightweight
[`Vulkan contributor test`](docs/vulkan-contributor-test.md); model download and
benchmarking are optional.

## Security and privacy

The inference scripts mount only the selected model directory and do so read-only. The server binds to `127.0.0.1` by default. The optional OpenCode and Aider integrations additionally mount one explicitly selected workspace read-write and keep the model API inside a private pod. OpenCode asks before shell commands or edits; Aider disables automatic commits so generated changes remain available for review. Review any mounted workspace, extra arguments, and networking changes before running an agent or exposing a model service beyond the local machine.

## Licence

Project code and documentation are licensed under the MIT License. Models, CUDA components, NVIDIA software, container base images, and `llama.cpp` remain subject to their own licences.
