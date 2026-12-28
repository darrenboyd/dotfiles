# Exported so a nested shell that skips .bashrc doesn't cut the file to bash's default of 500.
export HISTSIZE=5000
export HISTFILESIZE=5000
export HISTCONTROL=ignoreboth:ignoredups:erasedups
shopt -s histappend
shopt -s cmdhist
shopt -s cdspell

# Save each command as it's run. Not exported: other hooks here call functions that
# child shells don't have.
export -n PROMPT_COMMAND
case ";$PROMPT_COMMAND;" in
  *";history -a;"*) ;;
  *) PROMPT_COMMAND="history -a;$PROMPT_COMMAND" ;;
esac
