# Vulkan contributor test

This workflow collects reproducible Vulkan hardware evidence without requiring
a model download. A model benchmark is optional and should only be attempted
when the contributor already has a suitable GGUF model.

## Validation levels

### Level 1: host discovery

This verifies the host Vulkan stack and records the active GPU, kernel driver,
DRM devices, ICD manifests, and `vulkaninfo` summary.

```bash
./scripts/check-host-vulkan
```

### Level 2: container discovery

This builds the pinned Vulkan image, passes the GPU into the container, and
checks that `vulkaninfo`, `llama-cli`, and `llama-bench` initialize.

Build the image:

```bash
./scripts/build-vulkan
```

Select the runtime profile explicitly.

NVIDIA CDI:

```bash
VULKAN_RUNTIME=nvidia-cdi ./scripts/check-vulkan-container
```

Mesa/DRI for AMD or Intel:

```bash
VULKAN_RUNTIME=mesa-dri ./scripts/check-vulkan-container
```

When rootful Podman is required, preserve the runtime selection explicitly.

With `sudo`:

```bash
sudo VULKAN_RUNTIME=mesa-dri   ./scripts/check-vulkan-container
```

With `doas`:

```bash
doas sh -c '
  VULKAN_RUNTIME=mesa-dri   ./scripts/check-vulkan-container
'
```

Do not use:

```bash
VULKAN_RUNTIME=mesa-dri doas ./scripts/check-vulkan-container
```

Many `doas` configurations discard environment variables defined before
privilege escalation. Define the runtime inside the privileged shell instead:

```bash
doas sh -c '
  VULKAN_RUNTIME=mesa-dri \
  ./scripts/check-vulkan-container
'
```

Confirm that the script header reports:

```text
Runtime profile: mesa-dri
Runtime kind: mesa-dri
```

If it reports `nvidia-cdi`, the variable was not applied and the Mesa/DRI path
was not tested.

A successful Mesa/DRI result should report a physical GPU in both
`vulkaninfo --summary` and the `ggml_vulkan` initialization output. Software
devices such as `llvmpipe` may also appear in `vulkaninfo`; the relevant check
is which device `llama.cpp` selects.

## Level 3: optional model benchmark

This level is optional. It requires a locally supplied GGUF model and does not
download or redistribute models.

```bash
VULKAN_RUNTIME=mesa-dri   ./scripts/benchmark-vulkan /absolute/path/to/model.gguf
```

For rootful Podman:

```bash
sudo VULKAN_RUNTIME=mesa-dri   ./scripts/benchmark-vulkan /absolute/path/to/model.gguf
```

For split GGUF files, keep every shard in the same directory and pass the first
shard.

A successful model-level result must include explicit GPU offload evidence.
Throughput from different GPUs, drivers, models, quantizations, or settings
must not be compared as equivalent measurements.

## Create the evidence bundle

Run the collector after the highest validation level completed:

```bash
./scripts/collect-vulkan-result
```

The archive is written under `vulkan-result/` and includes only recognized text
logs and metadata. Model files are never included.

The collector automatically redacts Vulkan `deviceUUID` and `driverUUID`
values in bundled copies. It intentionally retains technical information needed
for review, including:

- GPU model and PCI identifiers;
- distribution and kernel;
- driver and Mesa versions;
- Podman version;
- runtime profile;
- repository commit.

Review the archive before sharing it:

```bash
tar -tzf vulkan-result/vulkan-evidence-*.tar.gz
```

## Report the result

Open the **Vulkan hardware validation** issue template and attach the generated
`.tar.gz` archive.

Report failures as well as successful results. Do not edit scripts or filter
errors before reporting them. Include the exact command that failed and its
complete terminal output.

## Current evidence boundaries

Validated:

- NVIDIA GTX 1060 6 GB with NVIDIA CDI: container discovery, full model
  offload, and benchmark.
- AMD Radeon RX 7800 XT with Mesa/RADV: host discovery, render-node
  passthrough, container device discovery, and `llama.cpp` Vulkan backend
  initialization.

Not yet established:

- AMD model loading, GPU offload, throughput, or long-running stability;
- Intel container discovery;
- broader AMD, Intel, or NVIDIA hardware compatibility.
