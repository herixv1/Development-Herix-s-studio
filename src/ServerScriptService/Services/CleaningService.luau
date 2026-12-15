-- CleaningService.luau
-- Servicio de servidor encargado de gestionar el inicio de turno en Service,
-- generar basura en las 6 salas, validar su recoleccion por ProximityPrompt,
-- llevar el progreso por sala y otorgar puntos al limpiar una sala completa.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local EstadoHUDEvent = Remotes:WaitForChild("EstadoHUD")
local SolicitarEstadoHUDEvent = Remotes:WaitForChild("SolicitarEstadoHUD")

local CleaningService = {}

-- Estado interno en servidor
local turnoIniciado = false
local salasEstado = {} -- [salaId] = { Id, Nombre, Modelo, Zona, CarpetaBasura, Butacas, TotalBasura, BasuraLimpiada, EstaLimpia }
local salaActualPorJugador = {} -- [Player] = salaId | nil
local ultimaSolicitudPorJugador = {} -- [Player] = os.clock()
local rng = Random.new()

local function obtenerPuntosJugador(player: Player): number
	local leaderstats = player:FindFirstChild("leaderstats")
	local puntos = if leaderstats then leaderstats:FindFirstChild("Puntos") else nil
	if puntos and puntos:IsA("IntValue") then
		return puntos.Value
	end
	return 0
end

local function sumarPuntosJugador(player: Player, cantidad: number)
	if cantidad <= 0 then
		return
	end
	local leaderstats = player:FindFirstChild("leaderstats")
	local puntos = if leaderstats then leaderstats:FindFirstChild("Puntos") else nil
	if puntos and puntos:IsA("IntValue") then
		puntos.Value += cantidad
	end
end

local function contarSalasLimpias(): number
	local limpias = 0
	for _, sala in pairs(salasEstado) do
		if sala.EstaLimpia then
			limpias += 1
		end
	end
	return limpias
end

local function construirDatosHUD(player: Player, mensajeOpcional: string?)
	local salaId = salaActualPorJugador[player]
	local sala = if salaId then salasEstado[salaId] else nil

	local datos = {
		Puntos = obtenerPuntosJugador(player),
		TurnoIniciado = turnoIniciado,
		SalasLimpias = contarSalasLimpias(),
		TotalSalas = Config.NumeroDeSalas,
		SalaActualId = nil,
		NombreSala = nil,
		BasuraLimpiada = 0,
		TotalBasura = 0,
		SalaLimpia = false,
		Mensaje = mensajeOpcional,
	}

	if sala then
		datos.SalaActualId = sala.Id
		datos.NombreSala = sala.Nombre
		datos.BasuraLimpiada = sala.BasuraLimpiada
		datos.TotalBasura = sala.TotalBasura
		datos.SalaLimpia = sala.EstaLimpia
	end

	return datos
end

local function enviarEstadoHUD(player: Player, mensajeOpcional: string?)
	if not player:IsDescendantOf(Players) then
		return
	end
	EstadoHUDEvent:FireClient(player, construirDatosHUD(player, mensajeOpcional))
end

local function notificarTodos(mensajeOpcional: string?)
	for _, player in ipairs(Players:GetPlayers()) do
		enviarEstadoHUD(player, mensajeOpcional)
	end
end

local function notificarJugadoresEnSala(salaId: string, jugadorExtra: Player?, mensajeParaExtra: string?)
	for _, player in ipairs(Players:GetPlayers()) do
		if salaActualPorJugador[player] == salaId then
			local msg = if player == jugadorExtra then mensajeParaExtra else nil
			enviarEstadoHUD(player, msg)
		elseif player == jugadorExtra then
			enviarEstadoHUD(player, mensajeParaExtra)
		end
	end
end

local function puntoDentroDeZona(zona: BasePart, posicionMundo: Vector3): boolean
	local localPos = zona.CFrame:PointToObjectSpace(posicionMundo)
	local half = zona.Size * 0.5
	return math.abs(localPos.X) <= half.X
		and math.abs(localPos.Y) <= half.Y
		and math.abs(localPos.Z) <= half.Z
end

local function crearParteBasura(props): Part
	local parte = Instance.new("Part")
	parte.Name = props.Name or "Pieza"
	parte.Size = props.Size
	parte.CFrame = props.CFrame
	parte.Shape = props.Shape or Enum.PartType.Block
	parte.Anchored = true
	parte.CanCollide = false
	parte.CanTouch = false
	parte.Color = props.Color
	parte.Material = props.Material or Enum.Material.SmoothPlastic
	parte.Parent = props.Parent
	return parte
