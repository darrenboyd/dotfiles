alias reload='source ~/.bash_profile && echo "Reloaded ~/.bash_profile"'

alias l='ls -lh'
alias ll='ls -lha'
alias lrt='ls -lhrt'
alias la='ls -A'

# Notify when a long command finishes: sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

alias ..='cd ..'
alias cd..='cd ..'

alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'

alias du='du -hc'
alias more='less'

function nv() { kitty --detach nvim "$@"; }
#alias nvp='nohup alacritty --title "NVIM ${PWD##*/}" --command nvim --listen ./.nvim-server . 0</dev/null 1>/dev/null 2>/dev/null &'
alias nvp='kitty --detach --title "NVIM ${PWD##*/}" nvim --listen ./.nvim-server .'
function nvo() { nvim --server ./.nvim-server --remote "$@"; }

alias lc='wc -l'

alias json-pretty='python -m json.tool'

export CLICOLOR=1
export LSCOLORS=gxgxcxdxbxegedabagacad

if [ -e /usr/bin/xdg-open ]; then
  # setsid -f puts the opened app in its own session, detached from this
  # terminal (stdin included), so it doesn't hold the shell open on exit.
  function o() {
    local arg
    for arg in "${@:-.}"; do
      setsid -f xdg-open "$arg" </dev/null >/dev/null 2>&1
    done
  }
else
  alias o='open'
fi

alias treefilter='tree --matchdirs --prune -P $*'
