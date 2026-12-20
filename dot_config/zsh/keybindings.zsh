# zsh-vi-mode's default (NEX) readkey engine uses ZVM_KEYTIMEOUT /
# ZVM_ESCAPE_KEYTIMEOUT; this is only a fallback when zvm isn't loaded.
# Keep >=15 (150ms) so multi-key sequences like ^X^E still work.
KEYTIMEOUT=15
autoload -Uz edit-command-line
zle -N edit-command-line

# zsh-vi-mode lazy-loads bindkeys; register custom binds in this hook so they survive
function zvm_after_init() {
  # Word movement: Option+Arrow (Ghostty unbinds alt+left/right), Esc+b/f,
  # Ctrl+Arrow, and Shift+Arrow.
  bindkey -M viins "^[[1;3C" forward-word
  bindkey -M viins "^[[1;3D" backward-word
  bindkey -M viins "^[f" forward-word
  bindkey -M viins "^[b" backward-word
  bindkey -M viins "^[[1;5C" forward-word
  bindkey -M viins "^[[1;5D" backward-word
  bindkey -M viins "^[[1;2C" forward-word
  bindkey -M viins "^[[1;2D" backward-word
  bindkey -M viins '^?' backward-delete-char
  bindkey -M viins '^H' backward-delete-char
  bindkey -M viins '^W' backward-kill-word
  bindkey -M viins '^U' backward-kill-line
  bindkey -M viins '^A' beginning-of-line
  bindkey -M viins '^E' end-of-line
  bindkey -M viins '^X^E' edit-command-line
  bindkey -M vicmd '^X^E' edit-command-line
  # Shift+Enter -> literal newline. Ghostty sends \n (^J) for it via
  # `keybind = shift+enter=text:\n`; Enter itself is ^M and still accept-line.
  bindkey -M viins '^J' self-insert-unmeta
  if command -v atuin &>/dev/null; then
    eval "$(atuin init zsh)"
    # atuin also grabs vicmd 'k'. Up-arrow already covers history search, so
    # hand k back to vi line movement — keeps it symmetric with j.
    bindkey -M vicmd 'k' up-line-or-history
  fi
}
