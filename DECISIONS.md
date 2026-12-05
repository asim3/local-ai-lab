# Decisions

Decisions Claude made on its own, each tagged **[Claude]**, and the hard decisions that are the owner's. Both go into one review page, an artifact built from this file by `scripts/decisions_page.py`, where he answers each one. A decision he overturns is changed and marked here. Once he answers a hard decision, the answer is also recorded where it applies: in `SPEC.md` or in the notes of a `pm/` issue.

## For the owner

Hard decisions, each with Claude's recommendation. He answers Agree or Disagree; Disagree means change.

| # | Date | Question | Claude's recommendation |
|---|---|---|---|

None yet.

## Claude's decisions

The handover itself carried three Claude picks, made in the car: Qwen2.5 7B Instruct at Q4_K_M for phase 1, Qwen2.5-VL 7B for phase 2, and comparing Q4_K_M with Q8_0 in phase 4. They are listed as H1 to H3.

| # | Date | Decision **[Claude]** | Why |
|---|---|---|---|
| H1 | 2026-12-04 | Phase 1 text model: Qwen2.5 7B Instruct, Q4_K_M. | From the handover, which gives no reason. Qwen2.5 lists Arabic among its supported languages. |
| H2 | 2026-12-04 | Phase 2 vision model: Qwen2.5-VL 7B, model GGUF and mmproj. | From the handover, which gives no reason. Whether it reads Arabic handwriting is what phase 2 tests. |
| H3 | 2026-12-04 | Phase 4 also compares Q4_K_M with Q8_0 on speed and Arabic accuracy. | From the handover. |
| D1 | 2026-12-04 | The handover became `SPEC.md`: renamed, with a new title and one line saying where it came from. No other change. | pm-tree keeps each milestone's goal and gate in `SPEC.md`, and each fact is written once, so a second copy would drift. |
| D2 | 2026-12-04 | Commits go straight to `main` and are pushed, with no branches or pull requests. Commits that touch an issue still start with its ID. | A one-person lab, like `openmetadata-dq-lab`. pm-tree's merge-request workflow is for products with reviewers. |
| D3 | 2026-12-04 | GitHub Actions runs `pm-tree --summary` on every push. | pm-tree's guide asks for it in CI. One short workflow file, no other tool. |
| D4 | 2026-12-04 | `pm/config.yaml` names one repo, `local-ai-lab`. Every issue's `repo` is it. | pm-tree's default repos are backend, frontend and mobile; this lab has one. |
| D5 | 2026-12-04 | 18 issues in 4 milestones, one milestone per phase. Phase 1's learning path is its own issue (I-007); in phases 2 to 4 it is part of the phase's last issue. | Small issues that each end in something checkable. |
| D6 | 2026-12-04 | llama.cpp is cloned at a pinned release into `llama.cpp/`, and models download into `models/`, both inside the repo and git-ignored, each by a short Bash script. | The lab stays in one folder, and a pinned release makes the numbers repeatable. |
| D7 | 2026-12-04 | The go or no-go verdict (I-012) is treated as the owner's decision, presented with Agree and Disagree. | It decides whether the offering is worth pursuing. |
| D8 | 2026-12-04 | The licence reads "Copyright (c) 2026 Asim", as in `openmetadata-dq-lab`. The repo's description on GitHub is "Learning lab: local AI models with llama.cpp and Vulkan on a mini PC, toward on-prem classification and transcription of handwritten Arabic documents". | Same style as his other lab. |
| D9 | 2026-12-04 | llama.cpp is pinned to its latest stable release, `v1.1.1` (published 2026-12-04), not to one of the nightly `b` builds. | A stable release is the one to repeat numbers on. A later release can replace it in a commit of its own. |
| D10 | 2026-12-04 | llama.cpp is built without OpenSSL. Models are downloaded by our own `curl` script, with a SHA-256 check, rather than by llama.cpp's `-hf` option. | One fewer package to install, and the download is pinned and checked. |
| D11 | 2026-12-04 | One review page holds both the owner's hard decisions (Agree or Disagree) and Claude's decisions (Keep or Change), built from this file by a short script. Answers save to the page's own database, which only the owner can write, so Claude reads them without being told. | One link to open on any device. This file stays the only list, and the page never holds a second copy. |
| D12 | 2026-12-05 | llama.cpp is built without its tests and examples, and with `LLAMA_BUILD_IS_DEV=OFF`, so the version reads `1.1.1` rather than `1.1.1-dev`. | The lab needs only the tools. Upstream turns the flag off when it builds from a release tag. |
| D13 | 2026-12-05 | The text model comes from Qwen's own GGUF repo, pinned to a commit, though it splits Q4_K_M into two parts. Model files, URLs and hashes live in `scripts/models.txt`, which `scripts/download-model.sh` reads by set name. | The maker's own files rather than a third party's conversion. One list serves the phase 2 vision model and phase 4's Q8_0 too. |
| D14 | 2026-12-05 | llama-server runs with `-c 8192`, on `127.0.0.1` only, started by hand from the README's command rather than as a service. | Left to itself, llama.cpp took a 70,144-token context and a 3.8 GiB cache, far more than a page needs. Phase 3 decides how Docker reaches it. |
