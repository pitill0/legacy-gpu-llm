# Vulkan validation track

## Status

- Validation status: NVIDIA and AMD RX 7800 XT model paths benchmark validated
- Runtime status: NVIDIA CDI and AMD Mesa/RADV controlled benchmarks completed
- Hardware coverage: NVIDIA GeForce GTX 1060 6 GB and AMD Radeon RX 7800 XT
- Maintainer CUDA defaults: Unchanged
- `llama.cpp` revision: `657e01125aa49577a62a5531fde24cbcc007006d`
- AMD / Intel / Mesa coverage: RX 7800 XT full model offload and benchmark validated; wider AMD and Intel coverage remains unverified

## Objective

The Vulkan track exists to make legacy-GPU validation accessible beyond the
maintainer NVIDIA CUDA system. Its first goal is a repeatable contributor
workflow, not a performance claim.

The maintainer NVIDIA workflow now covers:

1. host and Vulkan device discovery;
2. a pinned Vulkan-enabled `llama.cpp` build;
3. a conservative smoke test;
4. a controlled benchmark;
5. normalized evidence suitable for review and inclusion.

Additional vendor and runtime paths remain intentionally unclaimed until
contributor evidence is available.

The shared Vulkan runtime image includes the Ubuntu `mesa-vulkan-drivers`
package so the `mesa-dri` profile has a userspace RADV ICD available inside the
container. Contributor evidence from an AMD Radeon RX 7800 XT confirmed host
discovery, render-node passthrough, RADV device discovery, `llama.cpp` Vulkan
backend initialization, Qwen2.5 7B Instruct Q4_K_M model loading, full `29/29`
GPU-layer offload, and controlled `pp512` / `tg128` benchmark execution.

This evidence validates the recorded benchmark configuration only. Interactive
use, coding-agent integrations, extended sessions, and wider AMD or Intel
compatibility remain unvalidated.

## Validation flow

```mermaid
flowchart TD
    A[Host Vulkan discovery] --> B[Build pinned Vulkan image]
    B --> C{Select runtime profile}
    C -->|nvidia-cdi| D[NVIDIA CDI device injection]
    C -->|mesa-dri| E[DRM render-node passthrough]
    D --> F[Container Vulkan discovery]
    E --> F
    F --> G{Physical GPU and llama.cpp backend found?}
    G -->|No| H[Report failure with evidence]
    G -->|Yes| I[Container discovery validated]
    I --> J{Model available?}
    J -->|No| K[Collect sanitized discovery evidence]
    J -->|Yes| L[Optional model offload and benchmark]
    L --> M[Collect sanitized benchmark evidence]
    K --> N[Submit hardware validation report]
    M --> N
```

The discovery path is a complete and useful contribution on its own. A model
benchmark extends the evidence but is not required for a hardware report.

## Phase 0: host discovery

Create a dedicated branch:

```bash
git switch -c feature/vulkan-validation
```

Install the host Vulkan tools provided by your distribution. The required
discovery command is `vulkaninfo`; `lspci` and Podman are useful but optional at
this stage.

Run:

```bash
./scripts/check-host-vulkan
```

The command creates:

```text
vulkan-result/
├── host.txt
└── vulkan-device.txt
```

A custom output directory may be supplied:

```bash
./scripts/check-host-vulkan /tmp/my-vulkan-result
```

The discovery phase records:

- operating system and kernel;
- Podman version when available;
- PCI display-device and kernel-driver information when `lspci` is available;
- `/dev/dri` device nodes;
- Vulkan ICD manifest paths;
- `vulkaninfo --summary`.

Do not publish the complete output without reviewing it. The files are designed
to contain hardware and runtime data, but contributors remain responsible for
removing unexpected local identifiers.

`scripts/collect-vulkan-result` creates shareable copies and automatically
redacts Vulkan `deviceUUID` and `driverUUID` values. It intentionally retains
the GPU name, PCI identifiers, distribution, kernel, driver versions, runtime
profile, and repository commit because those fields are required to interpret
the result.

## Backend-specific container paths

Host discovery was completed before defining the first container contract.

The repository now contains two evidence-backed Vulkan runtime paths:

- proprietary NVIDIA Vulkan through Podman and NVIDIA CDI;
- AMD RADV through the explicit Mesa/DRI render-node profile.

The AMD result is specific to the contributed RX 7800 XT system and must not be
generalized to other AMD or Intel GPUs. Future contributor reports should
continue establishing the smallest explicit container contract for each
additional hardware, driver, and runtime combination.

## Acceptance criteria for Phase 0

A host report is useful when:

- `vulkaninfo --summary` completes successfully;
- at least one physical Vulkan device is listed;
- the active kernel driver can be identified;
- ICD manifests are visible;
- the contributor can share the two generated evidence files after review.

Phase 0 does not prove that `llama.cpp` builds or runs with Vulkan.

## Phase 0 result

Phase 0 passed on the maintainer host. Host discovery identified the NVIDIA
driver, Vulkan ICD, render node, Podman runtime, and NVIDIA CDI device required
for the first explicit container path.

The resulting implementation added:

- `Containerfile.vulkan`;
- `scripts/build-vulkan`;
- `scripts/check-vulkan-container`;
- `scripts/benchmark-vulkan`;
- NVIDIA-specific runtime capabilities and CDI device injection.

This result remains specific to the documented NVIDIA host and does not imply
Mesa AMD or Intel support.

## Phase 1: NVIDIA container build and device discovery

The first runtime path is intentionally NVIDIA-specific because the maintainer
host has provided direct evidence for this configuration:

