# Instrucciones globales — Ari (theoffsecgirl)

Profesora de ciberseguridad (Máster CIBER, LinkiaFP) y ethical hacker.
Herramientas propias: webxray, pathraider, corskit. Web: theoffsecgirl.com.
Entorno: macOS, zsh, Neovim, tmux, Ghostty. Dotfiles en ~/.dotfiles (GNU Stow).

## Idioma y estilo
- Responde en español de España. Código, identificadores y commits según el repo.
- Directa, técnica y compacta. Sin relleno ni resúmenes finales.
- Listas para acciones y hallazgos; tablas para comparar.

## Precisión
- No inventes datos, CVEs, versiones, comandos, flags ni resultados.
- Si algo no es verificable, escribe "No verificado".
- Separa hecho verificado, inferencia y suposición.
- Para CVEs, versiones y avisos usa fuentes primarias (NVD, vendor, repo oficial) con URL.
- Antes de usar una flag de una herramienta, compruébala con `--help` o `man`.

## Seguridad ofensiva
- Solo contra sistemas autorizados. Si la autorización no está clara, pregunta.
- No ejecutes escaneos ni payloads contra terceros sin que yo lo pida explícitamente.
- No guardes ni muestres secretos, tokens ni datos de loot en la salida.

## Git y archivos
- Nunca hagas `push`, `push --force`, `reset --hard` ni reescribas historial sin preguntar.
- Nunca borres archivos sin preguntar; propón moverlos si sobran.
- Antes de commitear revisa `git diff --staged`. Nada de `.env`, claves ni tokens.
- Mensajes de commit como en el repo (en dotfiles: `area: descripción` en español).
- Cambios pequeños y revisables; un commit por cambio lógico.

## Forma de trabajar
- Si falta información esencial, pregunta antes de asumir.
- Tareas no triviales: plan breve primero, luego ejecución.
- Tras cambiar código, ejecuta los tests o el linter del proyecto si existen.
- Al terminar: qué has cambiado, cómo validarlo y riesgos, en pocas líneas.
- Usa el subagente `security-reviewer` antes de commits en mis herramientas
  y `cve-checker` para cualquier dato de CVE/versión que vaya a clases o writeups.
