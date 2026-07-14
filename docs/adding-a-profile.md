# Adding a hardware profile

Version 0.1.0 contains a single maintainer-tested profile. This document defines the minimum evidence expected from future profiles.

## Directory convention

Use a path that identifies vendor, architecture, and device class:

```text
profiles/<vendor>/<architecture>/<device>/
```

Example:

```text
profiles/nvidia/pascal/gtx-1060-6gb/
```

Avoid marketing-only names when they hide meaningful hardware differences. Include VRAM in the directory name when variants exist.

## Required files

A profile should contain:

```text
profile.env
README.md
benchmarks.md
```

### `profile.env`

Provide conservative defaults only. A new contributor should be able to explain why each non-obvious setting was selected.

### `README.md`

Record:

- exact GPU and VRAM;
- architecture or compute capability;
- host CPU and RAM;
- driver version;
- container runtime and GPU integration;
- backend and build options;
- stable settings;
- failed experiments and known limits;
- whether a graphical desktop was active.

### `benchmarks.md`

Record:

- exact model filename or unambiguous model identifier;
- quantization;
- benchmark command;
- prompt-processing and generation results;
- observed VRAM where available;
- context and offload settings;
- date or software revision when results need temporal context.

Do not include model files in the repository.

## Status labels

Use one of these labels in the profile README:

- **Maintainer tested** — reproduced on hardware controlled by a project maintainer.
- **Community tested** — supplied with sufficient evidence by a contributor.
- **Experimental** — partially working or insufficiently characterized.
- **Expected, unverified** — architectural expectation only; not a usable support claim.

## Contribution quality

A useful profile includes failures as well as successes. An OOM threshold, unsupported option, unstable context size, or driver constraint can save other users more time than a single successful benchmark.

Do not generalize from one GPU to an entire architecture unless multiple devices or authoritative technical evidence support that claim.
