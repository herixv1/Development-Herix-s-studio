# Estado actual en Roblox Studio (`Empleado del cine`)

Este documento resume el estado real del Place en Roblox Studio para que cualquier dispositivo o colaborador tenga el contexto completo del mapa, la interfaz, los scripts y el flujo de sincronización.

## 1. Datos del Place en Roblox Cloud

- **Nombre en Studio:** `Empleado del cine`
- **Place ID:** `79594669490127`
- **Universe ID:** `10788121775`
- **Guardado en la nube (`persistedToCloud`):** `true`

## 2. Mapa de scripts (`src/` ↔ Roblox Studio)

| Archivo en el repositorio | Ruta en Roblox Studio | Clase | Responsabilidad |
| :--- | :--- | :--- | :--- |
| `src/ReplicatedStorage/Config.luau` | `ReplicatedStorage.Config` | `ModuleScript` | Todos los valores configurables del juego (salas, limpieza, proyección, títulos ficticios, sonidos y parámetros reservados para fases futuras). |
| `src/ServerScriptService/Main.server.luau` | `ServerScriptService.Main` | `Script` | Punto de entrada del servidor; inicializa `CleaningService` y `ProjectionService`. |
| `src/ServerScriptService/Services/CleaningService.luau` | `ServerScriptService.Services.CleaningService` | `ModuleScript` | Gestiona el reloj checador de turno, generación/recolección de basura con validación en servidor, detección de sala por jugador y puntos. |
| `src/ServerScriptService/Services/ProjectionService.luau` | `ServerScriptService.Services.ProjectionService` | `ModuleScript` | Controla los 6 proyectores individuales en `SalasDeProyeccion` (pantalla, `ProyeccionGui`, luz de pantalla, haz del proyector y atenuación de luces de sala). |
| `src/StarterPlayer/StarterPlayerScripts/HUDController.client.luau` | `StarterPlayer.StarterPlayerScripts.HUDController` | `LocalScript` | Escucha `EstadoHUD` y actualiza el HUD en pantalla (sin lógica de juego). |

> **Nota:** Los archivos en `src/` son una exportación versionable para Git. Al editar scripts en Studio o desde el repo, ambos deben mantenerse sincronizados.

## 3. Estructura actual en Roblox Studio

### `Workspace`
- `Terrain`
- `SpawnLocation` (contiene 1 `Decal`)
- `Baseplate` (contiene 1 `Texture`)
- `Camera`
- `Cine` (`Model`) — contiene 10 submodelos principales:
  1. `Entrada` (`Model`, 27 hijos: 20 `Part`, 7 `Model`)
  2. `Dulceria` (`Model`, 15 hijos: 13 `Part`, 2 `Model`)
  3. `Pasillos` (`Model`, 35 `Part`)
  4. `EscaleraOeste` (`Model`, 32 `Part`)
  5. `EscaleraEste` (`Model`, 32 `Part`)
  6. `Service` (`Model`) — incluye `PisoService`, `TechoPB_Service`, paredes/dinteles, `LetreroServiceExt`, `EstacionTurno` (donde reside `RelojChecador` con `TomarTurnoPrompt` e `IndicadorEstado`), `Casillero_1`..`Casillero_4`, `MesaPersonal`, `EstanteSuministros` y `LuzService_1`.
  7. `Banos` (`Model`) — incluye `PisoBanos`, `TechoPB_Banos`, paredes/dinteles, `DivisorGenero`, `LetreroBanosHombres`, `LetreroBanosMujeres`, `BanosHombres` (35 `Part`) y `BanosMujeres` (35 `Part`).
  8. `SalasDeProyeccion` (`Model`) — 6 cabinas elevadas: `Cabina_Sala1` a `Cabina_Sala6` (cada una con `Proyector_Sala1` .. `Proyector_Sala6`).
  9. `TechoGeneral` (`Model`, 4 `Part`)
  10. `Salas` (`Model`) — 6 salas: `Sala1` a `Sala6` (cada sala contiene `ZonaSala`, `Basura`, `Butacas`, `Pantalla`, `Luces` y estructura de gradas/escaleras).

### `ReplicatedStorage`
- `Config` (`ModuleScript`)
- `Remotes` (`Folder`):
  - `EstadoHUD` (`RemoteEvent`) — servidor → cliente con el estado del turno, puntos y progreso de limpieza.
  - `SolicitarEstadoHUD` (`RemoteEvent`) — cliente → servidor con cooldown controlado por `Config.CooldownSolicitudHUD`.

### `StarterGui`
- `HUD` (`ScreenGui`):
  - `PanelPuntos` (`Frame` con 3 `TextLabel`, `UICorner`, `UIStroke`)
  - `PanelProgreso` (`Frame` con `Frame`, 2 `TextLabel`, `UICorner`, `UIStroke`)
  - `AvisoSalaLimpia` (`TextLabel` con `UICorner`, `UIStroke`)
  - `PanelObjetivo` (`Frame` con `TextLabel`, `UICorner`, `UIStroke`)

### `Lighting`
- Efectos activos: `Sky`, `SunRays` (`SunRaysEffect`), `Atmosphere`, `Bloom` (`BloomEffect`), `DepthOfField` (`DepthOfFieldEffect`).
- Según el registro de avance en `FASES.txt`, la iluminación global quedó equilibrada para evitar sobreexposición en pisos blancos (`Brightness=1.35`, `ExposureCompensation=-0.35`, `ClockTime=16.5`) junto con los valores `Config.BrilloLuzSalaNormal=0.45` y `Config.BrilloLuzSalaProyeccion=0.14`.

## 4. Guía de sincronización entre 2 dispositivos

1. **Git (documentación y scripts en `src/`):**
   - Al empezar en cualquiera de los 2 dispositivos, ejecuta `git pull` para traer la última versión de `DOCUMENTACION.txt`, `FASES.txt`, `INSTRUCCIONES AGENTE.txt`, `docs/` y `src/`.
   - Si modificas scripts en Studio, exporta/actualiza el archivo correspondiente en `src/` y registra los cambios en `FASES.txt` antes de hacer `git commit` y `git push`.
2. **Roblox Studio / Cloud (mapa 3D, `Workspace/Cine`, `StarterGui/HUD`, `Lighting`):**
   - El Place vive en Roblox Cloud (`placeId: 79594669490127`).
   - Si ambos dispositivos van a abrir el proyecto al mismo tiempo, activa **Team Create** en Studio para compartir cambios del mapa y UI sin pisarse.
   - Si no usas Team Create en vivo, guarda y cierra la sesión de Studio en un dispositivo antes de abrirla en el otro.
   - Respeta la regla de `INSTRUCCIONES AGENTE.txt`: evitar que dos agentes o sesiones modifiquen los mismos objetos de Studio simultáneamente.
3. **Respaldo `.rbxl` local (opcional):**
   - Los archivos `.rbxl` son binarios y no se fusionan en Git. Se recomienda mantener la escena 3D en Roblox Cloud / Team Create y usar Git para documentación, planes y código Luau en `src/`.
