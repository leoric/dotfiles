# Keybindings
# NOTE that alt is expected to act like Esc-key (setting in iTerm2)
bindkey -e # global emacs mode
bindkey '^[[Z'  reverse-menu-complete       # shift + TAB
bindkey '^[[3~' delete-char                 # DELETE
bindkey '^U'    backward-kill-line          # ctrl + U  delete to beginning of line
bindkey '^[^['  toggle-sudo                 # double-ESC  sudo previous command

## Word navigation
bindkey '\eb' backward-word                 # alt + B
bindkey '\ef' forward-word                  # alt + F
bindkey '^[[1;3D' backward-word             # alt + ←
bindkey '^[[1;3C' forward-word              # alt + →
#bindkey "^[[1;5D" backward-word             # ctrl + ← ## use alt/opt + ←
#bindkey "^[[1;5C" forward-word              # ctrl + → ## use alt/opt + →

## Word deletion
bindkey '\e^?' backward-kill-word           # alt + BACKSPACE
bindkey '^[[3;3~' kill-word                 # alt + DELETE
bindkey '\ed' kill-word                     # alt + D, emacs-style

## Home / End
bindkey '^[[H'  beginning-of-line           # HOME
bindkey '^[OH'  beginning-of-line           # HOME application mode
bindkey "^[a"   beginning-of-line           # alt + A
bindkey "^[^A"   beginning-of-line          # ctrl + alt + A

bindkey '^[[F'  end-of-line                 # END
bindkey '^[OF'  end-of-line                 # END application mode
bindkey "^[e"   end-of-line                 # alt + E
bindkey "^[^E"   end-of-line                # ctrl + alt + E

## History navigation (history-substring-search-* matches anywhere, not just line start)
bindkey "^[[A" history-substring-search-up       # ↑
bindkey '^[OA' history-substring-search-up       # ↑ application mode
bindkey "^[[B" history-substring-search-down     # ↓
bindkey '^[OB' history-substring-search-down     # ↓ application mode

## not very useful
bindkey '\e<' beginning-of-buffer-or-history     # alt + <
bindkey '^[[1;3A' beginning-of-buffer-or-history # alt + ↑
bindkey '\e>' end-of-buffer-or-history           # alt + >
bindkey '^[[1;3B' end-of-buffer-or-history       # alt + ↓

## Accept autosuggestion word-by-word on Right Arrow (breaks on spaces and /)
autosuggest-partial-accept-or-forward-char() {
  if [[ -n $POSTDISPLAY && $CURSOR -eq ${#BUFFER} ]]; then
    # Temporarily keep . _ - as word characters so it stops only at spaces and /
    local WORDCHARS='._-'
    zle forward-word
  else
    zle forward-char
  fi
}
zle -N autosuggest-partial-accept-or-forward-char
ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(autosuggest-partial-accept-or-forward-char)

bindkey '^[[C' autosuggest-partial-accept-or-forward-char   # → normal mode
bindkey '^[OC' autosuggest-partial-accept-or-forward-char   # → application mode

## Clear screen, keep buffer
clear-keep-buffer() {
    zle clear-screen
}
zle -N clear-keep-buffer
bindkey '^Xl' clear-keep-buffer

## Copy current command to clipboard
copy-command() {
    echo -n $BUFFER | pbcopy # or xclip
    zle -M "Copied to clipboard"
}
zle -N copy-command
bindkey '^Xc' copy-command

# Wdit current command in editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Expand aliases when pressing Space
typeset -g _GLOBALIAS_EXPANDED=0

globalias() {
    if [[ $LBUFFER =~ '(^|[[:space:]])[A-Za-z0-9_-]+$' ]]; then
        local prev="$LBUFFER"
        while true; do
            local before="$LBUFFER"
            zle _expand_alias
            [[ "$LBUFFER" == "$before" ]] && break
        done
        # Mark that an alias was expanded during this prompt
        [[ "$LBUFFER" != "$prev" ]] && _GLOBALIAS_EXPANDED=1
    fi
    zle magic-space
}
zle -N globalias
bindkey ' ' globalias

## Wrap alias-tips' preexec hook to respect the flag
if (( $+functions[_alias_tips__preexec] )); then
    functions[_alias_tips__preexec_orig]=$functions[_alias_tips__preexec]

    _alias_tips__preexec() {
        (( _GLOBALIAS_EXPANDED )) && return 0
        _alias_tips__preexec_orig "$@"
    }
fi

## Reset the flag before the next prompt (even on empty Enter or Ctrl+C)
autoload -Uz add-zsh-hook
_reset_globalias_flag() {
    _GLOBALIAS_EXPANDED=0
}
add-zsh-hook precmd _reset_globalias_flag
