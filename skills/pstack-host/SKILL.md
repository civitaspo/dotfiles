---
name: pstack-host
description: Translate pstack skills (poteto-mode, arena, swarm, interrogate, setup-pstack, and their siblings) to Claude Code and Codex. Read before following any pstack skill outside Cursor.
---

# pstack outside Cursor

pstack is written for Cursor. Follow each pstack skill as written and translate its Cursor terms with this page. Where a term has no translation here, do the step by hand and say so in your reply.

## Agents

Every agent pstack tells you to start is a **rex-delegate** run: a `Task` subagent, a `poteto-agent`, a worker, runner, adversary, judge, or Project worker. Each one gets its own Rex pane that the user can watch. Load the **rex-delegate** skill for the commands. Your host's built-in subagents stay available for your own lookups.

| pstack says | Here |
| --- | --- |
| kickoff, brief, subagent prompt | The run's brief file, first line included (`Read <path>/worker.md before anything else.`) |
| `run_in_background: true` | Spawn every run, then one `rex-delegate wait` over all of them |
| `subagent_type` | Nothing to set. A type that names an agent definition you cannot find: write its job into the brief |
| `readonly: true` | Write "change no files" in the brief |
| `environment: "cloud"`, `cloud_base_branch` | A local run in its own git worktree, created from that branch |
| Resume a subagent | `rex-delegate send` to its run |

Follow rex-delegate’s layout rule for each fan-out (split for one or two agents, dedicated tabs for three or more). After the final review or follow-up, the host runs `rex-delegate close` on each finished run unless the user requested an open pane.

## Models

Cursor applies `~/.cursor/rules/pstack-models.mdc` automatically. Here, read that file yourself when a skill names it. A missing file or line means the skill's default.

Translate each slug to a CLI and its flags:

| Slug | `rex-delegate spawn` arguments |
| --- | --- |
| `claude-<model>-<effort>`, with or without `-fast` | `--agent claude -- --model claude-<model> --effort <effort>` |
| Any other family (`gemini-*`, `gpt-*`) | `--agent codex -- -c model_reasoning_effort=<effort>` |
| `inherit-parent`, `auto` | `--agent` set to the CLI you are running in, with no model flags |

So `claude-opus-5-5-xhigh-fast` becomes `--model claude-opus-5-5 --effort xhigh`, and `gemini-4-neon-xhigh` becomes Codex on its configured model at `xhigh`. A panel therefore has two vendors, Claude and Codex. Where a skill needs an agent from another vendor than yours, that is Codex when you are Claude and Claude when you are Codex.

For `/setup-pstack`, skip model detection. The valid slugs are the skill's own defaults at any effort from `low` to `xhigh`.

## Other terms

| pstack says | Here |
| --- | --- |
| `AskQuestion` | Your host's question tool, or a plain question |
| todolist tool | Your host's task list |
| `/deslop`, `control-ui`, `control-cli` from `cursor-team-kit` | Not installed. Do the step by hand |
| `agent-transcripts/` under `~/.cursor/projects/` | Claude Code: `~/.claude/projects/<slug>/*.jsonl`. Codex: `~/.codex/sessions/` |
| `.cursor/skills/`, `~/.cursor/skills/` | `.agents/skills/`, `~/.agents/skills/` |
