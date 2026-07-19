# End-to-end validation

This guide verifies that a `legacy-gpu-llm` image can be built reproducibly, receives the NVIDIA GPU through CDI, runs the reference benchmark and CLI, serves the HTTP API, and preserves the expected read-only and localhost-only boundaries.

This is the backend- and profile-specific procedure for the GTX 1060 6 GB
CUDA reference environment. Use
[`validation-standard.md`](validation-standard.md) for the universal evidence
categories, model metadata, result maturity, and contribution rules.

The commands below match the maintainer validation performed for version `0.1.0` on an NVIDIA GeForce GTX 1060 6 GB. They can also be used as a structured evidence-collection template for another NVIDIA GPU or a future profile update.

## Validation status labels

Use these labels when recording results:

- **Maintainer tested**: reproduced by the project maintainer on the documented hardware.
- **Community tested**: reproduced by a contributor with complete evidence.
- **Expected**: technically plausible but not yet measured on that hardware.
- **Unverified**: not tested and not assumed to work.
- **Unsupported**: outside the current project scope or known not to work.

Do not present expected results as measured results.

## Rootful and rootless Podman

The maintainer validation used rootful Podman, so Podman commands and project scripts were run with `sudo`.

If NVIDIA CDI works with rootless Podman on your host, omit `sudo`. Use one mode consistently throughout the validation: images built as one user are not automatically visible to another Podman storage context.

## 1. Prepare the repository and model

Start from a clean checkout of the revision being validated:

```bash
git status --short --branch
git rev-parse HEAD
git log -1 --date=iso-strict --format='%H%n%cd%n%s'
cat VERSION
```

Create the evidence directory and define the model path:

```bash
mkdir -p validation

export MODEL="$HOME/models/qwen2.5-7b-q4_k_m/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf"

test -f "$MODEL" || {
    echo "ERROR: model not found: $MODEL" >&2
    exit 1
}
```

For a split GGUF, every shard must be stored in the same directory.

## 2. Record the host environment

```bash
{
    echo "=== Date ==="
    date --iso-8601=seconds

    echo
    echo "=== Repository ==="
    git status --short --branch
    git rev-parse HEAD
    git log -1 --date=iso-strict --format='%H%n%cd%n%s'

    echo
    echo "=== System ==="
    uname -a

    echo
    echo "=== Podman ==="
    sudo podman --version

    echo
    echo "=== NVIDIA host ==="
    nvidia-smi

    echo
    echo "=== NVIDIA CDI ==="
    nvidia-ctk cdi list

    echo
    echo "=== Model ==="
    ls -lh "$MODEL"
} 2>&1 | tee validation/01-host.txt
```

Expected CDI entries include:

```text
nvidia.com/gpu=0
nvidia.com/gpu=GPU-...
nvidia.com/gpu=all
```

Record whether a graphical desktop was active and its approximate VRAM use. This materially affects low-VRAM results.

## 3. Run the project host check

```bash
sudo ./scripts/check-host \
  2>&1 | tee validation/02-check-host.txt
```

The check must find Podman, `nvidia-smi`, `nvidia-ctk`, and the CDI device `nvidia.com/gpu=all`.

## 4. Build the pinned image

The default build already uses the profile's pinned `llama.cpp` commit. To make the evidence explicit:

```bash
export LLAMA_CPP_REF=657e01125aa49577a62a5531fde24cbcc007006d

sudo env \
  LLAMA_CPP_REF="$LLAMA_CPP_REF" \
  BUILD_JOBS="$(nproc)" \
  ./scripts/build \
  2>&1 | tee validation/03-build.txt
```

Confirm that the image exists and save its metadata:

```bash
sudo podman image exists localhost/legacy-gpu-llm:0.1.0
printf 'Exit code: %s\n' "$?" | tee validation/04-image-exists.txt

sudo podman image inspect \
  localhost/legacy-gpu-llm:0.1.0 \
  > validation/05-image-inspect.json
```

The build log must show the requested commit, CUDA enabled, and the intended CUDA architecture. A successful link validates the builder-only CUDA stub workaround; runtime validation is still required separately.

## 5. Confirm the compiled revision

`llama-cli` exposes a version command:

```bash
sudo podman run --rm \
  --device nvidia.com/gpu=all \
  --entrypoint /opt/llama.cpp/llama-cli \
  localhost/legacy-gpu-llm:0.1.0 \
  --version \
  2>&1 | tee validation/06-llama-cli-version.txt
```

For the pinned commit, the validated output is:

```text
version: 10001 (657e0112)
```

`llama-bench` does not provide a reliable `--version` option in this revision. Validate its revision from the `build:` line produced by the real benchmark in the next step. Do not use the first lines of `--help` as version evidence; they only prove that the CUDA backend starts and detects the GPU.

## 6. Confirm the real NVIDIA driver inside the runtime

```bash
sudo podman run --rm \
  --device nvidia.com/gpu=all \
  --entrypoint nvidia-smi \
  localhost/legacy-gpu-llm:0.1.0 \
  2>&1 | tee validation/07-container-nvidia-smi.txt
```

The output must show the GPU and host driver. The CUDA driver stub used by the builder is not a runtime replacement; NVIDIA CDI must provide the real driver libraries.

## 7. Run the profile benchmark

```bash
sudo ./scripts/benchmark "$MODEL" \
  2>&1 | tee validation/08-benchmark.txt
```

Check the log for:

- the expected GPU;
- `CUDA` as the backend;
- the expected `build:` revision;
- the configured GPU layer count;
- Flash Attention state;
- successful prompt-processing and generation tests;
- no OOM, segmentation fault, or accidental CPU fallback.

For the maintainer-tested GTX 1060 6 GB profile, the reproduced result was:

