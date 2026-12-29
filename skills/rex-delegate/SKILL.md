---
name: rex-delegate
description: Delegate work to another coding agent (Claude Code, Codex, or any agent CLI) in a new Rex pane and read its report. Use when asked to call, ask, or hand work to another agent, or to get another vendor's opinion.
---

# Delegate to an agent in a Rex pane

A **run** is one agent in its own Rex pane plus one directory. You write `brief.md` into the run, the agent writes `report.md` back. The agent never sees your conversation and you never see its chat, so the two files carry everything.

`scripts/rex-delegate` beside this file does the work. Call it by absolute path. It needs a Rex terminal (`REX_BLOCK` set).

## Steps

1. **Write the brief** to a file. It stands alone: the goal, the task, pointers to files instead of pasted content, how to verify, and what the report must contain. Done when a reader with no other context could do the task. Write it with your file-writing tool, not a shell heredoc. Hooks that inspect shell commands read a heredoc's text as part of the command and can block it. When you must not see the results yourself, make it a [sealed run](#sealed-runs).
2. **Spawn** one run per agent. The command prints the run directory. Keep it.

   ```sh
   rex-delegate spawn --agent codex --label review brief.md
   rex-delegate spawn --agent claude --label impl --cwd "$worktree" brief.md -- --model opus --effort high
   rex-delegate spawn --agent codex --label review brief.md -- -m "$model" -c model_provider="$provider" -c model_reasoning_effort=high
   ```

   `--agent` is the CLI to start. Everything after `--` goes to that CLI unchanged, so models and permission modes are chosen there (`claude --help`, `codex --help`). Codex takes the model as `-m <model>`, the provider as `-c model_provider=<name>` (a built-in provider or a `[model_providers.<name>]` table in `~/.codex/config.toml`) and the effort as `-c model_reasoning_effort=<level>`. Each one you leave out comes from that config. That file can hold API tokens, so never print it, not even through a redacting filter: one missed line leaks the token into your transcript. To check a provider name, print only the table headings: `grep -oE '^\[model_providers\.[^]]+\]' ~/.codex/config.toml`. Use split blocks in the caller’s tab for one or two simultaneous agents. The first opens to the right and the second below it. For three or more, pass `--tab` to every spawn so each agent gets a full tab. Honor an explicit layout request. Both modes preserve focus and create one block per run.

   Spawn every run of a fan-out before waiting on any. Agents that write to the same checkout need separate worktrees. Pass each one with `--cwd`.

   A few seconds after each spawn, capture its pane once (the command in step 3). A wrong model name or flag shows up there as an error or a reconnect loop, while `wait` keeps reporting `running` until it times out. Close that run and respawn it with the fix.
3. **Wait** in the background. Use one `wait` for runs whose results you only use together. When you can act on each result alone, start one `wait` per run, so a stalled run does not hold back the finished ones.

   ```sh
   rex-delegate wait --for 600 "$run1" "$run2"
   ```

   It prints one line per run and exits `0` when every run has a report. In Claude Code, start it as a background command and carry on with other work. Exit `2` means time ran out with runs still `running`: capture each such pane (`rex capture -b "$(ruby -rjson -e 'puts JSON.parse(File.read(ARGV.fetch(0))).fetch("block")' "$run/run.json")" --trim | tail -30`). An agent that is still working gets another `wait`. An agent stopped at a trust or permission prompt needs the user: tell them which pane is waiting. Then start another `wait` in the background before your turn ends, with a `--for` of hours, not minutes. Nobody knows when they will answer, and once the `wait` has expired the report arrives with no one reading it. A Codex run can also stop at a safety notice (for example "This content can't be shown"). Reword the request with `send`, or close the run and spawn a fresh one. Exit `1` means a run printed `exited`: its agent ended with no report, and the capture shows why.
4. **Read each `report.md`** and check its claims against the files before you rely on them. The report is the agent's own account. When the user is to read something in the pane, have the agent put it in its final message under headings you name, because the TUI collapses tool output. Tell the user it is there only once you have found every heading. A full-screen TUI captures just the visible part, so look for missing headings in the agent's session log.
5. **Follow up or close.** To continue with an agent that holds state worth keeping, send it another message and wait again. The previous report moves to `report-N.md`.

   ```sh
   rex-delegate send "$run" message.md
   ```

   `send` waits for the message to appear in the pane, presses Enter, and presses it again while the screen shows nothing new after the message. It exits non-zero if the message may still be unsent; check the pane then.

   After verifying the final report and completing any follow-ups, the caller must run `rex-delegate close "$run"` for each finished run, unless the user explicitly asks to keep it open. This closes the recorded block in either layout and preserves the report. Apply this rule for both Codex and Claude Code.

## Sealed runs

A **sealed run** produces results that you, the caller, are not allowed to see, such as data your client is not cleared for. The user reads them in the pane, and only status comes back to you. The rules below replace the general ones in the steps above, including the unfiltered `tail -30` capture after a timeout, the file check in step 4 and closing once the report is verified.

- **Brief:** say that the report carries status only, and that this overrides the kickoff prompt, which asks for every result in `report.md`. Repeat it in every `send` message, because `send` asks for a full report too. List the questions whose answers you need for the next step and have the report answer each with yes, no or unverified. Those answers let you continue without asking the user to read the pane for you.
- **First message:** ask only for a connection check that returns no data, then have the agent stop. Meanwhile check where the agent's process connects. A provider setting moves the model calls, but the CLI can still send analytics and app traffic to its vendor. Turn off the apps, plugins and tools the task does not need, because one that starts later opens connections this check cannot show. Send the real work once every destination is one the data may reach, and keep watching the connections while it runs. Watching only detects a leak. If the data needs a guarantee, run the agent behind an egress allowlist, or do not send it.
- **Reading back:** once results can exist, filter every read of the pane and session log so that it prints only headings and status words you chose in advance, for example `rex capture ... | grep -oE "^ *($headings) *$"`. A whole line that contains a status can carry data too. In the session log, search only the agent's last message, because your brief and its earlier messages name the same headings. The filter also applies to captures that diagnose a stalled run. Leave the agent's result files to the user.
- **Close:** the pane may hold the only copy of the results. Close it after the user says they have what they need.
