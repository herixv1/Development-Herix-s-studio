# Turno de Noche — Empleado del Cine (Roblox)

Survival de trabajos con terror ambiental suave para Roblox (sin entidades que persigan al jugador ni gore). Tras ser rechazado en una tienda, el jugador llega a la Agencia Tarántula, donde el señor T le ofrece una paga muy alta por un turno. Desde un lobby lleno de puertas entra, solo o con amigos, a un trabajo, lo sobrevive cumpliendo tareas y vuelve a cobrar. El primer trabajo es un cine; después vendrán otros.

## Documentación del proyecto

- [AGENTS.md](AGENTS.md): punto de entrada rápido y reglas obligatorias para cualquier agente.
- [INSTRUCCIONES AGENTE.txt](INSTRUCCIONES%20AGENTE.txt): reglas operativas de orquestación, Luau, pruebas y Git.
- [docs/JUEGO.txt](docs/JUEGO.txt): diseño del juego, tono de terror, ciclo del día, eventos aleatorios, roles y reglas técnicas.
- [docs/FASES.txt](docs/FASES.txt): hoja de ruta por fases (`FASE ACTUAL: 1`), IDs de tareas (`F1-01`..`F8-04`) y registro de avance.
- [docs/FLUJO_GITHUB.txt](docs/FLUJO_GITHUB.txt): flujo de ramas, formato de commits, Pull Requests, Script Sync y tags.
- [docs/ESTADO_STUDIO.md](docs/ESTADO_STUDIO.md): inventario actual del Place en Roblox Cloud (`placeId: 79594669490127`) y mapa `src/` ↔ Studio.
- [CHANGELOG.txt](CHANGELOG.txt): historial de versiones y tags por fase cerrada.

## Arquitectura técnica

La lógica autoritativa corre en el servidor; el cliente se limita a interfaz, efectos locales e input, validando todas las interacciones en el servidor y centralizando los valores ajustables en `Config`.

### Estructura del repositorio

```text
.
├── AGENTS.md
├── CHANGELOG.txt
├── INSTRUCCIONES AGENTE.txt
├── README.md
├── docs/
│   ├── ESTADO_STUDIO.md
│   ├── FASES.txt
│   ├── FLUJO_GITHUB.txt
│   └── JUEGO.txt
└── src/
    ├── ReplicatedStorage/
    │   └── Config.luau
    ├── ServerScriptService/
    │   ├── Main.server.luau
    │   └── Services/
    │       ├── CleaningService.luau
    │       └── ProjectionService.luau
    └── StarterPlayer/
        └── StarterPlayerScripts/
            └── HUDController.client.luau
```

### Organización en Roblox Studio

- **`Workspace/Cine`**: mapa modular construido con Parts simples y ordenado en 10 submodelos principales (`Entrada`, `Dulceria`, `Pasillos`, `EscaleraOeste`, `EscaleraEste`, `Service`, `Banos`, `SalasDeProyeccion`, `TechoGeneral`, `Salas`).
- **`ServerScriptService`**: `Main` inicializa `CleaningService` y `ProjectionService` (y servicios futuros como `GameLoop`, `ScareDirector`, `EventService`, `RoleService` y `NpcService`).
- **`ReplicatedStorage`**: `Config` (parámetros ajustables y títulos ficticios) y `Remotes` (`EstadoHUD`, `SolicitarEstadoHUD`).
- **`StarterGui/HUD`** y **`StarterPlayerScripts/HUDController`**: interfaz de usuario para puntos, objetivo de turno, progreso por sala y avisos.

## Avance por fases

| Fase | Alcance | Estado |
| :--- | :--- | :--- |
| **Fase 1** | Cine base, limpieza, proyectores, HUD y fin de turno | `[~]` EN REVISIÓN (F1-08 pendiente) |
| **Fase 2** | Ciclo tarde/noche, reloj, iluminación dinámica y funciones con NPCs | `[ ]` PENDIENTE |
| **Fase 3** | Director de sustos (`ScareDirector`) y ambiente nocturno | `[ ]` PENDIENTE |
| **Fase 4** | Eventos aleatorios (`EventService`) | `[ ]` PENDIENTE |
| **Fase 5** | Roles y bots para modo 1 jugador | `[ ]` PENDIENTE |
| **Fase 6** | Multijugador cooperativo (2 a 4 jugadores) | `[ ]` PENDIENTE |
| **Fase 7** | Lobby de puertas, oficina, paga, tienda y sublobby | `[ ]` PENDIENTE |
| **Fase 8** | Intro de la historia | `[ ]` PENDIENTE |

Resumen de lo construido en **Fase 1** (ver detalle completo en [docs/FASES.txt](docs/FASES.txt)):
- Mapa simétrico con `Entrada`, `Dulceria`, `Banos` (`BanosHombres` / `BanosMujeres`), `Service` (reloj checador de turno), pasillos en 2 niveles, escaleras en U, 6 salas (`Sala1`–`Sala6`, 252 butacas en gradas) y 6 cabinas elevadas en `SalasDeProyeccion`.
- Sistema de turno, generación/limpieza de basura (60 piezas en total), puntuación y barra de progreso en HUD.
- Proyectores individuales por sala con pantalla, título ficticio, haz de luz y atenuación de iluminación.

## Desarrollo en paralelo en 2 dispositivos

1. **GitHub (`docs/` y `src/`):** nunca trabajes ni hagas push directo a `main`. Actualiza `main` (`git pull`), crea una rama por tarea (`docs/...`, `feat/...`, `fix/...`), usa commits con formato `tipo(ID): descripción`, abre Pull Request y deja que el otro desarrollador revise y haga merge (ver [docs/FLUJO_GITHUB.txt](docs/FLUJO_GITHUB.txt)).
2. **Roblox Studio con Team Create (mapa, modelos, sonidos y juego en vivo):** abre el Place `Empleado del cine` (`placeId: 79594669490127`) desde Roblox Cloud con Team Create activo.
3. **Sincronización de scripts (`src/`):** en Studio usa clic derecho en la carpeta > `Sync to... > src/` a cargo de una sola persona asignada. No edites `src/` desde la web de GitHub ni subas archivos `.rbxl` al repositorio..
