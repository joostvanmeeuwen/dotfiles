# PATH must be set before the herdr/tmux autostart below (herdr lives in ~/.local/bin on Linux)
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

eval "$(starship init zsh)"

# Completions: locally generated (~/.zfunc) plus Homebrew on Apple Silicon.
# Non-existent entries are ignored, so this is safe on every machine.
fpath=(~/.zfunc /opt/homebrew/share/zsh/site-functions $fpath)

# Full compinit at most once per 24h, otherwise trust the cached dump.
# (#q...) glob qualifiers only work with EXTENDED_GLOB enabled.
autoload -Uz compinit
() {
  setopt LOCAL_OPTIONS EXTENDED_GLOB
  if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
    compinit
  else
    compinit -C
  fi
}

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000

setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

setopt AUTO_CD

WORDCHARS='*?_[]~=&;!#$%^(){}<>'

bindkey "^[[1;5D" backward-word   # Ctrl+Left
bindkey "^[[1;5C" forward-word    # Ctrl+Right
bindkey "^[[1;3D" backward-word   # Alt+Left
bindkey "^[[1;3C" forward-word    # Alt+Right
bindkey '\e[3;5~' kill-word       # Ctrl+Delete
bindkey '\e[3;3~' kill-word       # Alt+Delete

# Home/End: bind terminfo plus all common variants, since multiplexers such as
# herdr send different sequences than terminfo advertises
[[ -n "${terminfo[khome]}" ]] && bindkey -- "${terminfo[khome]}" beginning-of-line
bindkey -- '\e[H' beginning-of-line
bindkey -- '\eOH' beginning-of-line
bindkey -- '\e[1~' beginning-of-line
bindkey -- '\e[7~' beginning-of-line

[[ -n "${terminfo[kend]}" ]] && bindkey -- "${terminfo[kend]}" end-of-line
bindkey -- '\e[F' end-of-line
bindkey -- '\eOF' end-of-line
bindkey -- '\e[4~' end-of-line
bindkey -- '\e[8~' end-of-line

# Delete
if [[ -n "${terminfo[kdch1]}" ]]; then
  bindkey -- "${terminfo[kdch1]}" delete-char
else
  bindkey -- '\e[3~' delete-char
fi

if [ -f ~/.aliases ]; then
    . ~/.aliases
fi

if [[ -o interactive ]] && [[ -z "$HERDR_ENV" && -z "$TMUX" ]]; then
    if [[ -z "$TERMINAL_EMULATOR" && -z "$INTELLIJ_ENVIRONMENT_READER" ]] \
        && [[ "$TERM_PROGRAM" != "vscode" && "$TERM_PROGRAM" != "zed" ]]; then
        if command -v herdr &> /dev/null; then
            herdr
        elif command -v tmux &> /dev/null; then
            tmux attach || tmux new-session -s main
        fi
    fi
fi

# nvm is lazy-loaded (sourcing it costs ~150ms per shell). The newest installed
# node is put on PATH directly; `nvm` itself loads on first use.
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  _nvm_node_bin=($NVM_DIR/versions/node/*(N-/om[1]))
  [[ -n "$_nvm_node_bin" ]] && path=("$_nvm_node_bin/bin" $path)
  unset _nvm_node_bin
  nvm() {
    unfunction nvm
    . "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
    nvm "$@"
  }
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# Use fd for fzf file search (faster, respects .gitignore); fall back to fzf's default
command -v fd &>/dev/null && export FZF_DEFAULT_COMMAND='fd --type f'

source <(fzf --zsh)

eval "$(zoxide init zsh)"


if [[ "$(uname)" == "Darwin" ]]; then
    BITWARDEN_SSH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
else
    BITWARDEN_SSH_SOCK="$HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock"
fi
if [ -S "$BITWARDEN_SSH_SOCK" ]; then
    export SSH_AUTH_SOCK="$BITWARDEN_SSH_SOCK"
fi

# LM Studio CLI (lms), only where it is installed
if [ -d "$HOME/.lmstudio/bin" ]; then
    export PATH="$PATH:$HOME/.lmstudio/bin"
fi

# Must be sourced last so it sees all widgets defined above.
[ -f ~/.zsh/.zsh-autosuggestions/zsh-autosuggestions.zsh ] && source ~/.zsh/.zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f ~/.zsh/.zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source ~/.zsh/.zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
