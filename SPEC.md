# Spec: local-ai-lab

The owner's handover of 2026-12-04, kept as the spec. Each phase is a milestone in `pm/`, and its "Done when" is the milestone's gate. Later changes are in git history.

## Context
I'm Asim. This is a public learning lab (MIT license, github.com/asim3), same style as my openmetadata-dq-lab repo. It runs on my Beelink SER5 mini PC: Ubuntu 26.04 host, AMD Ryzen 5 5500U (12 threads) with Radeon "Lucienne" integrated graphics, 16 GB RAM shared with the iGPU. The BIOS reserves 4 GB for the GPU, so Ubuntu sees 11 GiB. My other repos' Docker stacks share that memory: with them up, about 6 GiB is free, so ask me to stop them before benchmarks. llama.cpp runs on the host, not in Docker; everything else is Docker per repo.

End goal: learn enough to choose a production serving stack for an on-prem offering that classifies and transcribes scanned, handwritten Arabic documents on the customer's own hardware, and to estimate tokens and processing time per page for customers. The Beelink is the lab, not production.

## Phases (agreed order)
1. Baseline — confirm the iGPU (lspci), install Mesa Vulkan drivers + vulkan-tools, verify with vulkaninfo. Build llama.cpp from source with Vulkan enabled. Download one text GGUF (Claude: Qwen2.5 7B Instruct, Q4_K_M). Chat in llama-cli, run llama-bench CPU-only vs GPU-offloaded, start llama-server, send one curl request and show the OpenAI-style `usage` field.
   Done when: server answers, two tokens/sec numbers recorded.
2. Arabic vision — vision-language model in llama.cpp (Claude: Qwen2.5-VL 7B, model GGUF + mmproj). 10–20 handwritten Arabic pages. Two tasks per page: classify document type, transcribe text. Check results by eye.
   Done when: written go/no-go verdict on whether a small local model is good enough.
3. Django + usage logging — Django app (Docker) calling llama-server over the OpenAI-compatible API. One model storing per call: user, customer, model name, prompt tokens, completion tokens, duration, timestamp. Read tokens from the server's `usage` field (never count tokens ourselves); for streaming, set stream_options include_usage. Per-customer totals = group-by query or Django admin.
   Done when: every call writes a row, totals per customer and per user visible.
4. Measurement — run the full Arabic sample set through the Django app. From the usage table: per-page input tokens, output tokens, seconds; averages for classification vs transcription separately; projected time for a 50-page day. (Claude: also compare Q4_K_M vs Q8_0 on speed vs Arabic accuracy.)
   Done when: a results table in the README I could quote to a customer.

## Out of scope
Grafana or any dashboards, usage limits/quotas, vLLM or rented GPUs, production hardware specs, LiteLLM or any gateway.

## Rules
- Public repo: no customer documents ever. Sample pages from a public handwritten Arabic dataset or synthetic pages (Claude: check licensing; prefer an openly licensed dataset).
- README with a short learning path per phase, plus recorded benchmark numbers.
- Project management in a pm/ folder in the pm-tree format (one folder per milestone = phase, one file per issue, links stored on both sides), validated with pm-tree, pinned from PyPI in the dev requirements (1.2.0). `pm-tree --guide` is its guide.
- Easy decisions: make them quickly. Any decision you make on your own gets a "Claude" tag, and all Claude-tagged decisions go into one review artifact for me.
- Hard owner decisions only: present as an artifact with Agree / Disagree buttons. Disagree means change; I'll say what to change afterwards.
- Keep it lean: no extra tools where a short Python or Bash script will do.

## Start
Create the repo on GitHub as asim3/local-ai-lab (public, MIT) from /webapps/local-ai-lab. Then create the pm/ milestones and issues for all four phases, then begin phase 1 by detecting the Beelink's CPU and iGPU and reporting what you found.
