# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Darren's dotfiles and machine bootstrap, managed entirely by **mise** (`mise dot` for dotfiles,
`mise bootstrap` for apt sources/packages, `mise run` for tasks). There is no build or test suite;
the checks below are the regression gate.

## Commands

Run mise against this repo with `-C ~/code/dotfiles`, or with the `df-` commands in `bin/`:

```bash
df-mise-dot status                 # mise -C ~/code/dotfiles dot status: what's declared/applied
df-mise-dot apply                  # (re)create links and copies
df-mise-run dot:check              # shell regression check (startup, PATH, links, push.default)
df-mise-run doctor                 # drift: undecided ~/.config entries, stray scripts, secrets; runs dot:check too
bash mise-tasks/dot/check          # same check without mise
df-mise-run claude:install         # install the Claude Code CLI if missing; it updates itself
df-mise-run herdr:install          # install Herdr (herdr-app and hc) if missing; the app updates both
df-mise-run kitty:install          # install kitty and its launcher; add --update for the latest
df-mise-run fonts:install          # install the Nerd Font kitty uses (pinned version and checksum)
df-mise-run slack:install          # install or update Slack, on demand only (not in bootstrap); needs sudo
df-mise-run spotify:install        # install or update Spotify, on demand only (not in bootstrap); needs sudo
DOT_CHECK_PROFILE=container df-mise-run dot:check   # skip machine-specific checks (Postgres env)
mise -C ~/code/dotfiles x -- gitleaks dir <path> --redact   # secret scan a path
df-changes                         # read-only: what needs saving, applying, committing or pushing
df-save                            # copy files edited on this machine into the repo, unstaged; shows the diff
df-outdated                        # what can be updated on this machine, and pinned versions that are behind
df-update-all                      # update everything that is not pinned; needs sudo
df-mise-help                       # how mise tracks versions, and the commands to change them
```

`dot:check` and `doctor` are read-only and exit 1 on any failure. Run `df-mise-run dot:check` after
changing anything under `home/` (shell startup) and `df-mise-run doctor` after adding or moving a config.

## Git

- Commit and push straight to `main` (`git push origin HEAD:refs/heads/main`); no branches or PRs.

## What belongs here

How Darren likes to work, on any development machine. The test: would it belong on a laptop from
an employer?

- **No:** hardware-specific setup, games, home network settings, and personal machines' names or
  extras. Those are managed outside this repo.
- This repo is public and comes first on a new machine, so it can't depend on another repo.
- Something wanted on some machines but not all can be an on-demand install, like
  `df-mise-run slack:install`.
- Settings for one machine go in the untracked `*.local` files.

## Several machines

Each machine has its own checkout at `~/code/dotfiles`; git is the only sync between them.

- `df-mise-dot`, `df-mise-run` and `mise bootstrap` only affect the machine they run on, so passing checks
  here say nothing about the others. Check which one you're on with `hostname -s`.
- **Start:** `git pull --ff-only`, then `df-mise-dot status`. Before `df-mise-dot apply`, pull back any edits made
  directly to copy-mode files (`df-changes` lists them, `df-save` saves them).
- **Finish:** run the checks, then commit and push. On each other machine: pull, `df-mise-dot apply`, and
  run the checks again. Pulled edits to symlinked files are live immediately; copy-mode files and
  new `[dotfiles]` entries need the `df-mise-dot apply`.
- **Over `ssh`:** use a login shell, which puts the `df-` commands on PATH:
  `ssh <host> 'bash -lc "df-mise-run doctor"'`. Inspect freely,
  but ask before changing anything on another machine.
- Leave steps that need a `sudo` password to Darren.
- **Sessions and auto memory stay on one machine.** Record lasting decisions in this file or
  `docs/`.

## How it fits together

- **`mise.toml` is the single source of truth.** `[dotfiles]` maps each target in `~` to a source
  in this repo. Default mode is a symlink; `mode = "copy"` is used where a tool
  rewrites its own file (`config/gh/config.yml`, `config/mise/config.toml`, and the
  default-terminal files `config/cosmic/system_actions` and `config/xdg-terminals.list`). For
  copy-mode files, edits on the machine must be pulled back with `df-save`, and edits in the repo need
  `df-mise-dot apply`.
- **`df-changes` and `df-save`** also cover the folders listed in the optional, untracked
  `~/.config/dotfiles/repos.local`. They compare a changed copy with the repo's git history to tell
  which side is newer, because git sets file times when it pulls. `mise dot add --changed` doesn't
  check, and would save an out-of-date copy over a pulled edit.
- **Never use plain `mise dot add`**: it writes to the global config and `~/.dotfiles`. Always
  `df-mise-dot add --local --source config/<app> ~/.config/<app>`.
- **`df-mise-dot add` re-sorts `[dotfiles]` alphabetically.** Keep the table sorted and only put comments
  directly above the entry they describe (no group headers).
- **Repo layout:** `home/` → files in `~`, `config/` → `~/.config/*`,
  `bin/` → `~/bin` (the whole directory is one link; every script needs a shebang and `+x`,
  which doctor enforces).
- **`df-` commands** manage this repo and the machine (`df-<Tab><Tab>` lists them); give new ones that
  prefix. When something is installed outside apt, Flatpak and mise, add it to `df-outdated` and
  `df-update-all`.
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
