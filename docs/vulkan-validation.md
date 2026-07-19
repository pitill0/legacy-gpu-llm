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
