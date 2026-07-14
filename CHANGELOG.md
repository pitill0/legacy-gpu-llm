# Changelog

All notable changes to this project will be documented in this file.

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
