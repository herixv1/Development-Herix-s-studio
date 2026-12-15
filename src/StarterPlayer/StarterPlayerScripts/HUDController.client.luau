-- HUDController.luau
-- Controlador de cliente para actualizar el HUD segun los datos recibidos del servidor.
-- No contiene logica de juego.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local hud = playerGui:WaitForChild("HUD", 30)
if not hud then
	return
end

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local EstadoHUDEvent = Remotes:WaitForChild("EstadoHUD")
local SolicitarEstadoHUDEvent = Remotes:WaitForChild("SolicitarEstadoHUD")

local panelPuntos = hud:WaitForChild("PanelPuntos")
local valorPuntos = panelPuntos:WaitForChild("ValorPuntos")
local contadorSalas = panelPuntos:WaitForChild("ContadorSalas")

local panelObjetivo = hud:WaitForChild("PanelObjetivo")
local panelProgreso = hud:WaitForChild("PanelProgreso")
local nombreSala = panelProgreso:WaitForChild("NombreSala")
local textoProgreso = panelProgreso:WaitForChild("TextoProgreso")
local fondoBarra = panelProgreso:WaitForChild("FondoBarra")
local rellenoBarra = fondoBarra:WaitForChild("RellenoBarra")

local avisoSalaLimpia = hud:WaitForChild("AvisoSalaLimpia")

local COLOR_LIMPIANDO = Color3.fromRGB(75, 165, 245)
local COLOR_COMPLETO = Color3.fromRGB(75, 200, 115)

local versionAviso = 0

local function actualizarHUD(datos)
	if typeof(datos) ~= "table" then
		return
	end

	if typeof(datos.Puntos) == "number" then
		valorPuntos.Text = tostring(datos.Puntos)
	end

	if typeof(datos.SalasLimpias) == "number" and typeof(datos.TotalSalas) == "number" then
		contadorSalas.Text = string.format("Salas limpias: %d / %d", datos.SalasLimpias, datos.TotalSalas)
	end

	local turnoOk = (datos.TurnoIniciado == true)
	panelObjetivo.Visible = not turnoOk

	if turnoOk and datos.SalaActualId ~= nil then
		panelProgreso.Visible = true
		nombreSala.Text = tostring(datos.NombreSala or datos.SalaActualId)

		local total = math.max(datos.TotalBasura or 0, 0)
		local limpiada = math.clamp(datos.BasuraLimpiada or 0, 0, math.max(total, 1))
		local fraccion = if total > 0 then math.clamp(limpiada / total, 0, 1) else 1
		local porcentaje = math.round(fraccion * 100)

		if datos.SalaLimpia then
			textoProgreso.Text = "¡Sala limpia! (100%)"
			rellenoBarra.BackgroundColor3 = COLOR_COMPLETO
		else
			textoProgreso.Text = string.format("Limpieza: %d / %d (%d%%)", limpiada, total, porcentaje)
			rellenoBarra.BackgroundColor3 = COLOR_LIMPIANDO
		end

		TweenService:Create(
			rellenoBarra,
			TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(fraccion, 1) }
		):Play()
	else
		panelProgreso.Visible = false
	end

	if typeof(datos.Mensaje) == "string" and datos.Mensaje ~= "" then
		versionAviso += 1
		local versionActual = versionAviso
		avisoSalaLimpia.Text = datos.Mensaje
		avisoSalaLimpia.Visible = true

		task.delay(Config.DuracionAvisoSalaLimpia, function()
			if versionAviso == versionActual then
				avisoSalaLimpia.Visible = false
			end
		end)
	end
end

EstadoHUDEvent.OnClientEvent:Connect(actualizarHUD)
SolicitarEstadoHUDEvent:FireServer()
