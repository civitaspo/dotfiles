# AGENTS.md

Guidance for AI coding agents working in this repository.

## What this repository is

civitaspo's macOS configuration. Responsibilities are split across three tools:

- **nix-darwin** (`nix/darwin.nix`) -- macOS system settings and base CLI packages.
- **Homebrew** (`Brewfile`) -- GUI apps (casks only; no formulae). Not on `$PATH`; only `mise run brew` and friends invoke it (via `/opt/homebrew/bin/brew`).
- **mise** (`config/mise/config.toml`, `mise.toml`, `mise-tasks/`) -- dotfile links, CLI binaries, language runtimes, App Store apps (`mas:` entries in `mise.toml`'s `[bootstrap.packages]`), and repository task orchestration. Run named `mise bootstrap` parts such as `mise bootstrap packages apply`; bare `mise bootstrap` also runs `[tasks.bootstrap]`.

Dotfiles are plain files under `config/` (-> `~/.config`) and `home/`
(-> `$HOME`); mise symlinks them. `bootstrap.sh` installs a pinned
mise; `mise run bootstrap` installs Nix and Homebrew.

## Conventions

- Always end files with a trailing newline.
- Code, comments, commit messages and pull requests are written in English.
- Use semantic commit messages (`feat(scope): ...`, `fix(scope): ...`).
- After editing any `*.nix` file, run `mise run check` (`nix flake check`).
- Prefer mise for binaries; do not add packages to Nix or commit binaries.
  Do not add Homebrew formulae.
- Install CLI binaries through mise's aqua backend (`aqua:owner/repo`). Use
  `github:`, `ubi:`, `npm:`, `cargo:`, or `http:` only when aqua-registry has
  no usable package. Do not compile from source or add build dependencies
  when a prebuilt exists.
- Keep `mise.toml` declarative; use a file task for defensive shell logic
  (e.g. `brew:tap`).

## Git workflow

- Complete repository changes by committing, pushing a feature branch,
  opening a non-draft pull request, waiting for required checks, and merging
  it. Do not stop after local edits or activation unless the user explicitly
  asks to leave the change unmerged.
- Before creating a feature branch or worktree, run `git fetch origin main`.
- Base new feature branches and worktrees on `origin/main`, not a stale local
  `main`.
- After creating or entering a feature worktree, confirm it is based on the
  latest `origin/main`; if the worktree is clean and `origin/main` moved,
  rebase onto it before editing.
- Before opening a pull request, fetch `origin main` again and rebase the
  feature branch onto the latest `origin/main` when the worktree is clean.
- Never discard or overwrite user changes while updating from `main`; if the
  worktree is dirty, stop and ask how to proceed.

## Boundaries

This is a **public** repository. Never commit anything tied to an employer or
other private context. Such configuration belongs in the private repository
`civitaspo/dotfiles-private`, which supplies `~/.aws/config`,
`~/.ssh/config.d/`, `~/.snowsql/config`, and every directory under private
`config/` into `~/.config/` (for example `~/.config/deck/` and
`~/.config/herdr-linear-agent/`). Public skills live under `skills/` in this
repository: OSS setup, `rex-delegate` (one coding agent starts another in a
Rex pane and reads its report), `civitaspo-mode` (civitaspo's working style on
top of pstack, with pstack's Cursor terms translated for Claude Code and
Codex), and the SOLID principles as `principle-*`. `civitaspo-mode` finds
every installed `principle-*` skill by its `description` line, so a new
principle needs no index entry. Keep that line on one line and start it with
when the principle applies. Personal skills
live in the private repository under `skills/`. `mise run skills` installs both repositories and the official skill
repositories with the `skills` CLI into `~/.agents/skills/` and each agent's
skill directory.
The on-demand Snowflake catalog comes from the mise-managed CoCo CLI
installation (public `config/mise/config.toml`). The private Snowflake router
resolves its `bundled_skills/` directory and reads the adjacent
`HOST_ADAPTATION.md` first. Keep organization-specific tool names out of
public configuration, tests, documentation, and PR text. `mise run check:private`
runs the private `scripts/check-skill-links.py`, which requires relative skill
links to resolve both in the private tree and when each skill is installed as
a sibling.

Claude Code 2.1.277 and later loads this `AGENTS.md` when no `CLAUDE.md`
exists in the same directory. Do not add a `CLAUDE.md` shim.