end

-- Construye el modelo visual simple de la basura con su base apoyada exactamente en Y = posicionBase.Y
local function crearModeloBasura(tipoInfo, posicionBase: Vector3, rotacionY: number): Model
	local modelo = Instance.new("Model")
	modelo.Name = "Basura_" .. tipoInfo.Id

	local baseCF = CFrame.new(posicionBase) * CFrame.Angles(0, rotacionY, 0)
	local primaryPart: Part

	if tipoInfo.Id == "Vaso" then
		local cuerpo = crearParteBasura({
			Name = "Cuerpo",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(1.0, 0.7, 0.7),
			CFrame = baseCF * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(205, 45, 55),
			Parent = modelo,
		})
		crearParteBasura({
			Name = "Tapa",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.14, 0.76, 0.76),
			CFrame = baseCF * CFrame.new(0, 1.04, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(240, 240, 245),
			Parent = modelo,
		})
		crearParteBasura({
			Name = "Popote",
			Size = Vector3.new(0.08, 0.55, 0.08),
			CFrame = baseCF * CFrame.new(0.08, 1.3, 0) * CFrame.Angles(0, 0, math.rad(-12)),
			Color = Color3.fromRGB(255, 220, 90),
			Parent = modelo,
		})
		primaryPart = cuerpo
	elseif tipoInfo.Id == "Palomitas" then
		local caja = crearParteBasura({
			Name = "Caja",
			Size = Vector3.new(0.95, 1.0, 0.95),
			CFrame = baseCF * CFrame.new(0, 0.5, 0),
			Color = Color3.fromRGB(220, 50, 50),
			Parent = modelo,
		})
		crearParteBasura({
			Name = "Borde",
			Size = Vector3.new(1.0, 0.25, 1.0),
			CFrame = baseCF * CFrame.new(0, 0.88, 0),
			Color = Color3.fromRGB(245, 245, 245),
			Parent = modelo,
		})
		local offsets = {
			Vector3.new(-0.2, 1.12, -0.15),
			Vector3.new(0.18, 1.15, 0.1),
			Vector3.new(0.0, 1.2, -0.2),
		}
		for i, off in ipairs(offsets) do
			crearParteBasura({
				Name = "Palomita" .. i,
				Shape = Enum.PartType.Ball,
				Size = Vector3.new(0.36, 0.36, 0.36),
				CFrame = baseCF * CFrame.new(off),
				Color = Color3.fromRGB(250, 225, 125),
				Parent = modelo,
			})
		end
		primaryPart = caja
	else
		local hoja = crearParteBasura({
			Name = "PapelBase",
			Size = Vector3.new(1.05, 0.16, 0.85),
			CFrame = baseCF * CFrame.new(0, 0.08, 0),
			Color = Color3.fromRGB(238, 232, 215),
			Material = Enum.Material.Fabric,
			Parent = modelo,
		})
		crearParteBasura({
			Name = "Pliegue",
			Size = Vector3.new(0.55, 0.28, 0.55),
			CFrame = baseCF * CFrame.new(0.12, 0.2, -0.05) * CFrame.Angles(math.rad(15), math.rad(25), math.rad(-10)),
			Color = Color3.fromRGB(225, 218, 198),
			Material = Enum.Material.Fabric,
			Parent = modelo,
		})
		primaryPart = hoja
	end

	modelo.PrimaryPart = primaryPart
	return modelo
end

local function calcularPosicionBasuraEnButaca(butaca: Model, sobreButacaProb: number): Vector3
	local asiento = butaca.PrimaryPart or butaca:FindFirstChild("Asiento")
	if not asiento or not asiento:IsA("BasePart") then
		return Vector3.new(0, 1, 0)
	end

	local enButaca = rng:NextNumber() <= sobreButacaProb
	if enButaca then
		local puntoLocal = CFrame.new(rng:NextNumber(-0.45, 0.45), asiento.Size.Y * 0.5, rng:NextNumber(-0.4, 0.35))
		return (asiento.CFrame * puntoLocal).Position
	else
		local sueloY = butaca:GetAttribute("PisoY") or 1.0
		local pos = asiento.Position
			+ asiento.CFrame.LookVector * rng:NextNumber(1.35, 1.9)
			+ asiento.CFrame.RightVector * rng:NextNumber(-0.65, 0.65)
		return Vector3.new(pos.X, sueloY, pos.Z)
	end
end

local function mezclarLista(lista)
	local copia = table.clone(lista)
	for i = #copia, 2, -1 do
		local j = rng:NextInteger(1, i)
		copia[i], copia[j] = copia[j], copia[i]
	end
	return copia
