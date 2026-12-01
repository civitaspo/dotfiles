---
name: rex-delegate
description: Delegate work to another coding agent (Claude Code, Codex, or any agent CLI) in a new Rex pane and read its report. Use when asked to call, ask, or hand work to another agent, or to get another vendor's opinion.
---

# Delegate to an agent in a Rex pane

A **run** is one agent in its own Rex pane plus one directory. You write `brief.md` into the run, the agent writes `report.md` back. The agent never sees your conversation and you never see its chat, so the two files carry everything.

`scripts/rex-delegate` beside this file does the work. Call it by absolute path. It needs a Rex terminal (`REX_BLOCK` set).

## Steps

1. **Write the brief** to a file. It stands alone: the goal, the task, pointers to files instead of pasted content, how to verify, and what the report must contain. Done when a reader with no other context could do the task.
2. **Spawn** one run per agent. The command prints the run directory. Keep it.

   ```sh
   rex-delegate spawn --agent codex --label review brief.md
   rex-delegate spawn --agent claude --label impl --cwd "$worktree" brief.md -- --model opus --effort high
   ```

   `--agent` is the CLI to start. Everything after `--` goes to that CLI unchanged, so models and permission modes are chosen there (`claude --help`, `codex --help`). Codex takes effort as `-c model_reasoning_effort=high`. The first pane opens to the right of yours and later ones stack below it, with focus left where it is. For more agents than fit in one column, add `--tab` to give each its own tab.

   Spawn every run of a fan-out before waiting on any. Agents that write to the same checkout need separate worktrees. Pass each one with `--cwd`.
3. **Wait** on all the runs with one command.

   ```sh
   rex-delegate wait --for 600 "$run1" "$run2"
   ```

   It prints one line per run and exits `0` when every run has a report. In Claude Code, start it as a background command and carry on with other work. Exit `2` means time ran out with runs still `running`: capture each such pane (`rex capture -b "$(cat "$run/block")" --trim | tail -30`). An agent that is still working gets another `wait`. An agent stopped at a trust or permission prompt needs the user: tell them which pane is waiting. Exit `1` means a run printed `exited`: its agent ended with no report, and the capture shows why.
4. **Read each `report.md`** and check its claims against the files before you rely on them. The report is the agent's own account.
5. **Follow up or close.** To continue with an agent that holds state worth keeping, send it another message and wait again. The previous report moves to `report-N.md`.

   ```sh
   rex-delegate send "$run" message.md
   ```

   When a run is finished, leave its pane open for the user unless they asked for cleanup (`rex block close "$(cat "$run/block")"`).
