# Turno de Noche — Empleado del Cine (Roblox)

Simulador de trabajo con terror ambiental suave para Roblox. El jugador es el empleado nuevo de un cine y debe limpiar las salas después de cada función: durante la tarde el cine tiene movimiento y la rutina es tranquila, y conforme avanza la noche el cine se vacía y aumentan los sustos ambientales controlados por el servidor (sin entidades que persigan al jugador ni gore).

## Documentación del proyecto

- [DOCUMENTACION.txt](DOCUMENTACION.txt): diseño del juego, tono de terror, ciclo del día, eventos aleatorios, roles y reglas técnicas.
- [FASES.txt](FASES.txt): hoja de ruta por fases (`FASE ACTUAL: 1`) y registro detallado de avance.
- [INSTRUCCIONES AGENTE.txt](INSTRUCCIONES%20AGENTE.txt): reglas de trabajo y protocolo de verificación por bloques.
- [docs/ESTADO_STUDIO.md](docs/ESTADO_STUDIO.md): inventario actual del Place en Roblox Cloud (`placeId: 79594669490127`), mapa de scripts y flujo de sincronización entre dispositivos.

## Arquitectura técnica

La lógica autoritativa corre en el servidor; el cliente se limita a interfaz, efectos locales e input, validando todas las interacciones en el servidor y centralizando los valores ajustables en `Config`.

### Estructura del repositorio

```text
.
├── DOCUMENTACION.txt
├── FASES.txt
├── INSTRUCCIONES AGENTE.txt
├── README.md
├── docs/
│   └── ESTADO_STUDIO.md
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
| **Fase 1** | Cine base, limpieza, proyectores y HUD | `[~]` Implementada en Studio (pendiente de prueba y aprobación de Heri) |
| **Fase 2** | Ciclo tarde/noche, reloj, iluminación dinámica y funciones con NPCs | `[ ]` Pendiente |
| **Fase 3** | Director de sustos (`ScareDirector`) y ambiente nocturno | `[ ]` Pendiente |
| **Fase 4** | Eventos aleatorios (`EventService`) | `[ ]` Pendiente |
| **Fase 5** | Roles y bots para modo 1 jugador | `[ ]` Pendiente |
| **Fase 6** | Multijugador cooperativo (2 a 4 jugadores) | `[ ]` Pendiente |

Resumen de lo construido en **Fase 1** (ver detalle completo en [FASES.txt](FASES.txt)):
- Mapa simétrico con `Entrada`, `Dulceria`, `Banos` (`BanosHombres` / `BanosMujeres`), `Service` (reloj checador de turno), pasillos en 2 niveles, escaleras en U, 6 salas (`Sala1`–`Sala6`, 252 butacas en gradas) y 6 cabinas elevadas en `SalasDeProyeccion`.
- Sistema de turno, generación/limpieza de basura (60 piezas en total), puntuación y barra de progreso en HUD.
- Proyectores individuales por sala con pantalla, título ficticio, haz de luz y atenuación de iluminación.

## Desarrollo en paralelo en 2 dispositivos

1. Clona este repositorio en ambos equipos y ejecuta `git pull` antes de empezar cada sesión.
2. Abre el Place `Empleado del cine` (`placeId: 79594669490127`) en Roblox Studio desde Roblox Cloud (activa **Team Create** si trabajarás en ambos dispositivos simultáneamente).
3. Evita que dos sesiones modifiquen los mismos objetos o scripts a la vez; refleja cualquier cambio de código en `src/`, actualiza `FASES.txt` y haz `git push` al cerrar el bloque.
