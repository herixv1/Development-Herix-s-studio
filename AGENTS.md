# Guía de arranque para agentes

Antes de programar o modificar cualquier archivo, lee en este orden:

1. `INSTRUCCIONES AGENTE.txt` (reglas operativas, Git y verificación)
2. `README.md` (visión general y arquitectura)
3. `docs/JUEGO.txt` (diseño y reglas técnicas del juego)
4. `docs/FASES.txt` (fase actual, IDs de tareas y registro de avance)
5. `docs/FLUJO_GITHUB.txt` (ramas, commits, Pull Requests y Script Sync)
6. `docs/ESTADO_STUDIO.md` (inventario del Place en Roblox Cloud y mapa `src/` ↔ Studio)

## Reglas obligatorias antes de actuar

- **ID de tarea obligatorio:** confirma el ID en `docs/FASES.txt` (por ejemplo, `F2-03`) antes de escribir código.
- **Nunca comitear ni hacer push a `main`:** trabaja siempre en una rama por tarea (`docs/...`, `feat/...`, `fix/...`) e integra mediante Pull Request.
- **Staging explícito:** agrega archivos uno por uno con `git add <archivo>`; nunca uses `git add .`.
- **Archivos prohibidos en Git:** nunca subas `.rbxl`, `.rbxlx`, `mcp_config.json`, claves ni tokens.
