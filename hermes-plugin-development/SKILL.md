---
name: hermes-plugin-development
description: "Build, test, validate, publish Hermes user plugins."
---

# Hermes Plugin Development

Class recipe for Hermes user-space plugins (hook-based behavior guards, result
transformers, lifecycle automation). Worked example: hermes-agent skill,
the `hermes-agent` skill → `references/loop-guard-plugin.md`. Push mechanics: `publish-local-tools` skill.

## Where plugins live
- `~/.hermes/plugins/<name>/` — USER space. DURABLE: survives `hermes update`.
- `<repo>/plugins/<name>/` — bundled; updates overwrite it. Never ship your own here.
- A plugin = `__init__.py` (code + `register(ctx)`) + `plugin.yaml` (manifest).

## Build contract
- `register(ctx)` calls `ctx.register_hook("<hook_name>", fn)` once per hook.
- `pre_tool_call` returns `None` (proceed) or `{"action": "block", "message": ...}`
  (message becomes the tool result). `approve` escalates to the human gate.
- `transform_tool_result` returns `None` (unchanged) or the modified result string.
- Manifest must declare capabilities or `hermes plugins validate` FAILS:
  `hooks:` AND `provides_hooks:` (both lists, matching registrations), plus
  `provides_tools: []` even when empty.
- Import stdlib modules (e.g. logging) explicitly — loader context does not pre-inject them.

## Enable + validate
1. `hermes plugins validate <plugin_dir>` — the CI gate; run BEFORE enabling.
2. `hermes plugins enable <name>` — adds to the `plugins.enabled` ALLOWLIST in config.yaml.
   User plugins are opt-in: discovery finds them, the allowlist gates them.
3. Activates on next gateway/desktop restart — plugins do not hot-load into a live session.

## Test through the REAL dispatch path
Do not call hook functions directly. Simulate production:

```python
import sys; sys.path.insert(0, '<hermes-agent repo>')
from hermes_cli.plugins import _dispatch_pre_tool_call_hooks
block, args = _dispatch_pre_tool_call_hooks("read_file", {...}, session_id="test")
```

Assert: block-onset exactness (blocks exactly on call N, not N-1, across 5+ calls);
per-session isolation and fresh-session reset; escape hatches (kill-switch env, varied
args pass); fail-open (an exception inside the hook never blocks).
For transform hooks, exercise the INTERLEAVED pre→transform order — running all pre-calls
then checking the transform verifies nothing about live ordering.

## Design rules (a guard that misfires is worse than no guard)
- FAIL OPEN on every internal error — wrap hook bodies in try/except returning None.
- PITFALL: pre and transform hooks BOTH fire per call in production. If both mutate a
  shared counter, blocks land one call early. Exactly one hook counts; the other peeks
  read-only. (Catch this only by simulating the combined pipeline — direct hook calls
  hide it.)
- Give the model escape hatches: env kill-switch, env-tunable threshold, and args
  variation passing by design (different args = different signature).
- Normalize args PER TOOL to a behavior signature, not a byte hash (read_file keys on
  path so any offset is the same exploration). A write/patch to a path RESETS related
  read counters — edit-then-verify is legitimate working memory, not looping.
- TTL + size-cap any in-memory state; key it per session.

## Publish (share decision + mechanics)
- Worth-sharing check BEFORE staging: (1) demand evidence — open issues on major agent
  repos describing the failure, or a commercial product selling the same fix; (2) read
  the repo's CONTRIBUTING.md — behavior guards are usually standalone-repo material;
  memory providers and vendor integrations are often rejected in-tree; (3) install
  format — `hermes plugins install owner/repo` makes any public repo with `__init__.py`
  + `plugin.yaml` one-command installable.
- Stage: focused repo (code, README with why + measured evidence, MIT LICENSE,
  .gitignore). Leak-scan ALL files for LAN IPs, usernames, absolute paths, secrets —
  brand attribution lines are fine.
- Re-run the validate gate against the staged copy AND test the staged copy through the
  real dispatch path before pushing.
- Staging is NOT publishing: present the staged repo and wait for explicit user go
  (irreversible external action).
