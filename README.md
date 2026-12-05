# local-ai-lab

A public learning lab for running AI models locally with llama.cpp on a mini PC. The goal is to learn enough to choose a serving stack for classifying and transcribing scanned, handwritten Arabic documents on a customer's own hardware, and to estimate the tokens and processing time per page. This machine is the lab, not production.

| Phase | What | Status |
|---|---|---|
| 1 | Baseline: llama.cpp with Vulkan, one 7B text model, speed on the CPU and on the integrated GPU | In progress |
| 2 | Arabic vision: a vision-language model on 10 to 20 handwritten pages, classifying and transcribing them, ending in a go or no-go verdict | Planned |
| 3 | A Django app that logs each call's tokens and time | Planned |
| 4 | Measurement: tokens and seconds per page, a 50-page day, two quantisations compared | Planned |

## The machine

A Beelink SER5 mini PC with 16 GB of RAM shared with its graphics chip. Measured on 2026-12-04:

| Part | What it has |
|---|---|
| OS | Ubuntu 26.04.1 LTS, kernel 7.0.0-44 |
| CPU | AMD Ryzen 5 5500U: 6 cores, 12 threads, up to 4.06 GHz, 8 MiB L3. AVX2, FMA and F16C; no AVX-512. |
| Integrated GPU | AMD Radeon "Lucienne" (PCI ID 1002:164c), kernel driver `amdgpu` |
| GPU memory | The BIOS reserves 4,096 MiB as VRAM. The driver can also map up to 5,661 MiB of system memory (GTT). |
| System memory | Ubuntu sees 11.06 GiB. With the desktop open (VS Code, Chrome, Claude Code) and three small containers, 5.9 GiB is available. The desktop apps hold most of the rest; the containers use about 110 MiB. |
| Vulkan | Mesa 26.0.8's RADV driver. `vulkaninfo` lists the iGPU as `AMD Radeon Graphics (RADV RENOIR)`, an integrated GPU on Vulkan 1.4 with 16-bit floats and 8-bit integers in shaders. It also lists `llvmpipe`, Mesa's software renderer on the CPU. |
| Vulkan memory | RADV pools the VRAM and the GTT, 9.53 GiB, and reports two thirds of it, 6.35 GiB, as the GPU's local heap, and the other 3.18 GiB as a second heap. On 2026-12-05 the local heap's budget was 5.98 GiB. |
| Disk | 263 GB free |

To check them yourself:

```sh
lscpu                                   # CPU model, cores, threads; flags in /proc/cpuinfo
lspci -nnk | grep -A3 VGA               # the GPU and its kernel driver
free -h                                 # memory Ubuntu sees, and what is available
cat /sys/class/drm/card*/device/mem_info_vram_total   # VRAM reserved by the BIOS, in bytes
cat /sys/class/drm/card*/device/mem_info_gtt_total    # system memory the GPU can map, in bytes
```

llama.cpp runs on the host; everything else runs in Docker.

### Vulkan packages

Ubuntu 26.04 ships Mesa's Vulkan driver and the loader. llama.cpp's Vulkan build also needs the headers, the shader compiler and CMake, and `vulkan-tools` gives `vulkaninfo`. Installed on 2026-12-05:

```sh
sudo apt install -y vulkan-tools libvulkan-dev glslc spirv-headers cmake
vulkaninfo --summary    # the iGPU is listed with driverName = radv
```

| Package | Version |
|---|---|
| `mesa-vulkan-drivers` | 26.0.8 (already installed) |
| `vulkan-tools`, `libvulkan-dev` | 1.4.341 |
| `glslc` | 2026.1 |
| `spirv-headers` | 1.6.1+1.4.341 |
| `cmake` | 4.2.3 |

The compiler (`build-essential`, GCC 15.2) and `git` were already installed.

### llama.cpp

`scripts/build-llama-cpp.sh` clones llama.cpp's release `v1.1.1` (commit `1579b02`) into `llama.cpp/` and builds it with the Vulkan back end, without OpenSSL, tests or examples. The first build took 4 min 35 s on the 12 threads.

```sh
scripts/build-llama-cpp.sh
llama.cpp/build/bin/llama-cli --list-devices
#   Vulkan0: AMD Radeon Graphics (RADV RENOIR) (9757 MiB, 9240 MiB free)
```

llama.cpp sees the iGPU as one Vulkan device with 9,757 MiB, both of RADV's heaps together, and leaves out `llvmpipe`.

### First chat

