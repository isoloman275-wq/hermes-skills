---
name: huggingface-hub
description: "HuggingFace hf CLI: search/download/upload models, datasets."
version: 1.0.0
author: Hugging Face
license: MIT
tags: [huggingface, hf, models, datasets, hub, mlops]
platforms: [linux, macos, windows]
---

# Hugging Face CLI (`hf`) Reference Guide

The `hf` command is the modern command-line interface for interacting with the Hugging Face Hub, providing tools to manage repositories, models, datasets, and Spaces.

> **IMPORTANT:** The `hf` command replaces the now deprecated `huggingface-cli` command.

## Quick Start
*   **Installation:** `curl -LsSf https://hf.co/cli/install.sh | bash -s`
*   **Help:** Use `hf --help` to view all available functions and real-world examples.
*   **Authentication:** Recommended via `HF_TOKEN` environment variable or the `--token` flag.

---

## Core Commands

### General Operations
*   `hf download REPO_ID`: Download files from the Hub.
*   `hf upload REPO_ID`: Upload files/folders (recommended for single-commit).
*   `hf upload-large-folder REPO_ID LOCAL_PATH`: Recommended for resumable uploads of large directories.
*   `hf sync`: Sync files between a local directory and a bucket.
*   `hf env` / `hf version`: View environment and version details.

### Authentication (`hf auth`)
*   `login` / `logout`: Manage sessions using tokens from [huggingface.co/settings/tokens](https://huggingface.co/settings/tokens).
*   `list` / `switch`: Manage and toggle between multiple stored access tokens.
*   `whoami`: Identify the currently logged-in account.

### Repository Management (`hf repos`)
*   `create` / `delete`: Create or permanently remove repositories.
*   `duplicate`: Clone a model, dataset, or Space to a new ID.
*   `move`: Transfer a repository between namespaces.
*   `branch` / `tag`: Manage Git-like references.
*   `delete-files`: Remove specific files using patterns.

---

## Specialized Hub Interactions

### Datasets & Models
*   **Datasets:** `hf datasets list`, `info`, and `parquet` (list parquet URLs).
*   **SQL Queries:** `hf datasets sql SQL` — Execute raw SQL via DuckDB against dataset parquet URLs.
*   **Models:** `hf models list` and `info`.
*   **Papers:** `hf papers list` — View daily papers.

### Discussions & Pull Requests (`hf discussions`)
*   Manage the lifecycle of Hub contributions: `list`, `create`, `info`, `comment`, `close`, `reopen`, and `rename`.
*   `diff`: View changes in a PR.
*   `merge`: Finalize pull requests.

### Infrastructure & Compute
*   **Endpoints:** Deploy and manage Inference Endpoints (`deploy`, `pause`, `resume`, `scale-to-zero`, `catalog`).
*   **Jobs:** Run compute tasks on HF infrastructure. Includes `hf jobs uv` for running Python scripts with inline dependencies and `stats` for resource monitoring.
*   **Spaces:** Manage interactive apps. Includes `dev-mode` and `hot-reload` for Python files without full restarts.

### Storage & Automation
*   **Buckets:** Full S3-like bucket management (`create`, `cp`, `mv`, `rm`, `sync`).
*   **Cache:** Manage local storage with `list`, `prune` (remove detached revisions), and `verify` (checksum checks).
*   **Webhooks:** Automate workflows by managing Hub webhooks (`create`, `watch`, `enable`/`disable`).
*   **Collections:** Organize Hub items into collections (`add-item`, `update`, `list`).

---

## Advanced Usage & Tips

### Global Flags
*   `--format json`: Produces machine-readable output for automation.
*   `-q` / `--quiet`: Limits output to IDs only.

### Extensions & Skills
* **Extensions:** Extend CLI functionality via GitHub repositories using `hf extensions install REPO_ID`.
* **Skills:** Manage AI assistant skills with `hf skills add`.

## Pitfalls

- **Price a download from the Hub API BEFORE pulling it — never guess a model's size.**
  `curl -s "https://huggingface.co/api/models/<repo>?blobs=true"` returns `siblings[]` with
  `rfilename` (every file, including per-quant subdirectories) and `size` (exact bytes) — so
  tier/quant selection and free-space planning become a lookup instead of a guess. Drop
  `?blobs=true` when only the file list matters (e.g. checking whether a repo ships extra
  prebuilt assets next to the weights before writing them off). Do this before any
  multi-GB fetch: the same call also reveals shared files between variants (an identical
  shard/look-up table in sibling folders means switching variant later costs only the
  differing shard).
- **`hf download --include <glob>` can silently no-op.** Globs are matched against the
  repo tree, not the local path, and a pattern that misses leaves you with an empty
  destination and exit code 0. For pattern-scoped pulls use the Python API:
  `snapshot_download(REPO, allow_patterns=["<dir>/*"], local_dir=<dest>)`, then list the
  destination to confirm file count and sizes. Also remember `local_dir` writes land in
  `<dest>`, not the HF cache — verify `<dest>`, not `~/.cache/huggingface`.
- **`huggingface-cli` is DEAD, not just deprecated.** Running `huggingface-cli download ...` now exits 1 with `huggingface-cli is deprecated and no longer works. Use hf instead.` If a background download "failed," check whether the command used `huggingface-cli` — switch to `hf download` (identical args: `hf download REPO_ID --local-dir <dir> --local-dir-use-symlinks False`). A process that exited 1 on the deprecated CLI may have left a COMPLETE download from an earlier successful run untouched.
- **Verify the `--local-dir` destination, NOT the cache.** When you pass `--local-dir <dir>`, the files land in `<dir>` and `~/.cache/huggingface` stays near-empty (≈12K). Checking the cache and seeing "nothing" leads to a FALSE "never downloaded" report. Always `ls <dir>/*.safetensors` (count shards + sizes) to confirm a download actually completed before re-pulling or claiming it's missing.
