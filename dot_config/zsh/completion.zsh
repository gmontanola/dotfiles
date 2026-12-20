# Prepend user/plugin completions ahead of system and OrbStack paths so
# generated files (e.g. _kubectl) aren't shadowed.
typeset -U fpath FPATH
typeset -a _extra_fpath=()
for _dir in "$ZDOTDIR/completions" "${_plugins[zsh-completions]}/src" \
            "$HOME/.granted/zsh_autocomplete/"{granted,assume}; do
  [[ -d $_dir ]] && _extra_fpath+=("$_dir")
done
fpath=("${_extra_fpath[@]}" "${fpath[@]}")
unset _dir _extra_fpath

autoload -Uz compinit
ZSH_COMPDUMP="$ZDOTDIR/.zcompdump-$ZSH_VERSION"

# Skip the directory scan for 24 hours after a successful check. An unchanged
# completion count lets compinit reuse the old dump without updating its mtime.
_zsh_dump_fresh() {
  setopt localoptions extendedglob
  [[ -s $1 && -n $1(#qN.mh-24) ]]
}
if _zsh_dump_fresh "$ZSH_COMPDUMP"; then
  compinit -C -d "$ZSH_COMPDUMP"
elif compinit -i -d "$ZSH_COMPDUMP" && [[ -s $ZSH_COMPDUMP ]]; then
  touch -c "$ZSH_COMPDUMP"
fi
unfunction _zsh_dump_fresh

# Publish compiled code atomically when multiple terminals start together.
if [[ -s $ZSH_COMPDUMP && ( ! -s $ZSH_COMPDUMP.zwc || $ZSH_COMPDUMP -nt $ZSH_COMPDUMP.zwc ) ]]; then
  if zcompile -R -- "$ZSH_COMPDUMP.$$.zwc" "$ZSH_COMPDUMP"; then
    command mv -f "$ZSH_COMPDUMP.$$.zwc" "$ZSH_COMPDUMP.zwc"
  fi
fi

# aws_completer uses bash completion; mise is already activated before this file.
if (( $+commands[aws_completer] )); then
  autoload -Uz bashcompinit && bashcompinit
  complete -C aws_completer aws
fi

# Disable zsh's built-in menu so fzf-tab captures unambiguous prefixes cleanly.
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
