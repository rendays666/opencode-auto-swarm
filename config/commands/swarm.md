---
description: Force an exhaustive auto-swarm run for a task
agent: swarm-orchestrator
model: alibaba-token-plan/deepseek-v4.1-flash-1214
subagent: false
---
Run an exhaustive auto-swarm for: $ARGUMENTS

Requirements:
1. Decompose the task into independent workstreams and launch multiple subagents in parallel in one round.
2. Use `swarm-fast`, `swarm-strong`, and `swarm-code` as appropriate; use up to 8 workers when the task justifies it.
3. Run an independent `swarm-reviewer` over the combined draft before answering.
4. Never build/install/test locally; produce repo-ready artifacts for GitHub/CI instead.
5. Return one concise synthesized answer with key evidence and any unresolved risks.
