# Carga modular de configuración Zsh
# Este fichero se debe sourcear desde ~/.zshrc

# PATH unificado y sin duplicados
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/go/bin"
  $path
)
export PATH

# 🔒 Protección contra shadowing de binarios críticos
for cmd in scope webmap; do
  if whence -w "$cmd" 2>/dev/null | grep -q "function"; then
    unfunction "$cmd" 2>/dev/null || true
  fi
done

# Homebrew (Apple Silicon / Intel) — sin subshells por arranque
BREW_PREFIX=""
if [[ -d /opt/homebrew ]]; then
  BREW_PREFIX=/opt/homebrew
elif [[ -x /usr/local/bin/brew ]]; then
  BREW_PREFIX=/usr/local
fi
if [[ -n "$BREW_PREFIX" ]]; then
  export HOMEBREW_PREFIX="$BREW_PREFIX"
  export PATH="$BREW_PREFIX/bin:$BREW_PREFIX/sbin:$PATH"
  export MANPATH="$BREW_PREFIX/share/man:${MANPATH:-}"
  export INFOPATH="$BREW_PREFIX/share/info:${INFOPATH:-}"
fi

# Completion
autoload -Uz compinit
mkdir -p "$HOME/.cache/zsh"
if [[ -n "$BREW_PREFIX" && -d "$BREW_PREFIX/share/zsh/site-functions" ]]; then
  fpath=("$BREW_PREFIX/share/zsh/site-functions" $fpath)
fi
[[ -d /usr/local/share/zsh/site-functions ]] && fpath=(/usr/local/share/zsh/site-functions $fpath)
[[ -d /usr/share/zsh/site-functions ]] && fpath=(/usr/share/zsh/site-functions $fpath)
zcompdump="$HOME/.cache/zsh/zcompdump"
if [[ ! -s "$zcompdump" || ! "${zcompdump}.zwc" -nt "$zcompdump" ]]; then
  compinit -d "$zcompdump" && zcompile "$zcompdump"
else
  compinit -C -d "$zcompdump"
fi

# Historial sensato
# HISTFILE en .cache para mantener home limpio junto al zcompdump
HISTFILE="$HOME/.cache/zsh/history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS APPEND_HISTORY \
       HIST_VERIFY SHARE_HISTORY HIST_EXPIRE_DUPS_FIRST

# Opciones de calidad de vida
setopt AUTO_CD NO_BEEP
unsetopt CORRECT

# FZF
if command -v fzf >/dev/null 2>&1; then
  [[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh
  [[ -f /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
  [[ -f /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
  [[ -n "$BREW_PREFIX" && -f "$BREW_PREFIX/opt/fzf/shell/key-bindings.zsh" ]] && source "$BREW_PREFIX/opt/fzf/shell/key-bindings.zsh"
  [[ -n "$BREW_PREFIX" && -f "$BREW_PREFIX/opt/fzf/shell/completion.zsh" ]] && source "$BREW_PREFIX/opt/fzf/shell/completion.zsh"
  export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border=rounded \
    --color=bg+:#2a1842,bg:-1,spinner:#00e5ff,hl:#ff2bd6 \
    --color=fg:#d8c4f0,header:#ff7ae6,info:#a48bc2,pointer:#ff2bd6 \
    --color=marker:#00e5ff,fg+:#ffffff,prompt:#ff2bd6,hl+:#00e5ff,border:#5a3d85"
fi

# Tema de la terminal (`theme`): carga colores de fzf, icono y config de
# starship/fastfetch del tema elegido. Debe ir antes de `starship init`.
[[ -f "$HOME/.config/zsh/theme.zsh" ]] && source "$HOME/.config/zsh/theme.zsh"

# Caché de los `<tool> init zsh`: evita lanzar un proceso por herramienta en
# cada terminal. Se regenera solo si el binario es más nuevo (brew upgrade).
# Forzar: rm ~/.cache/zsh/init-*.zsh
_cached_init() {
  local tool="$1"; shift
  local bin cache="$HOME/.cache/zsh/init-${tool}.zsh"
  bin="$(command -v "$tool")" || return 0
  if [[ ! -s "$cache" || "$cache" -ot "$bin" ]]; then
    # tmp + mv: otra shell abierta a la vez nunca lee un fichero a medias
    "$@" >| "$cache.$$" 2>/dev/null && mv -f "$cache.$$" "$cache" \
      || { rm -f "$cache.$$"; return 0; }
  fi
  source "$cache"
}

# Autosuggestions primero
for _plugin in \
  "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh
do
  [[ -f "$_plugin" ]] && source "$_plugin"
done
unset _plugin

# Prompt
if command -v starship >/dev/null 2>&1; then
  export STARSHIP_LOG=error
  _cached_init starship starship init zsh
fi

[[ -f "$HOME/.config/zsh/aliases-builtin.zsh" ]] && source "$HOME/.config/zsh/aliases-builtin.zsh"

# zoxide — navegación inteligente de directorios
_cached_init zoxide zoxide init zsh

# atuin — historial avanzado con búsqueda semántica
_cached_init atuin atuin init zsh

# Completions dinámicas — añadir entradas en el array para extender
# Formato: "herramienta:comando que genera la completion zsh"
_TOOL_COMPLETIONS=(
  "gh:gh completion -s zsh"
  "docker:docker completion zsh"
  "kubectl:kubectl completion zsh"
  "helm:helm completion zsh"
  "terraform:terraform -install-autocomplete 2>/dev/null; terraform completion zsh"
)
_load_tool_completion() {
  local tool="$1" gencmd="$2"
  local cache="$HOME/.cache/zsh/_${tool}"
  command -v "$tool" >/dev/null 2>&1 || return 0
  if [[ ! -f "$cache" || "$cache" -ot "$(command -v "$tool")" ]]; then
    eval "$gencmd" >| "$cache.$$" 2>/dev/null && mv -f "$cache.$$" "$cache" \
      || rm -f "$cache.$$"
  fi
  [[ -f "$cache" ]] && source "$cache"
}
for _entry in "${_TOOL_COMPLETIONS[@]}"; do
  _load_tool_completion "${_entry%%:*}" "${_entry#*:}"
done
unset _entry _TOOL_COMPLETIONS

# Aliases generales de productividad
[[ -f "$HOME/.config/zsh/aliases-general.zsh" ]] && source "$HOME/.config/zsh/aliases-general.zsh"

# Local overrides (no se versiona)
[[ -f "$HOME/.config/zsh/local.zsh" ]] && source "$HOME/.config/zsh/local.zsh"

# Fastfetch: `ff` lo muestra cuando quieras (con los colores del tema)
ff() {
  if [[ -n "${THEME_FASTFETCH_CONFIG:-}" && -f "$THEME_FASTFETCH_CONFIG" ]]; then
    fastfetch -c "$THEME_FASTFETCH_CONFIG" "$@"
  else
    fastfetch "$@"
  fi
}
# Solo sale solo en la primera terminal del día: no en cada pestaña, split,
# panel de tmux ni en el terminal de Neovim.
_ff_stamp="$HOME/.cache/zsh/fastfetch-day"
if [[ -o interactive && -z "${TMUX:-}" && -z "${NVIM:-}" ]] \
   && command -v fastfetch >/dev/null 2>&1 \
   && [[ "$(<"$_ff_stamp" 2>/dev/null)" != "$(date +%F)" ]]; then
  date +%F >| "$_ff_stamp"
  ff
fi
unset _ff_stamp

# zsh-syntax-highlighting al final para evitar interferencias con widgets/completions
for _plugin in \
  "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
  [[ -f "$_plugin" ]] && source "$_plugin"
done
unset _plugin