`scripts/download-model.sh qwen2.5-7b-q4` downloads Qwen2.5 7B Instruct at Q4_K_M from [Qwen's own GGUF repo](https://huggingface.co/Qwen/Qwen2.5-7B-Instruct-GGUF) (Apache 2.0), pinned to its commit `bb5d59e`. The model comes in two parts, 4.68 GB together. The script checks each part against the SHA-256 that Hugging Face lists, and [scripts/models.txt](scripts/models.txt) holds both URLs and hashes. The download took 11.5 minutes on 2026-12-05.

```sh
scripts/download-model.sh qwen2.5-7b-q4
llama.cpp/build/bin/llama-cli -m models/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf \
    -ngl 99 --temp 0 -st -p "In two sentences, what is a GGUF file?"
```

`-ngl 99` puts every layer on the iGPU (29 of 29), `--temp 0` picks the likeliest token each time, so the answer repeats, and `-st` answers once and exits. Given the first part, llama.cpp finds the second.

> A GGUF file, or General Game Understanding Format file, is a data file format used to store model weights and other parameters for language models, particularly those developed by the company Qwen. It allows for efficient loading and usage of these models across various applications and platforms.

The second sentence is right; the first is made up. GGUF is the model file format of llama.cpp and its ggml library, and has nothing to do with games or with Qwen. A 7B model states a wrong fact as confidently as a right one, and phase 2 has to watch for that.

The same command with an Arabic prompt, "explain in two sentences what artificial intelligence is":

> اشرح في جملتين ما هو الذكاء الاصطناعي.
>
> الذكاء الاصطناعي هو تقنية تسمح للأنظمة بالتعلم والتطور من خلال التعرض للمعلومات، مما يتيح لها اتخاذ قرارات أو إجراءات مشابهة للذكاء البشري. وهو يشمل مجموعة واسعة من التقنيات مثل التعلم الآلي والذكاء الصناعي العميق، والتي تمكن الأنظمة من التعامل مع البيانات المعقدة واتخاذ قرارات بناءً على هذه البيانات.

Fluent and correct, apart from one slip: it lists "deep artificial intelligence" (الذكاء الصناعي العميق) where it means deep learning.

In these chats, with the desktop open, the iGPU read the prompt at 50 to 59 tokens per second and wrote the answer at 7.9 tokens per second. These come from single short prompts; `llama-bench` measures speed properly.

Without `-c`, llama.cpp sizes the context to the GPU's free memory. Here it cut the model's 131,072 tokens to 70,144, which took a 3,836 MiB cache beside the 4,168 MiB of weights. Pass `-c` to use less.

### llama-server and the usage field

`llama-server` serves the model over an OpenAI-style API. Here it listens on this machine only, with an 8,192-token context:

```sh
llama.cpp/build/bin/llama-server -m models/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf \
    -ngl 99 -c 8192 --host 127.0.0.1 --port 8080
curl -s http://127.0.0.1:8080/v1/chat/completions -H 'Content-Type: application/json' \
    -d '{"messages":[{"role":"user","content":"Name three uses of a mini PC, one line each."}],"temperature":0}'
```

The response, on 2026-12-05, with the `id` and `created` fields left out:

```json
{
  "choices": [{"finish_reason": "stop", "index": 0,
               "message": {"role": "assistant", "content": "Home theater streaming and gaming."}}],
  "model": "models/qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf",
  "system_fingerprint": "b1-1579b02",
  "object": "chat.completion",
  "usage": {"completion_tokens": 7, "prompt_tokens": 41, "total_tokens": 48,
            "prompt_tokens_details": {"cached_tokens": 0}},
  "timings": {"cache_n": 0, "prompt_n": 41, "prompt_ms": 786.715, "prompt_per_second": 52.1,
              "predicted_n": 7, "predicted_ms": 769.619, "predicted_per_second": 7.8}
}
```

- **`usage`** is what phase 3 logs: the server counts the tokens, so the app never has to. The 41 prompt tokens include the chat template Qwen wraps around the question.
- **`timings`** is llama-server's own addition: the milliseconds spent reading the prompt and writing the answer. (The real response also has `prompt_per_token_ms` and `predicted_per_token_ms`; the per-second figures are rounded here.)
- **Streaming:** with `"stream": true`, add `"stream_options": {"include_usage": true}`. The last chunk then has empty `choices` and carries `usage` and `timings`.
- **The prompt cache:** sent the same question again, the server reported `"cached_tokens": 40` and read only 1 new token. A repeated prompt is read faster, and phase 4's measurement has to allow for that.

The answer gives one line, not three: a 7B model at Q4_K_M follows instructions loosely.

## Out of scope

Grafana or any dashboards, usage limits or quotas, vLLM or rented GPUs, production hardware specs, LiteLLM or any gateway.

## Where to read what

- [SPEC.md](SPEC.md): the owner's handover, kept as the spec: phases, rules and what is out of scope.
- [pm/](pm/): the phases as milestones, and their issues, in the [pm-tree](https://pypi.org/project/pm-tree/) format.

Each phase adds a short learning path and its recorded benchmark numbers here as it finishes.

## Licence

[MIT](LICENSE). No customer documents are ever stored here: sample pages come from an openly licensed public dataset or are synthetic.