end

local function validarJugadorCerca(player: Player, objetivoPos: Vector3): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not humanoid or humanoid.Health <= 0 or not hrp or not hrp:IsA("BasePart") then
		return false
	end
	return (hrp.Position - objetivoPos).Magnitude <= Config.DistanciaValidacionServidor
end

local function habilitarPromptsBasura(habilitado: boolean)
	for _, sala in pairs(salasEstado) do
		for _, modelo in ipairs(sala.CarpetaBasura:GetChildren()) do
			local primary = modelo:IsA("Model") and modelo.PrimaryPart or nil
			local prompt = if primary then primary:FindFirstChildOfClass("ProximityPrompt") else nil
			if prompt then
				prompt.Enabled = habilitado
			end
		end
	end
end

local function alLimpiarBasura(player: Player, salaId: string, modeloBasura: Model)
	if not turnoIniciado then
		return
	end
	local sala = salasEstado[salaId]
	if not sala then
		return
	end
	if not modeloBasura.Parent or modeloBasura:GetAttribute("Limpiada") == true then
		return
	end

	local primary = modeloBasura.PrimaryPart
	if not primary or not validarJugadorCerca(player, primary.Position) then
		return
	end

	modeloBasura:SetAttribute("Limpiada", true)
	modeloBasura:Destroy()

	sala.BasuraLimpiada += 1

	if Config.PuntosPorBasura > 0 then
		sumarPuntosJugador(player, Config.PuntosPorBasura)
	end

	local mensaje: string? = nil
	if sala.BasuraLimpiada >= sala.TotalBasura and not sala.EstaLimpia then
		sala.EstaLimpia = true
		sumarPuntosJugador(player, Config.PuntosPorSalaLimpia)
		mensaje = string.format("¡%s limpia! +%d puntos", sala.Nombre, Config.PuntosPorSalaLimpia)
	end

	notificarJugadoresEnSala(salaId, player, mensaje)
end

