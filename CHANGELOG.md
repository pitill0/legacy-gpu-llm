# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added

- Contributor benchmark evidence for the AMD Radeon RX 7800 XT using the
  `mesa-dri` Vulkan runtime, Qwen2.5 7B Instruct Q4_K_M, full `29/29` GPU-layer
  offload, and controlled `pp512` / `tg128` measurements.
- A dedicated result document defining the exact configuration, measured
  performance, comparison boundaries, and unvalidated application scenarios.

### Changed

- Updated the Vulkan support status from AMD discovery-only evidence to
  contributor benchmark validation for the tested RX 7800 XT configuration.

## [0.2.0] - 2026-07-20

### Added

- A separately built Vulkan-enabled `llama.cpp` image using the existing pinned
  upstream revision.
- Maintainer validation of the NVIDIA GTX 1060 6 GB Vulkan path, including full
  model offload and reproducible `llama-bench` measurements.
- Selectable Vulkan runtime profiles for NVIDIA CDI and Mesa/DRI device
  passthrough.
- Contributor-validated AMD Radeon RX 7800 XT host discovery, RADV container
  discovery, render-node passthrough, and `llama.cpp` Vulkan backend
  initialization.
- A public three-level Vulkan contributor workflow covering host discovery,
  container discovery, and optional model benchmarking.
- Sanitized Vulkan evidence bundles with UUID redaction and explicit privacy
  review.
- A structured GitHub issue form for Vulkan hardware validation reports.
- Experimental Bonsai 27B and Ornith coding-model tracks with scoped evidence
  and a documentary comparison.
- Optional OpenCode and Aider integrations that keep the model server private
  inside a Podman pod.

### Changed

- Hardened Vulkan container validation to reject software-only devices such as
  `llvmpipe` and require successful physical-GPU initialization by
  `llama.cpp`.
- Expanded project documentation to distinguish maintainer-tested results,
  contributor evidence, experimental integrations, and unverified targets.
- Updated the documented repository layout and added a Mermaid overview of the
  Vulkan validation flow.
- Updated the default CUDA image tag from `0.1.0` to `0.2.0`.

### Unchanged

- The primary NVIDIA GTX 1060 6 GB CUDA profile and conservative defaults.
- The pinned `llama.cpp` revision:
  `657e01125aa49577a62a5531fde24cbcc007006d`.
- The rule that users provide their own models and comply with their licences.

## [0.1.0] - 2026-07-14

### Added

- CUDA-enabled multi-stage `llama.cpp` Containerfile.
- Configurable CUDA architecture and `llama.cpp` Git reference.
- Default `llama.cpp` build pinned to tested commit `657e01125aa49577a62a5531fde24cbcc007006d`.
- Builder-stage CUDA driver stub linkage for reproducible container builds without mounting the host GPU during `podman build`.
- Maintainer-tested NVIDIA GTX 1060 6 GB profile.
- Podman scripts for host checks, image builds, CLI conversations, benchmarks, and the HTTP server.
- Reference benchmarks for Qwen2.5 0.5B, 1.5B, 3B, and 7B Q4_K_M models.
- Documentation for troubleshooting, complete validation, and future hardware-profile contributions.
- Conservative defaults for a 4096-token context with Flash Attention disabled.

[0.2.0]: https://github.com/pitill0/legacy-gpu-llm/compare/v0.1.0...v0.2.0
