# Vulkan validation track

## Status

- Validation status: Scaffold only
- Runtime status: Not yet built
- Hardware coverage: No contributed Vulkan result yet
- Maintainer CUDA defaults: Unchanged
- `llama.cpp` revision: The existing project pin remains the initial candidate

## Objective

The Vulkan track exists to make legacy-GPU validation accessible beyond the
maintainer NVIDIA CUDA system. Its first goal is a repeatable contributor
workflow, not a performance claim.

The workflow will eventually cover:

1. host and Vulkan device discovery;
2. a pinned Vulkan-enabled `llama.cpp` build;
3. a conservative smoke test;
4. a controlled benchmark;
5. normalized evidence suitable for review and inclusion.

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

## Why the container build is not included yet

Vulkan device discovery on the host must be established before defining the
container contract.

Mesa-based AMD and Intel systems commonly expose render nodes through
`/dev/dri`, while proprietary NVIDIA Vulkan requires its own userspace driver
and ICD arrangement. Treating those paths as interchangeable would create a
container that appears portable but fails for some contributors.

The first contributed host reports will determine the smallest explicit set of
container paths:

- Mesa AMD/Intel;
- proprietary NVIDIA;
- other implementations only when evidence exists.

## Acceptance criteria for Phase 0

A host report is useful when:

- `vulkaninfo --summary` completes successfully;
- at least one physical Vulkan device is listed;
- the active kernel driver can be identified;
- ICD manifests are visible;
- the contributor can share the two generated evidence files after review.

Phase 0 does not prove that `llama.cpp` builds or runs with Vulkan.

## Planned next commit

After reviewing at least the maintainer host output, add:

- `Containerfile.vulkan`;
- `scripts/build-vulkan`;
- explicit Mesa and NVIDIA runtime paths;
- a command that confirms the pinned binary reports a Vulkan device.

Only after the build and device-detection step passes should the project add a
model smoke test and benchmark collector.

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

After Phase 1 passes, the next change may add a small-model smoke test. A
controlled benchmark must remain a separate step.
