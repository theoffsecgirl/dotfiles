#!/usr/bin/env bats
# test/test_zsh.bats — smoke tests para configuración zsh
# Requiere zsh instalado. Ejecutar con: bats test/test_zsh.bats

setup() {
  REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
  TMP_HOME="$(mktemp -d)"
  mkdir -p "$TMP_HOME/.config/zsh"
  cp -r "$REPO_ROOT/config/.config/zsh"/* "$TMP_HOME/.config/zsh/"
  export HOME="$TMP_HOME"
}

teardown() {
  rm -rf "$TMP_HOME"
}

@test "load.zsh se puede sourcear sin errores de sintaxis" {
  run zsh -n "$HOME/.config/zsh/load.zsh"
  [ "$status" -eq 0 ]
}

@test "aliases-builtin.zsh sintaxis válida" {
  run zsh -n "$HOME/.config/zsh/aliases-builtin.zsh"
  [ "$status" -eq 0 ]
}

@test "PLATFORM se define al sourcear aliases-builtin" {
  run zsh -c "
    source '$HOME/.config/zsh/aliases-builtin.zsh'
    [[ -n \"\$PLATFORM\" ]]
  "
  [ "$status" -eq 0 ]
}

# Carga load.zsh en una zsh interactiva con un fastfetch falso que imprime FF
_open_terminal() {
  mkdir -p "$TMP_HOME/bin"
  printf '#!/bin/sh\necho FF\n' > "$TMP_HOME/bin/fastfetch"; chmod +x "$TMP_HOME/bin/fastfetch"
  env -i HOME="$TMP_HOME" ZDOTDIR="$TMP_HOME" TERM=dumb PATH="$TMP_HOME/bin:/usr/bin:/bin" "$@" \
    zsh -i -c "source '$TMP_HOME/.config/zsh/load.zsh'" 2>/dev/null
}

@test "fastfetch sale solo en la primera terminal de la jornada" {
  run _open_terminal; [[ "$output" == *FF* ]]
  run _open_terminal; [[ "$output" != *FF* ]]
}

@test "fastfetch no sale dentro de tmux ni del terminal de Neovim" {
  run _open_terminal TMUX=/tmp/x;  [[ "$output" != *FF* ]]
  run _open_terminal NVIM=/tmp/x;  [[ "$output" != *FF* ]]
}
