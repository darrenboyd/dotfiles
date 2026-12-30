# Completion for the df- commands in ~/bin; `df-<Tab><Tab>` lists them.
_df_mise_run() {
  [ "$COMP_CWORD" -ge 1 ] || return
  local cur prev words cword
  # Task names contain colons, which bash would otherwise split on.
  _get_comp_words_by_ref -n : cur words cword
  [ "$cword" -eq 1 ] || return
  COMPREPLY=($(compgen -W "$(mise -C ~/code/dotfiles tasks ls --name-only --no-global 2>/dev/null)" -- "$cur"))
  __ltrim_colon_completions "$cur"
}
complete -F _df_mise_run df-mise-run
complete -W "add apply diff status" df-mise-dot