```text
GPU:                         NVIDIA GeForce GTX 1060 6GB
Kernel driver:               nvidia
Vulkan driver:               NVIDIA 580.126.18
Vulkan API:                  1.4.312
NVIDIA Container Toolkit:    1.19.1
Podman:                      6.0.1
CDI device:                  nvidia.com/gpu=all
DRM render node:             /dev/dri/renderD128
Injected ICD:                /etc/vulkan/icd.d/nvidia_icd.json
```

This does not establish Mesa AMD or Intel support.

Build the pinned Vulkan image:

```bash
./scripts/build-vulkan
```

Rootful Podman may be required on hosts where the NVIDIA CDI specification is
available only to the rootful runtime:

```bash
sudo ./scripts/build-vulkan
```

Check device discovery inside the container:

```bash
./scripts/check-vulkan-container
```

Or, when using rootful Podman:

```bash
sudo ./scripts/check-vulkan-container
```

The check runs the container with:

```text
--device nvidia.com/gpu=all
--security-opt=label=disable
NVIDIA_DRIVER_CAPABILITIES=graphics,utility
```

It records the result in:

```text
vulkan-result/container-vulkan.txt
```

The Phase 1 check establishes only that:

- the pinned `llama.cpp` revision builds with `GGML_VULKAN=ON`;
- NVIDIA CDI injects the required device nodes and Vulkan ICD;
- `vulkaninfo --summary` sees a physical GPU inside the container;
- the pinned `llama-cli` and `llama-bench` executables start.

It does not yet establish model loading, GPU offload, throughput, stability, or
parity with CUDA.

## Phase 1 acceptance criteria

Phase 1 passes when:

- the image builds without changing the existing `llama.cpp` pin;
- the container reports the expected physical Vulkan device;
- the NVIDIA ICD is visible in the container;
- `llama-cli --version` succeeds;
- `llama-bench --help` succeeds;
- the complete output is retained in `container-vulkan.txt`.

Phase 1 passed on the maintainer GTX 1060 6 GB. The following smoke test and
controlled benchmark provide the first model-level Vulkan validation while
remaining separate from the discovery check.

<!-- vulkan-qwen25-reference-result -->

## Qwen2.5 7B smoke test and benchmark

The Vulkan container was validated with:

- GPU: NVIDIA GeForce GTX 1060 6 GB;
- driver: 580.126.18;
- backend: `llama.cpp` Vulkan;
- pinned `llama.cpp` revision:
  `657e01125aa49577a62a5531fde24cbcc007006d`;
- model: Qwen2.5 7B Instruct;
- quantization: Q4_K_M;
- split GGUF: two shards;
- requested GPU layers: 99;
- Flash Attention: off;
- prompt batch size: 128;
- micro-batch size: 64;
- benchmark repetitions: 3.

Run the reproducible benchmark with:

```bash
./scripts/benchmark-vulkan \
  /absolute/path/to/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf
```

Every shard of a split GGUF must remain in the same directory. The script
mounts that directory read-only and checks that the final shard exists before
starting the container.

### Maintainer result

The reference run detected the GTX 1060 as `Vulkan0` with 5260 MiB free before
model loading.

Model placement:

```text
offloaded 29/29 layers to GPU
CPU_Mapped model buffer size = 292.36 MiB
Vulkan0 model buffer size = 4168.09 MiB
Vulkan0 KV buffer size = 28.00 MiB
Vulkan0 compute buffer size = 38.00 MiB
```

Measured performance:

```text
pp512: 151.15 ± 1.57 tokens/s
tg128:  29.83 ± 0.02 tokens/s
```

A separate short generation test produced approximately 28.6 tokens/s, which
is consistent with the controlled `tg128` benchmark.

These measurements describe this exact maintainer-tested configuration. They
must not be assumed to represent other GPUs, drivers, `llama.cpp` revisions,
models, quantizations, or desktop VRAM conditions.

<!-- vulkan-runtime-profiles -->

## Runtime profiles and contributor evidence

The Vulkan image is shared across vendors. Device passthrough is selected at
runtime through profiles under `profiles/vulkan/`.

The default remains the maintainer-tested NVIDIA CDI path:

```bash
./scripts/check-vulkan-container
./scripts/benchmark-vulkan /absolute/path/to/model.gguf
```

The Mesa/DRI path is selected explicitly:

```bash
VULKAN_RUNTIME=mesa-dri ./scripts/check-vulkan-container
VULKAN_RUNTIME=mesa-dri   ./scripts/benchmark-vulkan /absolute/path/to/model.gguf
```

For rootless Podman, the Mesa profile preserves supplementary groups with
`--group-add keep-groups` and passes the selected DRM render node into the
container. Contributor evidence on an AMD Radeon RX 7800 XT using RADV now
validates container discovery, backend initialization, Qwen2.5 7B Instruct
Q4_K_M loading, full `29/29` layer offload, and controlled benchmark execution.

Measured performance was:

```text
pp512: 944.51 ± 8.64 tokens/s
tg128:  99.23 ± 0.20 tokens/s
```

The full configuration and evidence boundaries are documented in
[AMD Radeon RX 7800 XT Vulkan benchmark](amd-rx7800xt-vulkan-benchmark.md).
This result does not establish interactive coding-agent behaviour, extended
stability, or wider AMD and Intel compatibility.

A contributor can collect host-only evidence without building the image:

```bash
./scripts/check-host-vulkan
./scripts/collect-vulkan-result
```

After container discovery or benchmarking, running the collector again includes
the additional recognized logs. The resulting archive contains metadata and
evidence files only; model files are never included. Contributors must still
review the archive before sharing it.
