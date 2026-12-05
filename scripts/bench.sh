#!/usr/bin/env bash
# Benchmark the phase 1 text model on the CPU alone, then with every layer on the iGPU.
# Stop other Docker stacks and close large desktop apps first: they share the memory.
set -euo pipefail

cd "$(dirname "$0")/.."
model=models/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf
bench=llama.cpp/build/bin/llama-bench

date --iso-8601=seconds
free -m

# -dev none keeps every operation on the CPU, even the large prompt ones.
"$bench" -m "$model" -dev none -ngl 0 -t 6,12 -p 512 -n 128 -r 5
"$bench" -m "$model" -dev Vulkan0 -ngl 99 -t 6 -p 512 -n 128 -r 5
