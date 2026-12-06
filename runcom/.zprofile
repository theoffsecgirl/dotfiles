# ~/.zprofile (Mac-first)
# Login shell: variables de entorno que deben existir antes de abrir terminal
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less -FRX"

# OrbStack: docker/kubectl y sus completions (no hace nada si no está)
[[ -r "$HOME/.orbstack/shell/init.zsh" ]] && source "$HOME/.orbstack/shell/init.zsh"
