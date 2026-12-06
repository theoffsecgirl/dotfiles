# Ghostty Terminal Config

Config de Ghostty orientada a trabajo en terminal (tmux, Neovim, seguridad ofensiva).

## Instalar

```bash
brew install --cask ghostty
```

## Aplicar config

```bash
cd ~/.dotfiles
make link   # va en el paquete stow "config"
```

## Font (recomendada)

```bash
brew install --cask font-jetbrains-mono-nerd-font
```

Si no tienes Nerd Fonts, cambia en `config`:

```
font-family = "SF Mono"
```

## Keybinds

Son los de Ghostty por defecto en macOS, salvo la quick terminal (ver `config`).

### Básicos
- `Cmd+T` - nueva tab
- `Cmd+W` - cerrar tab/split (sin confirmación: `confirm-close-surface = false`)
- `Cmd+N` - nueva ventana (130×38 celdas)
- `` Ctrl+` `` - quick terminal desplegable, global (pide permiso de Accesibilidad)

### Splits
- `Cmd+D` - split a la derecha
- `Cmd+Shift+D` - split abajo
- `Cmd+[` / `Cmd+]` - split anterior / siguiente

### Clipboard
- `Cmd+C` - copiar (además `copy-on-select = true`)
- `Cmd+V` - pegar

## Theme

Por defecto usa **Neon Fuchsia** (`themes/neon-fuchsia`). Para cambiar de tema usa el comando `theme`
(`theme`, `theme list`, `theme paper-latte`…): genera `current-theme.local` junto a `config`
(está en `.gitignore`) y Ghostty lo carga con `config-file = ?current-theme.local`.

Recargar sin cerrar: `Cmd+Shift+,`

## Personalización

Edita `~/.config/ghostty/config` directamente.

Docs: https://ghostty.org/docs
