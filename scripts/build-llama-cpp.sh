#!/usr/bin/env bash
# Clone llama.cpp at the pinned release into llama.cpp/ (git-ignored) and build it with Vulkan.
# Needs: build-essential, git, cmake, libvulkan-dev, glslc, spirv-headers (see the README).
set -euo pipefail

TAG=v1.1.1
cd "$(dirname "$0")/.."

if [ ! -d llama.cpp/.git ]; then
    git clone --depth 1 --branch "$TAG" https://github.com/ggml-org/llama.cpp llama.cpp
fi
if [ "$(git -C llama.cpp describe --tags --exact-match 2>/dev/null)" != "$TAG" ]; then
    git -C llama.cpp fetch --depth 1 origin tag "$TAG"
    git -C llama.cpp checkout -q "$TAG"
fi

# No OpenSSL: models are downloaded by scripts/, not by llama.cpp (DECISIONS.md, D10).
cmake -S llama.cpp -B llama.cpp/build \
    -DCMAKE_BUILD_TYPE=Release \
    -DLLAMA_BUILD_IS_DEV=OFF \
    -DGGML_VULKAN=ON \
    -DLLAMA_OPENSSL=OFF \
    -DLLAMA_BUILD_TESTS=OFF \
    -DLLAMA_BUILD_EXAMPLES=OFF
cmake --build llama.cpp/build --config Release -j "$(nproc)"

llama.cpp/build/bin/llama-cli --version
llama.cpp/build/bin/llama-cli --list-devices
