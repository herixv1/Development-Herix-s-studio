-- Main.luau
-- Script principal del servidor. Inicializa los servicios del juego.

local ServerScriptService = game:GetService("ServerScriptService")
local Services = ServerScriptService:WaitForChild("Services")

local CleaningService = require(Services:WaitForChild("CleaningService"))
local ProjectionService = require(Services:WaitForChild("ProjectionService"))

CleaningService.Init()
ProjectionService.Init()
print("[TurnoDeNoche] Fase 1 inicializada correctamente.")
