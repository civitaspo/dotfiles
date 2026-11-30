#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
delegate="$repo_root/skills/rex-delegate/scripts/rex-delegate"
test_dir="$(mktemp -d)"
trap 'rm -rf "$test_dir"' EXIT
mkdir -p "$test_dir/bin"
cat >"$test_dir/bin/rex" <<'REX'
#!/usr/bin/env bash
set -euo pipefail
case "$1" in
  run | split)
    printf '%s\n' "$*" >>"$CALLS"
    printf '{"block_ids":["block:new"]}\n'
    ;;
  block) cat "$PROCESS" ;;
  *) printf '%s\n' "$*" >>"$CALLS" ;;
esac
REX
for agent in claude codex; do
  cat >"$test_dir/bin/$agent" <<'AGENT'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$ARGS"
AGENT
done
chmod +x "$test_dir/bin/"*
export CALLS="$test_dir/calls" PROCESS="$test_dir/process" ARGS="$test_dir/args"
export PATH="$test_dir/bin:$PATH" REX_BLOCK=block:self
export REX_DELEGATE_DIR="$test_dir/runs" REX_DELEGATE_POLL=0 REX_DELEGATE_SETTLE=0

fails() {
  if "$@" >/dev/null 2>&1; then
    printf 'Expected failure: %s\n' "$*" >&2
    exit 1
  fi
}

# spawn starts Claude Code in a background tab with rules for the run directory.
printf 'Review the change.\n' >"$test_dir/brief.md"
run="$("$delegate" spawn --agent claude --label 'my review' --cwd /work "$test_dir/brief.md" -- --model opus)"
[[ "$(cat "$run/brief.md")" == 'Review the change.' ]]
[[ "$(cat "$run/block")" == block:new ]]
[[ "$(cat "$CALLS")" == "run -c /work --label my review --focus=false --keep-open --json -- $run/launch" ]]
"$run/launch"
[[ "$(sed -n 1,3p "$ARGS")" == $'--model\nopus\n--settings' ]]
[[ "$(sed -n 4p "$ARGS" | jq -r '.permissions.allow[1]')" == "Edit(/$run/**)" ]]
[[ "$(sed -n 5p "$ARGS")" == -- ]]
[[ "$(sed -n 6p "$ARGS")" == "$(cat "$run/kickoff.txt")" ]]
grep -q "$run/report.md" "$run/kickoff.txt"

# spawn reads the brief from stdin and can split the caller's pane.
: >"$CALLS"
codex_run="$(printf 'Find the bug.\n' | "$delegate" spawn --agent codex --split right -- -m some-model)"
[[ "$(cat "$CALLS")" == "split -b block:self --split=right -c $PWD --label codex --focus=false --keep-open --json -- $codex_run/launch" ]]
"$codex_run/launch"
[[ "$(sed -n 1,5p "$ARGS")" == "--no-daemon"$'\n'"--add-dir"$'\n'"$codex_run"$'\n'"-m"$'\n'"some-model" ]]

fails env -u REX_BLOCK "$delegate" spawn --agent claude "$test_dir/brief.md"
fails "$delegate" spawn --agent no-such-agent "$test_dir/brief.md"
fails "$delegate" spawn --agent claude /dev/null

# wait separates a working agent, a finished one, and one that ended without a report.
printf '{"last_exit":null}\n' >"$PROCESS"
status=0
output="$("$delegate" wait --for 0 "$run" "$codex_run")" || status=$?
[[ "$status" == 2 && "$output" == "running $run"$'\n'"running $codex_run" ]]
printf 'Looks good.\n' >"$run/report.md"
printf '{"last_exit":{"code":1}}\n' >"$PROCESS"
status=0
output="$("$delegate" wait "$run" "$codex_run")" || status=$?
[[ "$status" == 1 && "$output" == "done $run/report.md"$'\n'"exited $codex_run" ]]
[[ "$("$delegate" wait "$run")" == "done $run/report.md" ]]
fails "$delegate" wait "$test_dir"

# send keeps the earlier report and asks for a new one.
: >"$CALLS"
printf 'Check the tests too.\n' | "$delegate" send "$run"
[[ "$(cat "$run/message-1.md")" == 'Check the tests too.' ]]
[[ "$(cat "$run/report-1.md")" == 'Looks good.' && ! -e "$run/report.md" ]]
[[ "$(cat "$CALLS")" == "send -b block:new Read $run/message-1.md and do what it asks. Then write your full report to $run/report.md."$'\n'"send-key -b block:new enter" ]]
printf 'rex-delegate checks passed\n'
