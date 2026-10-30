# hermes-skills — free agent skills by NZ1Labs

177 free, MIT-licensed skills built and battle-tested by a small multi-node homelab AI lab.

Install: drop any folder into `~/.hermes/skills/` (or your agent's skills directory) — every skill follows the open `SKILL.md` format, works with Claude Code / Codex CLI / Cursor / Hermes and friends.

## agents-integration

- **agentmail** — Give the agent its own inbox: send and receive email.
- **antigravity-cli** — Operate the Antigravity CLI (agy): plugins, auth, sandbox.
- **fastmcp** — Build, test, and deploy Python MCP servers.
- **grok** — Delegate coding to xAI Grok Build CLI (features, PRs).
- **hermes-agent-skill-authoring** — Author in-repo SKILL.md files: frontmatter and structure.
- **honcho** — Configure and troubleshoot Honcho memory for Hermes.
- **kanban-codex-lane** — Use when a Hermes Kanban worker wants to run Codex CLI as an isolated implementation lane while Hermes keeps o
- **kanban-worker** — Pitfalls, examples, and edge cases for Hermes Kanban workers. The lifecycle itself is auto-injected into every
- **mcp-oauth-remote-gateway** — Manual OAuth for remote MCP servers on headless gateways.
- **mcporter** — List, auth, and call MCP servers/tools from the terminal.
- **opencode** — Delegate coding to OpenCode CLI (features, PR review).
- **openhands** — Delegate coding to OpenHands CLI (model-agnostic, LiteLLM).
- **page-agent** — Embed an in-page natural-language GUI copilot in web apps.
- **session-recovery** — Resume a crashed/interrupted Hermes session — reconstruct "where we were" by querying the local session store 

## creative

- **architecture-diagram** — Dark-themed SVG architecture/cloud/infra diagrams as HTML.
- **ascii-art** — ASCII art: pyfiglet, cowsay, boxes, image-to-ascii.
- **baoyu-article-illustrator** — Article illustrations: type × style × palette consistency.
- **baoyu-infographic** — Infographics: 21 layouts x 21 styles (信息图, 可视化).
- **claude-design** — Design one-off HTML artifacts (landing, deck, prototype).
- **cloud-video-generation** — Use for cloud AI video generation — pricing, chains, QA.
- **creative-ideation** — Generate project ideas via creative constraints.
- **design-md** — Author/validate/export Google's DESIGN.md token spec files.
- **excalidraw** — Hand-drawn Excalidraw JSON diagrams (arch, flow, seq).
- **hyperframes** — Render MP4/WebM videos from HTML compositions.
- **kanban-video-orchestrator** — Plan and run multi-agent video production pipelines.
- **manim-video** — Manim CE animations: 3Blue1Brown math/algo videos.
- **meme-generation** — Create meme PNGs from templates with Pillow text overlay.
- **p5js** — p5.js sketches: gen art, shaders, interactive, 3D.
- **pixel-art** — Pixel art w/ era palettes (NES, Game Boy, PICO-8).
- **pretext** — Build creative browser demos with DOM-free text layout.
- **songwriting-and-ai-music** — Songwriting craft and Suno AI music prompts.
- **unreal-mcp** — Automate Unreal Engine editor scenes, actors, and renders.

## dev-workflows

- **adversarial-ux-test** — Roleplay a hostile user to find and triage UX pain points.
- **github** — GitHub via gh CLI: PRs, issues, reviews, repos, auth.
- **github-code-review** — Review PRs: diffs, inline comments via gh or REST.
- **github-issue-to-pr** — Carry a GitHub issue to a verified PR with honest CI state.
- **github-issues** — Create, triage, label, assign GitHub issues via gh or REST.
- **github-pr-workflow** — GitHub PR lifecycle: branch, commit, open, CI, merge.
- **hermes-s6-container-supervision** — Modify, debug, or extend the s6-overlay supervision tree inside the Hermes Agent Docker image — adding new ser
- **node-inspect-debugger** — Debug Node.js via --inspect + Chrome DevTools Protocol CLI.
- **plan** — Write a markdown plan to .hermes/plans/; no execution.
- **python-debugpy** — Debug Python: pdb REPL + debugpy remote (DAP).
- **rest-graphql-debug** — Debug REST/GraphQL APIs: status codes, auth, schemas, repro.
- **simplify-code** — Parallel 4-agent cleanup of recent code changes.
- **spike** — Throwaway experiments to validate an idea before build.
- **systematic-debugging** — 4-phase root cause debugging: understand bugs before fixing.
- **test-driven-development** — TDD: enforce RED-GREEN-REFACTOR, tests before code.
- **weekly-review-planning** — Weekly reset: commitments, stalled work, next-week plan.
- **writing-plans** — Write implementation plans: bite-sized tasks, paths, code.

## devops-infra

- **board-drain-watcher** — Wait for a Hermes kanban board's active (running/ready/todo) tasks to drain before running a follow-up step, s
- **cloudflare-temporary-deploy** — Deploy a Worker live, no account, via wrangler --temporary.
- **docker-management** — Manage Docker containers, images, volumes, and Compose.
- **hermes-plugin-development** — Build, test, validate, publish Hermes user plugins.
- **hide-windows-console-windows** — Stop visible Command Prompt / PowerShell / Python terminal windows from popping up on the Windows desktop when
- **m1-ollama-watchdog** — Keep a Windows-hosted Ollama instance alive with a self-healing liveness watchdog. Detects a silently-dead Oll
- **pinggy-tunnel** — Zero-install localhost tunnels over SSH via Pinggy.
- **sdlc-review** — Review Kanban handoffs and route verified outcomes.
- **shipping-security-gate** — Security gate before shipping any software or site.

## misc

- **android-ops** — Use for Android phones or TV boxes over ADB from WSL.
- **apple-notes** — Manage Apple Notes via memo CLI: create, search, edit.
- **apple-reminders** — Apple Reminders via remindctl: add, list, complete.
- **blocked-page-recovery** — Use when a fetch fails: 403/429, paywall, WAF, bot wall.
- **book-newsletter-sponsorship** — >-
- **check-m2-vram** — Check current VRAM usage and loaded models on M2 (<lab-host>). Use whenever the user asks about GPU state, VRA
- **client-side-crypto-forgery** — Use when client JS embeds crypto keys. Forge valid payloads.
- **code-exec-via-installer-channels** — Use when a target distributes software packages for exec.
- **code-wiki** — Generate wiki docs + Mermaid diagrams for any codebase.
- **competitor-news-monitor** — Watch named companies for material news; cited digests.
- **darwinian-evolver** — Evolve prompts/regex/SQL/code with Imbue's evolution loop.
- **document-to-action-items** — Extract cited obligations, deadlines, tasks from documents.
- **dogfood** — Exploratory QA of web apps: find bugs, evidence, reports.
- **domain-intel** — Passive recon of subdomains, SSL certs, WHOIS, and DNS.
- **duckduckgo-search** — Free keyless web, news, and image search via ddgs.
- **evm** — Read-only EVM client: wallets, tokens, gas across 8 chains.
- **fetch-all-product-details** — >-
- **findmy** — Track Apple devices/AirTags via FindMy.app on macOS.
- **fitness-nutrition** — Workout planning, macros, and body metrics via wger/USDA.
- **flash-attention** — Speed up long-sequence transformer training and inference.
- **fleet-calibration** — Measure what a kanban worker fleet can accurately reproduce on a regular basis. Runs a ladder of task types (t
- **get-business-brain** — >-
- **get-stories** — >-
- **gif-search** — Search/download GIFs from Tenor via curl + jq.
- **heartmula** — HeartMuLa: Suno-like song generation from lyrics + tags.
- **here-now** — Publish sites to {slug}.here.now and store files in Drives.
- **hermes-desktop-wsl** — Run Hermes desktop from WSL and build desktop plugins.
- **hermes-outbound-webhooks** — Hermes outbound webhooks: push HMAC-signed lifecycle events.
- **hermes-process-reaper** — Prevents and cleans up stale/duplicate background processes (a single
- **hermes-routing-preflight** — Validates profile->model->machine->ctx assignment before any subagent or
- **hyperliquid** — Hyperliquid market data, account history, trade review.
- **inference-sh-cli** — Run 150+ AI apps (image, video, LLM) via inference.sh CLI.
- **lab-health** — Full lab health check - M1, M2, M3 reachability, Ollama status, disk space, load. Use when asked "is everythin
- **lambda-labs** — On-demand GPU cloud instances for ML training.
- **llm-wiki** — Karpathy's LLM Wiki: build/query interlinked markdown KB.
- **merge-reconciler** — Neutral third-party resolution of agent merge conflicts.
- **ocr-and-documents** — Extract text from PDFs/scans (pymupdf, marker-pdf).
- **one-three-one-rule** — 1-3-1 decision briefs: problem, three options, one pick.
- **openhue** — Control Philips Hue lights, scenes, rooms via OpenHue CLI.
- **parallel-cli** — Agent-native web search, deep research, and enrichment.
- **pokemon-player** — Play Pokemon via headless emulator + RAM reads.
- **post-bounty** — >-
- **product-price-monitor** — Watch product, flight, or listing prices; alert on target.
- **reddit-reading** — Read Reddit: subreddits, search, threads, users. No browser.
- **search-financial-news** — >-
- **search-metrics-tokens-nfts** — >-
- **searxng-search** — Free keyless meta-search aggregating 70+ engines.
- **segment-anything** — SAM: zero-shot image segmentation via points, boxes, masks.
- **solana** — Query Solana wallets, tokens, txs, and NFTs in USD.
- **songsee** — Audio spectrograms/features (mel, chroma, MFCC) via CLI.
- **spotify** — Spotify: play, search, queue, manage playlists and devices.
- **stocks** — Stock quotes, history, search, compare, crypto via Yahoo.
- **stripe-link-cli** — Agent payments via Stripe Link — cards, SPT, approvals.
- **stripe-projects** — Provision SaaS services + sync creds via Stripe Projects.
- **usb-repair-boot-drive** — Build a bootable USB or Ventoy multi-boot repair stick.
- **webhook-subscriptions** — Webhook subscriptions: event-driven agent runs.
- **weights-and-biases** — W&B: log ML experiments, sweeps, model registry, dashboards.
- **workflow-crystallizer** — Analyze memory logs to detect recurring patterns and suggest automations — cron jobs, skills, or workflow shor
- **xurl** — X/Twitter via xurl CLI: raw post search, posting, DM, media.
- **youtube-content** — YouTube transcripts to summaries, threads, blogs.
- **yuanbao** — Yuanbao (元宝) groups: @mention users, query info/members.

## mlops

- **accelerate** — Run PyTorch training across GPUs with minimal changes.
- **chroma** — Embedding database for RAG and semantic search.
- **clip** — Zero-shot image classification and image-text search.
- **faiss** — Fast vector similarity search at billion scale.
- **guidance** — Constrain LLM output with grammars; guarantee valid JSON.
- **huggingface-hub** — HuggingFace hf CLI: search/download/upload models, datasets.
- **instructor** — Structured LLM outputs validated with Pydantic.
- **jupyter-live-kernel** — Iterative Python via live Jupyter kernel (hamelnb).
- **llava** — Vision-language chat: VQA, captioning, image dialogue.
- **modal** — Serverless GPU cloud for ML jobs and model APIs.
- **nemo-curator** — Curate LLM training data: dedupe, filter, PII redaction.
- **obliteratus** — OBLITERATUS: abliterate LLM refusals (diff-in-means).
- **outlines** — Outlines: structured JSON/regex/Pydantic LLM generation.
- **peft** — Fine-tune large LLMs with LoRA on limited GPU memory.
- **qdrant** — Vector search engine for production RAG systems.
- **saelens** — Train sparse autoencoders to interpret model features.
- **simpo** — Reference-free preference alignment, simpler than DPO.
- **slime** — RL post-training for LLMs with Megatron and SGLang.
- **stable-diffusion** — Text-to-image generation, inpainting, and img2img.
- **tensorrt-llm** — High-throughput LLM inference on NVIDIA GPUs.
- **trl-fine-tuning** — TRL: SFT, DPO, GRPO, RLOO reward modeling for LLM RLHF.
- **whisper** — Transcribe and translate speech in 99 languages.

## productivity

- **airtable** — Airtable REST API via curl. Records CRUD, filters, upserts.
- **blackbox** — Delegate coding tasks to the Blackbox AI multi-model CLI.
- **box** — Box manages cloud files, sharing, search, and metadata.
- **canvas** — Fetch Canvas LMS courses and assignments via API token.
- **docx** — Create, read, edit, template, and review Word .docx files.
- **email-inbox-triage** — Triage an inbox: prioritize threads, draft replies safely.
- **linear** — Linear: manage issues, projects, teams via GraphQL + curl.
- **meeting-action-items** — Turn meeting notes into cited decisions, owners, tickets.
- **memento-flashcards** — Spaced-repetition flashcards: create, review, quiz, export.
- **nano-pdf** — Edit text in existing PDFs via natural-language prompts.
- **notion** — Notion API + ntn CLI: pages, databases, markdown, Workers.
- **obsidian** — Read, search, create, and edit notes in the Obsidian vault.
- **pdf** — PDF files: create, read, merge, fill, OCR, edit text.
- **powerpoint** — Create, read, edit .pptx decks with python-pptx.
- **shopify** — Query Shopify Admin/Storefront GraphQL APIs via curl.
- **siyuan** — Query and edit a SiYuan knowledge base via its API.
- **teams-meeting-pipeline** — Teams meeting summaries, job replay, Graph subscriptions.
- **telephony** — Provision Twilio numbers, SMS/MMS, and AI outbound calls.
- **xlsx** — Create, read, edit Excel .xlsx workbooks and CSVs.

## research

- **arxiv** — Search arXiv papers by keyword, author, category, or ID.
- **bioinformatics** — Gateway to 400+ genomics and computational biology skills.
- **blogwatcher** — Monitor blogs and RSS/Atom feeds via blogwatcher-cli tool.
- **drug-discovery** — Drug discovery: ChEMBL search, drug-likeness, interactions.
- **gitnexus-explorer** — Serve an interactive codebase knowledge graph web UI.
- **grounded-citations** — Ground answers and documents in cited, verifiable sources.
- **osint-investigation** — Follow the money via public records and sanctions data.
- **qmd** — Hybrid local search over notes, docs, and transcripts.
- **research-paper-writing** — Write ML papers for NeurIPS/ICML/ICLR: design→submit.
- **rss-feeds** — Read RSS, Atom, JSON feeds; discover feeds behind a page.
- **scrapling** — Scrape sites with stealth browsing and Cloudflare bypass.
- **travel-planning** — Verified trip budgets, itinerary sweeps, trip websites
- **watchers** — Poll RSS, JSON APIs, and GitHub with watermark dedup.

## security

- **1password** — Set up op CLI, sign in, and read or inject secrets.
- **ad-ntds-escalation** — Use when attacking AD with any foothold. PTH to NTDS ladder.
- **godmode** — Jailbreak LLMs: Parseltongue, GODMODE, ULTRAPLINIAN.
- **minecraft-modpack-server** — Host modded Minecraft servers (CurseForge, Modrinth).

## License

MIT — use, fork, remix freely. More skills and paid agent packs: agensi.io/creators/nz1labs