function CleaningService.EnsuciarSala(salaId: string)
	local sala = salasEstado[salaId]
	if not sala then
		warn("[CleaningService] Sala no registrada: " .. tostring(salaId))
		return
	end

	for _, hijo in ipairs(sala.CarpetaBasura:GetChildren()) do
		hijo:Destroy()
	end

	local total = Config.BasuraPorSala
	sala.TotalBasura = total
	sala.BasuraLimpiada = 0
	sala.EstaLimpia = (total == 0)

	if #sala.Butacas == 0 or #Config.TiposBasura == 0 then
		return
	end

	local butacasMezcladas = mezclarLista(sala.Butacas)
	for i = 1, total do
		local butaca = butacasMezcladas[((i - 1) % #butacasMezcladas) + 1]
		local tipoInfo = Config.TiposBasura[rng:NextInteger(1, #Config.TiposBasura)]
		local posBase = calcularPosicionBasuraEnButaca(butaca, tipoInfo.SobreButacaProbabilidad)
		local rotY = rng:NextNumber(0, math.pi * 2)

		local modeloBasura = crearModeloBasura(tipoInfo, posBase, rotY)
		modeloBasura:SetAttribute("Limpiada", false)
		modeloBasura:SetAttribute("SalaId", salaId)

		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "LimpiarPrompt"
		prompt.ActionText = tipoInfo.Accion
		prompt.ObjectText = tipoInfo.Nombre
		prompt.HoldDuration = Config.TiempoLimpiezaSegundos
		prompt.MaxActivationDistance = Config.DistanciaInteraccionBasura
		prompt.RequiresLineOfSight = false
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.Enabled = turnoIniciado
		prompt.Parent = modeloBasura.PrimaryPart

		prompt.Triggered:Connect(function(playerWhoTriggered: Player)
			alLimpiarBasura(playerWhoTriggered, salaId, modeloBasura)
		end)

		modeloBasura.Parent = sala.CarpetaBasura
	end

	notificarJugadoresEnSala(salaId, nil, nil)
end

local function registrarEstacionTurno()
	local cine = Workspace:WaitForChild("Cine")
	local serviceRoom = cine:FindFirstChild("Service")
	local estacion = if serviceRoom then serviceRoom:FindFirstChild("EstacionTurno") else nil
	local reloj = if estacion then estacion:FindFirstChild("RelojChecador") else nil
	local indicador = if estacion then estacion:FindFirstChild("IndicadorEstado") else nil
	local prompt = if reloj then reloj:FindFirstChild("TomarTurnoPrompt") else nil

	if not (reloj and reloj:IsA("BasePart") and prompt and prompt:IsA("ProximityPrompt")) then
		warn("[CleaningService] No se encontro TomarTurnoPrompt en Workspace/Cine/Service/EstacionTurno/RelojChecador")
		turnoIniciado = true
		return
	end

	prompt.HoldDuration = Config.TiempoTomarTurnoSegundos
	prompt.MaxActivationDistance = Config.DistanciaInteraccionTurno
	prompt.Enabled = not turnoIniciado

	prompt.Triggered:Connect(function(player: Player)
		if turnoIniciado then
			return
		end
		if not validarJugadorCerca(player, reloj.Position) then
			return
		end

		turnoIniciado = true
		prompt.Enabled = false
		if indicador and indicador:IsA("BasePart") then
			indicador.Color = Color3.fromRGB(65, 220, 110)
		end

		habilitarPromptsBasura(true)
		notificarTodos(string.format("¡Turno iniciado! Limpia las %d salas.", Config.NumeroDeSalas))
	end)
end

local function registrarSalas()
	local cine = Workspace:WaitForChild("Cine")
	local carpetaSalas = cine:WaitForChild("Salas")

	for indice = 1, Config.NumeroDeSalas do
		local salaId = "Sala" .. tostring(indice)
		local modeloSala = carpetaSalas:FindFirstChild(salaId)
		if modeloSala then
			local zona = modeloSala:FindFirstChild("ZonaSala")
			local carpetaBasura = modeloSala:FindFirstChild("Basura")
			local carpetaButacas = modeloSala:FindFirstChild("Butacas")

			local butacas = {}
			if carpetaButacas then
				for _, child in ipairs(carpetaButacas:GetChildren()) do
					if child:IsA("Model") then
						table.insert(butacas, child)
					end
				end
			end

			if zona and zona:IsA("BasePart") and carpetaBasura then
				salasEstado[salaId] = {
					Id = salaId,
					Nombre = Config.NombresSalas[salaId] or salaId,
					Modelo = modeloSala,
					Zona = zona,
					CarpetaBasura = carpetaBasura,
					Butacas = butacas,
					TotalBasura = 0,
					BasuraLimpiada = 0,
					EstaLimpia = true,
				}
			else
				warn("[CleaningService] Faltan ZonaSala o Basura en " .. salaId)
			end
		else
			warn("[CleaningService] No se encontro el modelo " .. salaId .. " en Workspace/Cine/Salas")
		end
	end
end

local function configurarJugador(player: Player)
	if not player:FindFirstChild("leaderstats") then
		local leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"

		local puntos = Instance.new("IntValue")
		puntos.Name = "Puntos"
		puntos.Value = 0
		puntos.Parent = leaderstats

		leaderstats.Parent = player
	end

	salaActualPorJugador[player] = nil
	enviarEstadoHUD(player, nil)
end

function CleaningService.Init()
	registrarSalas()
	registrarEstacionTurno()

	for salaId, _ in pairs(salasEstado) do
		CleaningService.EnsuciarSala(salaId)
	end

	Players.PlayerAdded:Connect(configurarJugador)
	Players.PlayerRemoving:Connect(function(player: Player)
		salaActualPorJugador[player] = nil
		ultimaSolicitudPorJugador[player] = nil
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		configurarJugador(player)
	end

	SolicitarEstadoHUDEvent.OnServerEvent:Connect(function(player: Player)
		if typeof(player) ~= "Instance" or not player:IsA("Player") then
			return
		end
		local ahora = os.clock()
		local ultima = ultimaSolicitudPorJugador[player] or 0
		if ahora - ultima < Config.CooldownSolicitudHUD then
			return
		end
		ultimaSolicitudPorJugador[player] = ahora
		enviarEstadoHUD(player, nil)
	end)

	-- Bucle de deteccion de en que sala esta cada jugador
	task.spawn(function()
		while true do
			for _, player in ipairs(Players:GetPlayers()) do
				local character = player.Character
				local hrp = if character then character:FindFirstChild("HumanoidRootPart") else nil
				local nuevaSalaId: string? = nil

				if hrp and hrp:IsA("BasePart") then
					for salaId, sala in pairs(salasEstado) do
						if puntoDentroDeZona(sala.Zona, hrp.Position) then
							nuevaSalaId = salaId
							break
						end
					end
				end

				if salaActualPorJugador[player] ~= nuevaSalaId then
					salaActualPorJugador[player] = nuevaSalaId
					enviarEstadoHUD(player, nil)
				end
			end

			task.wait(Config.IntervaloDeteccionSalaSegundos)
		end
	end)
end

return CleaningService
