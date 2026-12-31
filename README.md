Just my current dotfiles... exciting, eh?

How I like to work, on any development machine: shell, editor, git, terminal, and the tools I use
everywhere. Setup for particular machines and their hardware lives elsewhere.

## New machine

```bash
curl https://mise.run | sh
~/.local/bin/mise bootstrap --from https://github.com/darrenboyd/dotfiles.git --from-dir ~/code/dotfiles --force-dotfiles
```

That clones this repo to `~/code/dotfiles`, adds the apt repositories and installs the
packages in `mise.toml`, links the dotfiles, installs the global tools, and runs the
`bootstrap` task. `--force-dotfiles` replaces the distro's stock `~/.bashrc` (a fresh
user always has one). On a machine you've already customized, run it without that flag
and deal with each conflict it lists. Open a new terminal afterwards.

## Day to day

    df-outdated              # what can be updated, and pinned versions that are behind
    df-update-all            # update everything that isn't pinned
    df-changes               # dotfile changes to save, apply, commit or push
    df-save                  # copy files edited on this machine back into the repo
    df-mise-dot status       # what's applied
    df-mise-dot add --local --source config/<app> ~/.config/<app>   # adopt a config
    df-mise-run doctor       # drift: undecided configs, stray scripts, secrets
    df-mise-run dot:check    # shell regression check

`df-mise-dot` and `df-mise-run` are short for `mise -C ~/code/dotfiles dot|run`; `df-<Tab><Tab>`
lists all the `df-` commands. The design and how the repo got this shape:
[docs/designs/dotfiles-modernization.md](docs/designs/dotfiles-modernization.md).
How mise actually behaves here: [docs/mise-notes.md](docs/mise-notes.md).
