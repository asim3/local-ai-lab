# CLAUDE.md

Guidance for Claude Code in this repo. The spec is [SPEC.md](SPEC.md), the owner's handover. The work is tracked in [pm/](pm/). Setup, learning paths and results for people are in [README.md](README.md).

## What this is

A public learning lab (MIT) on the owner's Beelink mini PC: llama.cpp with Vulkan on an AMD integrated GPU, then a vision-language model on handwritten Arabic pages, then a Django app that logs tokens and time per call, then measurements a customer could be quoted. It serves an idea for an on-prem service; the Beelink is the lab, not production.

## Working in pm/

- pm-tree 1.2.0 is pinned in `requirements-dev.txt`. Set up with `python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt`. Read `.venv/bin/pm-tree --guide` before changing `pm/`.
- At the start of a session: `git fetch`, `git status`, `.venv/bin/pm-tree --summary`.
- Commit straight to `main` and push with every commit (DECISIONS.md, D2). No branches or pull requests. A commit that touches an issue starts with its ID. Run `pm-tree` before every commit that touches `pm/`; CI runs it on every push.
- An issue's status change goes in the same commit as the work that closes it.

## Decisions

- **Easy decisions:** make them quickly, and add each to [DECISIONS.md](DECISIONS.md) as a `D` row, tagged **[Claude]**.
- **Hard decisions are his:** add each to DECISIONS.md's *For the owner* table as an `O` row, with your recommendation. He answers Agree or Disagree; Disagree means change, and he says what afterwards. Record his answer in the issue's notes or SPEC.md.
- **One review page holds both:** the artifact "local-ai-lab decisions", slug `c086c1af-efff-425c-8da5-12b865790f4c` (https://claude.ai/artifact/Qmtfk89to2Jzsp5Gv7TA8b), private to the owner. After changing DECISIONS.md, run `python3 scripts/decisions_page.py` and republish `build/decisions.html` as its `index.html` with `publish_files` (slug and the live version from `get_artifact`). Its db rules let only the owner write.
- **Read his answers** with `db_list` on that slug, collection `answers`: one document per decision ID, with `answer` (`keep`, `change`, `agree` or `disagree`), an optional `note`, and `at`. Act on each `change` or `disagree`, mark it in DECISIONS.md, then delete its document with `db_write` once handled.

## Rules

- **Public means public.** No customer documents, ever. Sample pages come from an openly licensed public dataset, with its licence cited, or are synthetic. Nothing from the owner's job, and no secrets.
- **Tokens come from the server.** Read them from llama-server's `usage` field, and for streaming set `stream_options: {"include_usage": true}`. Never count tokens in the app.
- **Keep it lean.** A short Python or Bash script before any new tool. What is out of scope is in SPEC.md.
- **No Arabic in terminal replies.** The owner's terminal can't show it. Arabic text goes in a file; the reply summarises it in English and points to it with `path:line`.

## The machine

- Beelink SER5, Ubuntu 26.04, Ryzen 5 5500U, Radeon "Lucienne" iGPU, 16 GB RAM shared with the iGPU. See the README's hardware section for what was measured.
- llama.cpp runs on the host, built into `llama.cpp/`; models live in `models/`. Both are git-ignored. Everything else runs in Docker.
- Other repos' Docker stacks share the memory. **Before any benchmark, ask the owner to stop them**; don't stop them yourself.
- Commands that need `sudo` are the owner's: give him the line to run as `! sudo ...`.
