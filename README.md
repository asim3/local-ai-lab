# local-ai-lab

A public learning lab for running AI models locally with llama.cpp on a mini PC. The goal is to learn enough to choose a serving stack for classifying and transcribing scanned, handwritten Arabic documents on a customer's own hardware, and to estimate the tokens and processing time per page. This machine is the lab, not production.

| Phase | What | Status |
|---|---|---|
| 1 | Baseline: llama.cpp with Vulkan, one 7B text model, speed on the CPU and on the integrated GPU | Planned |
| 2 | Arabic vision: a vision-language model on 10 to 20 handwritten pages, classifying and transcribing them, ending in a go or no-go verdict | Planned |
| 3 | A Django app that logs each call's tokens and time | Planned |
| 4 | Measurement: tokens and seconds per page, a 50-page day, two quantisations compared | Planned |

## The machine

Beelink SER5 mini PC: Ubuntu 26.04, AMD Ryzen 5 5500U (12 threads), Radeon "Lucienne" integrated graphics, 16 GB RAM shared with the graphics chip (the BIOS reserves 4 GB for it). llama.cpp runs on the host; everything else runs in Docker.

## Out of scope

Grafana or any dashboards, usage limits or quotas, vLLM or rented GPUs, production hardware specs, LiteLLM or any gateway.

## Where to read what

- [SPEC.md](SPEC.md): the owner's handover, kept as the spec: phases, rules and what is out of scope.
- [pm/](pm/): the phases as milestones, and their issues, in the [pm-tree](https://pypi.org/project/pm-tree/) format.

Each phase adds a short learning path and its recorded benchmark numbers here as it finishes.

## Licence

[MIT](LICENSE). No customer documents are ever stored here: sample pages come from an openly licensed public dataset or are synthetic.
