# Troubleshooting

## `nvidia.com/gpu=all` is not found

List CDI devices:

```bash
nvidia-ctk cdi list
```

Generate the NVIDIA CDI specification:

```bash
sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml
```

Then run:

```bash
./scripts/check-host
```

The NVIDIA driver, `libnvidia-container`, NVIDIA Container Toolkit, and CDI configuration must already work on the host. This project does not install host drivers or toolkit packages.

## Podman reports an error executing `nvidia-cdi-hook`

Confirm that the hook exists:

```bash
command -v nvidia-cdi-hook
```

A toolkit installation without `/usr/bin/nvidia-cdi-hook` cannot execute the generated NVIDIA CDI specification correctly.

## CUDA is visible on the host but not in the container

Test CDI independently of this project:

```bash
podman run --rm \
  --device nvidia.com/gpu=all \
  docker.io/nvidia/cuda:12.9.1-base-ubuntu22.04 \
  nvidia-smi
```

Do not debug `llama.cpp` until this command succeeds.

## The build fails for an older GPU

Confirm the compute capability and set the matching CMake architecture:

```bash
CUDA_ARCHITECTURES=61 ./scripts/build
```

The initial profile uses `61` for the GTX 1060. Do not assume that value is correct for a different GPU.

## The process runs out of VRAM

Try, in order:

1. close GPU-heavy desktop applications;
2. reduce `CONTEXT_SIZE`;
3. reduce `BATCH_SIZE` and `UBATCH_SIZE`;
4. reduce `N_GPU_LAYERS` to move some layers to system RAM;
5. use a smaller model or a lower-bit quantization.

Example:

```bash
CONTEXT_SIZE=2048 \
BATCH_SIZE=256 \
UBATCH_SIZE=64 \
N_GPU_LAYERS=30 \
./scripts/run-cli /path/to/model.gguf
```

## An 8192-token context crashes on a 6 GB GPU

The maintainer-tested GTX 1060 profile could not allocate the required compute buffers at 8192 context with the desktop active. Use 4096 or less as the reference configuration. A text-only session may free enough VRAM to justify a separate experiment, but it is not the default.

## A split GGUF model cannot find its other shards

Place all GGUF shards in the same host directory and pass the first shard to the script. The scripts mount the complete containing directory at `/models` inside the container.

## SELinux volume errors

The scripts use `--security-opt=label=disable` because model directories are mounted read-only and may reside outside a container-labelled path. Users with a stricter SELinux policy should review this choice and adapt the mount strategy to their environment.

## The server is not reachable from another machine

This is intentional. `run-server` publishes only on `127.0.0.1` by default. Exposing an unauthenticated model endpoint to a network is outside the v0.1 security model.