```text
pp512: 422.63 ± 1.97 t/s
tg128: 24.11 ± 0.14 t/s
```

These values are observations, not strict pass/fail thresholds. Compare results with similar free VRAM, desktop load, temperature, power state, driver, model, and `llama.cpp` revision.

While the benchmark runs, record approximate peak VRAM in another terminal:

```bash
watch -n 1 nvidia-smi
```

## 8. Validate interactive generation and UTF-8

```bash
sudo ./scripts/run-cli "$MODEL" \
  2>&1 | tee validation/09-cli-session.txt
```

Suggested prompts:

```text
Reply in Spanish and in one sentence: confirm that local generation works correctly.
```

```text
Briefly explain the difference between VRAM and system RAM.
```

```text
Write these Spanish words correctly: configuración, generación, aceleración y ejecución.
```

Exit with `Ctrl+C`.

Acceptance criteria:

- the model loads through CUDA;
- context and Flash Attention match the profile;
- generation completes normally;
- UTF-8 and accented characters display correctly;
- no OOM or segmentation fault occurs.

A weak, mixed-language, or inaccurate answer is a model-quality observation unless logs show an encoding or runtime failure.

## 9. Validate the HTTP server

Start the server in one terminal:

```bash
sudo ./scripts/run-server "$MODEL" \
  2>&1 | tee validation/10-server.txt
```

The script publishes the host port on loopback only:

```text
127.0.0.1:8080:8080
```

Inside the container, `llama-server` intentionally listens on `0.0.0.0:8080` so Podman's port forwarding can reach it. This does **not** mean that the host exposes the service on every interface. The relevant security boundary is Podman's host-side publication on `127.0.0.1`.

In a second terminal:

```bash
curl --fail --silent --show-error \
  http://127.0.0.1:8080/health \
  | tee validation/11-server-health.json

curl --fail --silent --show-error \
  http://127.0.0.1:8080/v1/models \
  | tee validation/12-server-models.json
```

Generate a response:

```bash
curl --fail --silent --show-error \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "local-model",
    "messages": [
      {
        "role": "system",
        "content": "Reply briefly and rigorously in Spanish."
      },
      {
        "role": "user",
        "content": "Confirm in one sentence that the local server is working."
      }
    ],
    "temperature": 0.2,
    "max_tokens": 64
  }' \
  http://127.0.0.1:8080/v1/chat/completions \
  | tee validation/13-server-generation.json
```

Stop the server with `Ctrl+C`.

## 10. Verify mounts, port publication, and cleanup

Trace the commands launched by the scripts:

```bash
sudo sh -x ./scripts/run-cli "$MODEL" \
  2>&1 | tee validation/14-run-cli-trace.txt
```

Exit after the Podman command is visible. The model directory must be mounted with `:ro`.

Then trace the server:

```bash
sudo sh -x ./scripts/run-server "$MODEL" \
  2>&1 | tee validation/15-run-server-trace.txt
```

The trace must show both:

```text
--volume /absolute/model/directory:/models:ro
--publish 127.0.0.1:8080:8080
```

After stopping all tests, capture container cleanup explicitly:

```bash
{
    echo "=== Running containers ==="
    sudo podman ps

    echo
    echo "=== All containers ==="
    sudo podman ps -a
} 2>&1 | tee validation/16-container-cleanup.txt
```

The scripts use `--rm`; no test container should remain after a normal exit.

## 11. Write a result summary

Create `validation/RESULTS.md` containing at least:

```markdown
# Validation results

- Repository commit:
- Project version:
- Date:
- Status: maintainer tested / community tested / expected / unverified / unsupported
- GPU and VRAM:
- Compute capability:
- Driver:
- Podman version:
- CDI device:
- llama.cpp commit:
- llama.cpp build version:
- Model filename:
- Quantization:
- Context size:
- GPU layers:
- Flash Attention:
- Batch / micro-batch:
- Desktop active:
- Approximate free VRAM before testing:
- pp512:
- tg128:
- Peak observed VRAM:
- CLI result:
- Server/API result:
- Known warnings:
- Failures or limits:
```

Do not include model files, credentials, tokens, private hostnames, or other secrets in the evidence archive. Treat the validation directory and archive as private local records by default: they may contain absolute paths, hostnames, usernames, hardware identifiers, process information, or other environment details.

## 12. Package the evidence locally

```bash
ARCHIVE="legacy-gpu-llm-$(cat VERSION)-validation-$(date +%Y%m%d-%H%M%S).tar.gz"

tar -czf "$ARCHIVE" validation/
sha256sum "$ARCHIVE" | tee "$ARCHIVE.sha256"
ls -lh "$ARCHIVE" "$ARCHIVE.sha256"
```

The archive provides a stable local snapshot that can be compared with later builds, driver changes, model updates, or profile revisions. Keep the archive and checksum outside the Git repository. Do not commit generated validation logs or archives.

## Acceptance checklist

- [ ] Repository revision and project version recorded.
- [ ] Host GPU, driver, Podman, and CDI recorded.
- [ ] Host check passes.
- [ ] Image builds successfully from the intended `llama.cpp` commit.
- [ ] `llama-cli --version` confirms the pinned revision.
- [ ] The benchmark log confirms the same build revision.
- [ ] The runtime sees the real GPU and host driver.
- [ ] CUDA is active without accidental CPU fallback.
- [ ] Benchmark and CLI complete without OOM or segmentation fault.
- [ ] UTF-8 generation works.
- [ ] The HTTP health, models, and chat endpoints respond.
- [ ] Podman publishes the server only on host loopback.
- [ ] The model directory is mounted read-only.
- [ ] No test containers remain.
- [ ] `RESULTS.md`, archive, and SHA-256 checksum are complete.
