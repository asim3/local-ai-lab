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

## Out of scope

Grafana or any dashboards, usage limits or quotas, vLLM or rented GPUs, production hardware specs, LiteLLM or any gateway.

## Where to read what

- [SPEC.md](SPEC.md): the owner's handover, kept as the spec: phases, rules and what is out of scope.
- [pm/](pm/): the phases as milestones, and their issues, in the [pm-tree](https://pypi.org/project/pm-tree/) format.

Each phase adds a short learning path and its recorded benchmark numbers here as it finishes.

## Licence

[MIT](LICENSE). No customer documents are ever stored here: sample pages come from an openly licensed public dataset or are synthetic.
