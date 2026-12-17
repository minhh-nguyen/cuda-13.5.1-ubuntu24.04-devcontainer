FROM --platform=linux/amd64 nvidia/cuda:13.5.1-cudnn-devel-ubuntu24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash git cmake ninja-build g++ gdb clang-tidy ca-certificates curl gnupg \
    && rm -rf /var/lib/apt/lists/*

# clangd 19 (clangd 14 trong Ubuntu 22.04 không đọc được CUDA 12.5 headers)
RUN curl -fsSL https://apt.llvm.org/llvm-snapshot.gpg.key \
    | gpg --dearmor -o /usr/share/keyrings/llvm.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/llvm.gpg] https://apt.llvm.org/jammy/ llvm-toolchain-jammy-19 main" \
    > /etc/apt/sources.list.d/llvm.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends clangd-19 \
    && ln -sf /usr/bin/clangd-19 /usr/local/bin/clangd \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
