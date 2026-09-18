# hermes-skills

A curated, **scrubbed** set of proven [Hermes Agent](https://github.com/NousResearch/Hermes-Agent)
skills for running a multi-machine AI homelab and its autonomous fleets. Private
topology has been replaced with placeholders (`<lab-host>`, `<home>`) so you can
drop these into your own setup.

## Skills

- `board-drain-watcher/` — wait for a kanban board to clear before running a follow-up step.
- `check-m2-vram/` — quick VRAM + loaded-model check for a GPU node.
- `fleet-calibration/` — measure kanban worker accuracy (PASS / faked-done / crash) via deterministic marker-file tasks.
- `hermes-desktop-wsl/` — run and debug the Hermes desktop app from WSL/WSLg: renderer-crash triage, window recovery, launcher discipline, desktop-plugin templates.
- `hermes-outbound-webhooks/` — HMAC-signed lifecycle event push from Hermes to external endpoints.
- `hermes-routing-preflight/` — validates profile→model→machine→context before a run.
- `lab-health/` — full homelab health check (reachability, Ollama models, GPU/VRAM, services).
- `m1-ollama-watchdog/` — self-healing Ollama liveness watchdog (relaunches a silently-dead server so dependent fleets don't stall).
- `session-recovery/` — resume a crashed/interrupted Hermes session by reconstructing state from history + workspace.
- `shipping-security-gate/` — security-threats layer to run before shipping any app, site, or public code.
- `systematic-debugging/` — 4-phase root-cause debugging: understand the bug before fixing it.
- `watchers/` — poll RSS/JSON/GitHub feeds with watermark dedup for change alerting.
- `webhook-subscriptions/` — event-driven agent runs triggered by external webhooks.

Each folder is a drop-in Hermes skill (`SKILL.md`, plus any helper script it ships).

## More

Operator-grade packs — local-AI lab operations (model fitting, VRAM tuning,
multi-node routing, PXE hardware revival) and agent operating discipline
(verification harnesses, evidence gates, crash breakers, cron management) —
are available on the [NZ1Labs Agensi store](https://www.agensi.io/creators/huxs-nz1labs).

Built by NZ1Labs. MIT licensed.
