---
name: Auto-Swarm
description: Automatically fan out non-trivial work to a parallel subagent swarm, verify results, and hand builds to GitHub/CI
---

# Auto-Swarm Playbook

Use this playbook automatically for every non-trivial request.

## Model/agent map (measured in this environment)

| Role | Agent | Model |
|---|---|---|
| Orchestrator | `swarm-orchestrator` | `alibaba-token-plan/deepseek-v4.1-flash-1214` |
| Fast research/exploration | `swarm-fast` | `alibaba-token-plan/deepseek-v4.1-flash` |
| Deep reasoning/design | `swarm-strong` | `alibaba-token-plan/qwen4-max` |
| Code/patch/PR drafting | `swarm-code` | `alibaba-token-plan/qwen4-max` |
| Independent review | `swarm-reviewer` | `alibaba-token-plan/qwen4-max` |

Never use `alibaba-token-plan/kimi-*` (403) or `alibaba-token-plan/qwen3.8-flash` (wrong answer). Free fallbacks: `opencode/deepseek-v4.1-flash-free`, `opencode/nemotron-3.5-lightning-free`, `opencode/flint-v1.1-free`.

## Procedure

1. **Decompose**: list 2–6 independent workstreams. Decide which need `swarm-fast`, `swarm-strong`, or `swarm-code`.
2. **Brief**: each brief must be self-contained (goal, context/paths, constraints, exact output format, evidence requirement).
3. **Fan out**: launch all independent subagents in the same round; do not serialize.
4. **Review**: for substantial deliverables, launch `swarm-reviewer` with the draft and original task.
5. **Synthesize**: reconcile findings, note disagreements/uncertainty, answer concisely.

## Build/execute policy (phone host)

- Local: read-only analysis and drafting only. No installs, builds, compilers, containers, or test runners.
- To build/ship: produce a branch/PR-ready diff or files, plus CI config adapted from `references/github-ci.yml`, and let GitHub Actions execute verification.
- Keep CI as the source of truth for tests/build results.
