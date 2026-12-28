# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Darren's dotfiles and machine bootstrap, managed entirely by **mise** (`mise dot` for dotfiles,
`mise bootstrap` for apt sources/packages, `mise run` for tasks). There is no build or test suite;
the checks below are the regression gate.

## Commands

Run mise against this repo with `-C ~/code/dotfiles` (aliased in `home/bashrc.d/45-dot.sh`):

```bash
dot status                       # mise -C ~/code/dotfiles dot status: what's declared/applied
dot apply                        # (re)create links and copies
dotrun dot:check                 # shell regression check (startup, PATH, links, push.default)
dotrun doctor                    # drift: undecided ~/.config entries, stray scripts, secrets; runs dot:check too
bash mise-tasks/dot/check        # same check without mise
dotrun kitty:install             # install kitty and its launcher; add --update for the latest
dotrun fonts:install             # install the Nerd Font kitty uses (pinned version and checksum)
dotrun slack:install             # install or update Slack, on demand only (not in bootstrap); needs sudo
DOT_CHECK_PROFILE=container dotrun dot:check   # skip machine-specific checks (Postgres env)
mise -C ~/code/dotfiles x -- gitleaks dir <path> --redact   # secret scan a path
```

`dot:check` and `doctor` are read-only and exit 1 on any failure. Run `dotrun dot:check` after
changing anything under `home/` (shell startup) and `dotrun doctor` after adding or moving a config.

## Git

- Commit and push straight to `main` (`git push origin HEAD:refs/heads/main`); no branches or PRs.

## Two machines

This repo manages two Linux machines, `merry` and `gaffer`, each with its own checkout at
`~/code/dotfiles`; git is the only sync between them.

- **Know which machine you're on** (`hostname -s`). `dot`, `dotrun` and `mise bootstrap` only
  affect the machine they run on, so passing checks here say nothing about the other one.
- **Start:** `git pull --ff-only`, then `dot status`. Before `dot apply`, pull back any edits made
  directly to copy-mode files (`dot add --local --changed`).
- **Finish:** run the checks, then commit and push. On the other machine: pull, `dot apply`, and
  run the checks again. Pulled edits to symlinked files are live immediately; copy-mode files and
  new `[dotfiles]` entries need the `dot apply`.
- **Reaching the other machine:** run commands over `ssh` in a login shell, with the full mise
  command because the aliases are interactive-only:
  `ssh gaffer 'bash -lc "mise -C ~/code/dotfiles run doctor"'` (or `ssh merry` from gaffer).
  Inspect freely, but ask before changing anything there. Leave steps that need a `sudo` password
  to Darren.
- **Differences between the machines** go in `mise.merry.toml` and `mise.gaffer.toml`, which add
  `[dotfiles]` and `[bootstrap.*]` entries on top of `mise.toml`. Put anything both need in
  `mise.toml`. Each machine picks its file with `env = ["<name>"]` in the untracked
  `~/.config/mise/miserc.local.toml`. Private or untracked shell settings go in the `*.local` files.
- **Sessions and auto memory stay on one machine.** Record lasting decisions in this file or
  `docs/`.

## How it fits together

- **`mise.toml` (plus `mise.<machine>.toml`) is the single source of truth.** `[dotfiles]` maps
  each target in `~` to a source in this repo. Default mode is a symlink; `mode = "copy"` is used
  where a tool rewrites its own file (`claude/settings.json`, `config/gh/config.yml`,
  `config/mise/config.toml`, and the default-terminal files `config/cosmic/system_actions` and
  `config/xdg-terminals.list`). For copy-mode files, edits on the machine must be pulled back with
  `dot add --local --changed`, and edits in the repo need `dot apply`.
- **Never use plain `mise dot add`**: it writes to the global config and `~/.dotfiles`. Always
  `dot add --local --source config/<app> ~/.config/<app>`.
- **`dot add` re-sorts `[dotfiles]` alphabetically.** Keep the table sorted and only put comments
  directly above the entry they describe (no group headers).
- **Repo layout:** `home/` → files in `~`, `config/` → `~/.config/*`, `claude/` → `~/.claude/*`,
  `bin/` → `~/bin` (the whole directory is one link; every script needs a shebang and `+x`,
  which doctor enforces). `archive/` holds retired configs and is not deployed.
- **Shell startup order:** `~/.bash_profile` sources `~/.profile.d/*.sh` (env and PATH, every
  login shell; `90-path.sh` runs last so `~/bin` and `~/.local/bin` lead PATH), then
  `~/.profile.local`, then `~/.bashrc`, which returns early for non-interactive shells and then
  sources `~/.bashrc.d/*.sh` and `~/.bashrc.local`. Env/PATH belongs in `profile.d`; aliases,
  functions and prompt in `bashrc.d`. Numeric prefixes set the order. `*.local` files are
  machine-specific and gitignored.
- **mise activation** lives in `profile.d/31-mise-shims.sh` and `bashrc.d/60-mise.sh`. Don't use
  `[bootstrap.mise_shell_activate]`: it refuses because `~/.bash_profile` is a managed symlink.
- **`[bootstrap.*]`** in `mise.toml` declares apt sources (each with a pinned key fingerprint;
  list every `pub` fingerprint in a keyring) and packages. `[tasks.bootstrap]` runs last on every
  `mise bootstrap` and must stay idempotent; it re-trusts the repo and sets
  `core.hooksPath githooks`.
- **Secrets:** `githooks/pre-commit` runs gitleaks on staged changes; `.gitleaks.toml` holds
  reviewed allowlist entries only. `config/gh/hosts.yml` (the gh token) is never tracked.
- **`doctor.ignore`** lists `~/.config` entries deliberately not tracked. Every `~/.config` entry
  must be either declared in `mise.toml` or listed there. An optional, untracked
  `~/.config/dotfiles/doctor.ignore` adds entries that something else on the machine manages.
- **Trust:** mise shims (`ruby`, `node`, …) fail inside this repo until `mise trust` has run.

## Docs

- `docs/mise-notes.md`: probed mise behavior this repo depends on (apply refusing real files,
  `--force` keeping no backup, bootstrap quirks). Re-check after a mise upgrade.
- `docs/designs/dotfiles-modernization.md`: the design and decision history behind this layout.
