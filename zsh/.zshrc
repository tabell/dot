### zsh options

# Keep oodles of command history
# ~/.zshrc
if [[ -z "$ZSH_INCOG" ]]; then
    export HISTFILE="$HOME/.zsh_history"   # required for persistence
    export HISTSIZE=50000                  # in-memory entries
    export SAVEHIST=500000                  # on-disk entries
else
    unset HISTFILE                          # incog subshell: nothing written to disk
    export HISTSIZE=50000
    export SAVEHIST=0
    [[ -r "$HOME/.zsh_history" ]] && fc -R "$HOME/.zsh_history"   # but still recall existing history
fi
setopt APPEND_HISTORY           # append instead of overwrite
setopt INC_APPEND_HISTORY       # write new lines immediately
setopt HIST_IGNORE_DUPS         # skip adjacent dup
setopt HIST_IGNORE_SPACE        # skip cmds starting with space
setopt HIST_REDUCE_BLANKS       # collapse extra whitespace
setopt EXTENDED_HISTORY         # timestamps in file

# Allow tab completion in the middle of a word.
setopt COMPLETE_IN_WORD
setopt extendedglob
unsetopt CASE_GLOB
unsetopt beep


bindkey -e
# End of lines configured by zsh-newuser-install
# The following lines were added by compinstall
#zstyle :compinstall filename '/home/alex/.zshrc'

autoload -Uz compinit
compinit
# End of lines added by compinstall

bindkey ";5C" forward-word
bindkey ";5D" backward-word

# double-tab completion with menu
zstyle ':completion:*' menu select

# cargo cult from archwiki
# # create a zkbd compatible hash;
# to add other keys to this hash, see: man 5 terminfo
typeset -g -A key

key[Home]="${terminfo[khome]}"
key[End]="${terminfo[kend]}"
key[Insert]="${terminfo[kich1]}"
key[Backspace]="${terminfo[kbs]}"
key[Delete]="${terminfo[kdch1]}"
key[Up]="${terminfo[kcuu1]}"
key[Down]="${terminfo[kcud1]}"
key[Left]="${terminfo[kcub1]}"
key[Right]="${terminfo[kcuf1]}"
key[PageUp]="${terminfo[kpp]}"
key[PageDown]="${terminfo[knp]}"
key[Shift-Tab]="${terminfo[kcbt]}"

# setup key accordingly
[[ -n "${key[Home]}"      ]] && bindkey -- "${key[Home]}"      beginning-of-line
[[ -n "${key[End]}"       ]] && bindkey -- "${key[End]}"       end-of-line
[[ -n "${key[Insert]}"    ]] && bindkey -- "${key[Insert]}"    overwrite-mode
[[ -n "${key[Backspace]}" ]] && bindkey -- "${key[Backspace]}" backward-delete-char
[[ -n "${key[Delete]}"    ]] && bindkey -- "${key[Delete]}"    delete-char
[[ -n "${key[Up]}"        ]] && bindkey -- "${key[Up]}"        up-line-or-history
[[ -n "${key[Down]}"      ]] && bindkey -- "${key[Down]}"      down-line-or-history
[[ -n "${key[Left]}"      ]] && bindkey -- "${key[Left]}"      backward-char
[[ -n "${key[Right]}"     ]] && bindkey -- "${key[Right]}"     forward-char
[[ -n "${key[PageUp]}"    ]] && bindkey -- "${key[PageUp]}"    beginning-of-buffer-or-history
[[ -n "${key[PageDown]}"  ]] && bindkey -- "${key[PageDown]}"  end-of-buffer-or-history
[[ -n "${key[Shift-Tab]}" ]] && bindkey -- "${key[Shift-Tab]}" reverse-menu-complete

# Finally, make sure the terminal is in application mode, when zle is
# active. Only then are the values from $terminfo valid.
if (( ${+terminfo[smkx]} && ${+terminfo[rmkx]} )); then
	autoload -Uz add-zle-hook-widget
	function zle_application_mode_start { echoti smkx }
	function zle_application_mode_stop { echoti rmkx }
	add-zle-hook-widget -Uz zle-line-init zle_application_mode_start
	add-zle-hook-widget -Uz zle-line-finish zle_application_mode_stop
fi

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

[[ -n "${key[Up]}"   ]] && bindkey -- "${key[Up]}"   up-line-or-beginning-search
[[ -n "${key[Down]}" ]] && bindkey -- "${key[Down]}" down-line-or-beginning-search

if [[ -z "$ZSH_INCOG" ]]; then
    export PROMPT='%(?.%F{green}√.%F{red}%?) %B%F{240}[%M] %1~%f%b %# '
else
    export PROMPT='%(?.%F{green}√.%F{red}%?) %B%F{240}[%M] %1~%f%b %F{red}%#%f '
fi
function incog() {
     ZSH_INCOG=1 zsh
 }

function rotate_log() {
  local log=${1:-log.txt}
  local base=${log%.*}
  local ext=${log##*.}

  [[ -e "$log" ]] || return 0

  if [[ "$base" == "$ext" ]]; then
    mv -- "$log" "$log.$(date +%Y%m%d-%H%M%S)"
  else
    mv -- "$log" "$base.$(date +%Y%m%d-%H%M%S).$ext"
  fi
}
     
### environment options

alias ls='ls --color=auto -latr'
alias rsync='rsync -Parv'
if [[ $(uname) == Linux ]]; then
    alias open=xdg-open # make linux act like mac
fi

# Set nvim if available, fallback to vim
if command -v nvim >/dev/null 2>&1; then
  export EDITOR=nvim
  alias vim='nvim'
else
  export EDITOR=vim
fi

export PATH=$PATH:$HOME/.local/bin
export PATH=$PATH:$HOME/go/bin
export TERM=xterm-256color

unset DEBUGINFOD_URLS # for gdb
alias rg='rg -i'

export WORDCHARS=${WORDCHARS/\/}
export WORDCHARS=${WORDCHARS/_}

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[[ -f /home/ghost/.dart-cli-completion/zsh-config.zsh ]] && . /home/ghost/.dart-cli-completion/zsh-config.zsh || true
## [/Completion]

export AUTOBAHN_USE_NVX=0

pexec() {
  local c
  c=$(podman inspect --format '{{$n := .Name}}{{printf "%s\t" $n}}{{range .Mounts}}{{printf "%s " .Source}}{{end}}' \
      $(podman ps -q) |
      fzf --prompt='container> ' |
      cut -f1) || return

  [[ -n "$c" ]] && podman exec "$@" -it "$c" bash
}

t() {
  local s

  s=$(
    tmux list-sessions -F '#{session_name}' 2>/dev/null |
      fzf \
        --prompt='tmux> ' \
        --preview='tmux capture-pane -ep -S -100 -t {}' \
        --preview-window='right:70%'
  ) || return

  [[ -n "$s" ]] || return

  if [[ -n "$TMUX" ]]; then
    tmux switch-client -t "$s"
  else
    tmux attach-session -t "$s"
  fi
}
