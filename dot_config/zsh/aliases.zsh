# eza-backed file listing
if command -v eza &>/dev/null; then
  alias ls='eza -bh --group-directories-first'
  alias ll='ls -l --git --icons=auto'
  alias l='ll -a'
  alias lr='ll -T'
  alias lx='ll -sextension'
  alias lk='ll -ssize'
  alias lt='ll -smodified'
  alias lc='ll -schanged'
fi
function l.() {
  local -a dots=(.*(N))
  if (( $#dots )); then
    ls -d -- "${dots[@]}"
  fi
}

alias mv='mv -i'
alias cp='cp -i'
alias grep='grep --color=auto'
alias ..="cd .."

# Parallel compressors (fall through to standard tools if missing)
command -v pbzip2 &>/dev/null && { alias bzip2='pbzip2'; alias bunzip2='pbzip2 -d'; }
command -v pigz   &>/dev/null && { alias gzip='pigz'; alias gunzip='pigz -d'; }
command -v pixz   &>/dev/null && alias xz='pixz'

alias cdr='cd "$(git root)"'

# Granted needs to update the current interactive shell.
if (( $+commands[assume] )); then
  alias assume='. assume'
fi

# kubectl
if command -v kubectl &>/dev/null; then
  alias k='kubectl'
  compdef k=kubectl
fi
