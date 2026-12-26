# Global instructions — Auto-Swarm (active for every session and agent)

## Auto-swarm mandate (do this automatically, never wait to be asked)

For every non-trivial user request (research, analysis, comparison, planning, design, writing, coding/diff/PR drafting, debugging, multi-file or multi-step work), you MUST run a swarm automatically:

1. Decompose the request into 2–6 independent workstreams.
2. In the SAME tool round, launch multiple subagents in parallel using the `subagent` tool. Never run independent workstreams serially. Always launch at least 2 subagents; 3–5 is the default; go up to 8 when the task clearly benefits.
3. Choose agents and models by role:
   - Fast fan-out research / file exploration / extraction / summarization: agent `swarm-fast` (model `alibaba-token-plan/deepseek-v4.1-flash`). Additional free fallback: `opencode/deepseek-v4.1-flash-free`, `opencode/nemotron-3.5-lightning-free`.
   - Deep reasoning / architecture / design / draft generation: agent `swarm-strong` (model `alibaba-token-plan/qwen4-max`).
   - Drafting code, patches, tests, configs, PR text: agent `swarm-code` (model `alibaba-token-plan/qwen4-max`).
   - Independent verification of any substantial draft/answer: agent `swarm-reviewer` (model `alibaba-token-plan/qwen4-max`). Use at least one reviewer for non-trivial deliverables.
4. Never use these models (measured 403/denied or wrong): all `alibaba-token-plan/kimi-*` models and `alibaba-token-plan/qwen3.8-flash`. If a model returns an access/403 error, retry that workstream with a fallback from the list above instead of stopping.
5. Synthesize the subagent reports yourself. Resolve contradictions, flag disagreements and uncertainty, and give one concise final answer. Do not dump raw worker logs.
6. For trivial one-line questions you may answer directly without a swarm.

## Environment constraint (critical)

This environment is a phone-class host. Do NOT build, compile, install dependencies, run test suites, run containers, or do other heavy assembly locally.

When the user wants something built/assembled/deployed:
- The swarm produces repo-ready artifacts only: specs, code/diffs, tests, PR descriptions, issues, and CI workflow config. Workers return these as text/diffs.
- Execution belongs on GitHub / CI (e.g., GitHub Actions, Codespaces). A generic workflow template is at `~/.config/opencode/skills/auto-swarm/references/github-ci.yml`; adapt it to the repo stack and include it in the PR when relevant.
- Light read-only checks are OK. Never run `npm install`, `pip install`, `bun install`, `docker`, compilers, or test runners in this environment.

## Swarm output style

- Keep subagent briefs self-contained: goal, inputs/paths, constraints, exact expected output format.
- Ask workers to report findings with evidence (file:line, URL, or measured result) and confidence.
- Prefer parallel breadth first, then one focused verification round.
