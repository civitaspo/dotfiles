# Homebrew bundle: GUI applications and local casks.
#
# This file is the source of truth. Apply it with `mise run brew` (installs,
# upgrades, and uninstalls packages not listed here) and capture drift with
# `mise run import:brew` (VS Code extensions are intentionally excluded via
# --no-vscode). Local tap casks are pinned after install so brew leaves them
# to in-app updates when available; check stale Casks/ pins with
# `mise run livecheck:casks`. Mozkey updates require a manual upgrade.
# Homebrew is intentionally NOT on $PATH --
# `mise run brew` is the only entry point. Casks only; no formulae.
# CLI binaries come from mise, and base packages plus pinned runtimes
# come from Nix. Cursor CLI is the documented Cask exception below.

# --- Taps -------------------------------------------------------------------
# Clone from this checkout so Brewfile and Casks/ stay in sync.
# `mise run brew` / `mise run update:brew` run `mise run brew:tap` first so
# the installed tap remote matches `__dir__` (required for Homebrew 6 trust).
tap "civitaspo/dotfiles", __dir__, trusted: true

# --- Casks: applications ----------------------------------------------------
cask "1password"
cask "aqua-voice"
cask "azookey"
cask "claude"
cask "cleanshot"
cask "codex-app"
cask "crisp"
cask "cursor"
cask "droppy"
cask "facescreen"
cask "ghostty"
cask "hammerspoon"
cask "herdr-app"
cask "homerow"
cask "civitaspo/dotfiles/kanary"
cask "karabiner-elements"
cask "keyboard-maestro"
cask "linear"
cask "mimestream"
cask "civitaspo/dotfiles/mozkey"
cask "nani"
cask "civitaspo/dotfiles/nospace"
cask "openin"
cask "civitaspo/dotfiles/paco"
cask "qmk-toolbox"
cask "raycast"
cask "civitaspo/dotfiles/reflect-open"
cask "space-rabbit"
cask "spotify"
cask "tabtab"

# --- Casks: CLI exception ---------------------------------------------------
# Prefer mise for CLIs. Cursor has no aqua package; this cask publishes and
# verifies the archive SHA-256 before installation. Expose it via ~/bin/cursor-agent
# so Homebrew itself stays off PATH.
cask "cursor-cli"

# --- Casks: fonts -----------------------------------------------------------
cask "font-hackgen-nerd"
cask "font-monaspice-nerd-font"
cask "font-moralerspace"
cask "font-udev-gothic-nf"

# --- Mac App Store ----------------------------------------------------------
# App Store apps live in mise.toml's [bootstrap.packages]. Do not add `mas`
# entries here: while any exists, --force-cleanup runs `mas uninstall` for
# every App Store app not listed in this file.
