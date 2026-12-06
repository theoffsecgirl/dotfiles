# ~/.zshrc (gestionado por stow desde theoffsecgirl/dotfiles)
# Toda la configuración real vive en ~/.config/zsh/load.zsh
# Este archivo es mínimo por diseño: lo que añadan instaladores
# (Docker, bun, etc.) va a ~/.config/zsh/local.zsh, no aquí.

setopt INTERACTIVE_COMMENTS

# Carga modular completa (PATH, plugins, aliases, local overrides)
# Homebrew, PATH de Go y ~/.local/bin se gestionan dentro de load.zsh
if [[ -f "$HOME/.config/zsh/load.zsh" ]]; then
  source "$HOME/.config/zsh/load.zsh"
fi

# ── bun (solo si está instalado) ─────────────────────────────────────────────
if [[ -d "$HOME/.bun" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  path=("$BUN_INSTALL/bin" $path)
  [[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"
fi

# ── Firefox profiles (más perfiles en ~/.config/zsh/local.zsh) ────────────────
_FF='/Applications/Firefox Developer Edition.app/Contents/MacOS/firefox'
if [[ -x "$_FF" ]]; then
  alias fflabs="'$_FF' -P Labs -no-remote"
fi
unset _FF
