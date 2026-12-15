-- ProjectionService.luau
-- Servicio de servidor que controla los proyectores individuales en SalasDeProyeccion:
-- cada sala tiene su propia cabina (Cabina_Sala1 .. Cabina_Sala6) con su proyector.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local ProjectionService = {}

local reproduciendo = {} -- [salaId] = boolean
local proyectoresRef = {} -- [salaId] = { Modelo, Consola, IndicadorLuz, TextoControl, Prompt }
local salasRef = {} -- [salaId] = { Lienzo, ProyeccionGui, LuzPantalla, HazProyector, Luces = {PointLight} }

local function validarJugadorCerca(player: Player, objetivoPos: Vector3): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not humanoid or humanoid.Health <= 0 or not hrp or not hrp:IsA("BasePart") then
		return false
	end
	return (hrp.Position - objetivoPos).Magnitude <= Config.DistanciaValidacionServidor
end

function ProjectionService.EstablecerReproduccion(salaId: string, activo: boolean)
	reproduciendo[salaId] = activo

	local proy = proyectoresRef[salaId]
	if proy then
		if proy.Prompt then
			proy.Prompt.ActionText = if activo then "Detener película" else "Dar Play"
		end
		if proy.IndicadorLuz then
			proy.IndicadorLuz.Color = if activo
				then Color3.fromRGB(65, 225, 115)
				else Color3.fromRGB(220, 65, 65)
		end
		if proy.TextoControl then
			local nombreSala = Config.NombresSalas[salaId] or salaId
			if activo then
				proy.TextoControl.Text = string.upper(nombreSala) .. "\nREPRODUCIENDO"
				proy.TextoControl.TextColor3 = Color3.fromRGB(130, 245, 165)
			else
				proy.TextoControl.Text = string.upper(nombreSala) .. "\nDETENIDA"
				proy.TextoControl.TextColor3 = Color3.fromRGB(255, 130, 130)
			end
		end
	end

	local sala = salasRef[salaId]
	if sala then
		if sala.Lienzo then
			sala.Lienzo.Material = if activo then Enum.Material.Neon else Enum.Material.SmoothPlastic
			sala.Lienzo.Color = if activo then Config.ColorPantallaEncendida else Config.ColorPantallaApagada
		end
		if sala.ProyeccionGui then
			sala.ProyeccionGui.Enabled = activo
		end
		if sala.LuzPantalla then
			sala.LuzPantalla.Enabled = activo
		end
		if sala.HazProyector then
			sala.HazProyector.Transparency = if activo then 0.88 else 1
		end
		for _, luz in ipairs(sala.Luces) do
			luz.Brightness = if activo then Config.BrilloLuzSalaProyeccion else Config.BrilloLuzSalaNormal
		end
	end
end

function ProjectionService.EstaReproduciendo(salaId: string): boolean
	return reproduciendo[salaId] == true
end

function ProjectionService.Init()
	local cine = Workspace:WaitForChild("Cine")
	local carpetaSalas = cine:WaitForChild("Salas")
	local carpetaCabinas = cine:WaitForChild("SalasDeProyeccion")

	for indice = 1, Config.NumeroDeSalas do
		local salaId = "Sala" .. tostring(indice)

		local modeloSala = carpetaSalas:FindFirstChild(salaId)
		if modeloSala then
			local pantalla = modeloSala:FindFirstChild("Pantalla")
			local lienzo = if pantalla then pantalla:FindFirstChild("Lienzo") else nil
			local haz = if pantalla then pantalla:FindFirstChild("HazProyector") else nil
			local proyGui = if lienzo then lienzo:FindFirstChild("ProyeccionGui") else nil
			local sLight = if lienzo then lienzo:FindFirstChild("LuzPantalla") else nil

			local luces = {}
			local lucesFolder = modeloSala:FindFirstChild("Luces")
			if lucesFolder then
				for _, desc in ipairs(lucesFolder:GetDescendants()) do
					if desc:IsA("PointLight") then
						table.insert(luces, desc)
					end
				end
			end

			salasRef[salaId] = {
				Lienzo = lienzo,
				ProyeccionGui = proyGui,
				LuzPantalla = sLight,
				HazProyector = haz,
				Luces = luces,
			}
		end

		local cabina = carpetaCabinas:FindFirstChild("Cabina_" .. salaId)
		local proyModelo = if cabina then cabina:FindFirstChild("Proyector_" .. salaId) else nil
		if proyModelo and proyModelo:IsA("Model") then
			local consola = proyModelo.PrimaryPart or proyModelo:FindFirstChild("Consola")
			local indicador = proyModelo:FindFirstChild("IndicadorLuz")
			local pantallaCtrl = proyModelo:FindFirstChild("PantallaControl")
			local letGui = if pantallaCtrl then pantallaCtrl:FindFirstChild("LetreroGui") else nil
			local textoCtrl = if letGui then letGui:FindFirstChild("Texto") else nil
			local prompt = if consola then consola:FindFirstChild("ProyectorPrompt") else nil

			if consola and consola:IsA("BasePart") and prompt and prompt:IsA("ProximityPrompt") then
				prompt.HoldDuration = Config.TiempoInteraccionProyector
				prompt.MaxActivationDistance = Config.DistanciaInteraccionProyector

				proyectoresRef[salaId] = {
					Modelo = proyModelo,
					Consola = consola,
					IndicadorLuz = indicador,
					TextoControl = textoCtrl,
					Prompt = prompt,
				}

				prompt.Triggered:Connect(function(player: Player)
					if not player:IsDescendantOf(Players) then
						return
					end
					if not validarJugadorCerca(player, consola.Position) then
						return
					end
					local nuevoEstado = not ProjectionService.EstaReproduciendo(salaId)
					ProjectionService.EstablecerReproduccion(salaId, nuevoEstado)
				end)
			end
		else
			warn("[ProjectionService] No se encontro Proyector_" .. salaId .. " en Cabina_" .. salaId)
		end

		ProjectionService.EstablecerReproduccion(salaId, false)
	end
end

return ProjectionService
