# Homebrew exports FPATH. Preserve search order across nested shells.
typeset -U fpath FPATH
for _dir in "$ZDOTDIR/completions" "${_plugins[zsh-completions]}/src" \
            "$HOME/.granted/zsh_autocomplete/"{granted,assume}; do
  [[ -d $_dir ]] && fpath+=("$_dir")
done
unset _dir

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

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
