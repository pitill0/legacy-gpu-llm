# syntax=docker/dockerfile:1

ARG CUDA_IMAGE=docker.io/nvidia/cuda:12.9.1-devel-ubuntu22.04
ARG CUDA_RUNTIME_IMAGE=docker.io/nvidia/cuda:12.9.1-runtime-ubuntu22.04
FROM ${CUDA_IMAGE} AS builder

ARG DEBIAN_FRONTEND=noninteractive
ARG LLAMA_CPP_REF=657e01125aa49577a62a5531fde24cbcc007006d
ARG CUDA_ARCHITECTURES=61
ARG BUILD_JOBS=4

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        cmake \
        git \
        libcurl4-openssl-dev \
        ninja-build \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

# The CUDA devel image provides the driver API stub as libcuda.so.
# Recent llama.cpp builds record a dependency on libcuda.so.1, so expose
# that SONAME and make the stub directory available to the linker only in
# the builder stage. The runtime image receives the real driver library
# through NVIDIA CDI.
RUN test -f /usr/local/cuda/lib64/stubs/libcuda.so \
    && ln -sf libcuda.so /usr/local/cuda/lib64/stubs/libcuda.so.1

ENV LIBRARY_PATH=/usr/local/cuda/lib64/stubs

RUN git clone --filter=blob:none https://github.com/ggml-org/llama.cpp.git \
    && cd llama.cpp \
    && git checkout "${LLAMA_CPP_REF}" \
    && cmake -S . -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DGGML_CUDA=ON \
        -DGGML_NATIVE=OFF \
        -DLLAMA_CURL=ON \
        -DCMAKE_CUDA_ARCHITECTURES="${CUDA_ARCHITECTURES}" \
        -DCMAKE_EXE_LINKER_FLAGS="-Wl,-rpath-link,/usr/local/cuda/lib64/stubs" \
    && cmake --build build --parallel "${BUILD_JOBS}" \
        --target llama-cli llama-server llama-bench

FROM ${CUDA_RUNTIME_IMAGE} AS runtime

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        libcurl4 \
        libgomp1 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /src/llama.cpp/build/bin/ /opt/llama.cpp/

WORKDIR /models

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PATH=/opt/llama.cpp:$PATH \
    LD_LIBRARY_PATH=/opt/llama.cpp

ENTRYPOINT ["/opt/llama.cpp/llama-cli"]
