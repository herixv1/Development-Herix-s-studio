-- Config.luau
-- Valores ajustables del juego "Turno de Noche".
-- Regla tecnica: ningun otro script debe contener valores magicos; todo se ajusta aqui.

local Config = {}

-- Ciclo del dia y estructura general
Config.DuracionJornadaSegundos = 600
Config.NumeroDeSalas = 6

-- Limpieza, turno y puntuacion (Fase 1)
Config.BasuraPorSala = 10
Config.PuntosPorSalaLimpia = 100
Config.PuntosPorBasura = 0
Config.TiempoLimpiezaSegundos = 0.6
Config.TiempoTomarTurnoSegundos = 0.8
Config.DistanciaInteraccionBasura = 9
Config.DistanciaInteraccionTurno = 9
Config.DistanciaValidacionServidor = 14
Config.IntervaloDeteccionSalaSegundos = 0.25
Config.CooldownSolicitudHUD = 0.5
Config.DuracionAvisoSalaLimpia = 3.5

-- Proyeccion en salas (Sala de Proyeccion)
Config.TiempoInteraccionProyector = 0.5
Config.DistanciaInteraccionProyector = 9
Config.ColorPantallaApagada = Color3.fromRGB(220, 224, 230)
Config.ColorPantallaEncendida = Color3.fromRGB(165, 215, 255)
Config.BrilloLuzSalaNormal = 0.45
Config.BrilloLuzSalaProyeccion = 0.14

-- Titulos ficticios de peliculas por sala
Config.PeliculasFicticias = {
	Sala1 = "Sombras en el Metro",
	Sala2 = "El Último Tren",
	Sala3 = "Horizonte Rojo",
	Sala4 = "Noche de Estrellas",
	Sala5 = "Código Eclipse",
	Sala6 = "La Casa del Reloj",
}

-- Definicion de tipos de basura generados en las salas
Config.TiposBasura = {
	{
		Id = "Vaso",
		Nombre = "Vaso de refresco",
		Accion = "Recoger",
		SobreButacaProbabilidad = 0.4,
	},
	{
		Id = "Palomitas",
		Nombre = "Palomitas",
		Accion = "Barrer",
		SobreButacaProbabilidad = 0.35,
	},
	{
		Id = "Papel",
		Nombre = "Papel y envoltorio",
		Accion = "Recoger",
		SobreButacaProbabilidad = 0.5,
	},
}

-- Nombres visibles de cada sala
Config.NombresSalas = {
	Sala1 = "Sala 1",
	Sala2 = "Sala 2",
	Sala3 = "Sala 3",
	Sala4 = "Sala 4",
	Sala5 = "Sala 5",
	Sala6 = "Sala 6",
}

-- Parametros reservados para fases futuras (Sustos y Eventos)
Config.CooldownSustoMin = 20
Config.CooldownSustoMax = 45
Config.ProbabilidadBaseSusto = 0.1
Config.IncrementoProbabilidadSustoPorHora = 0.08
Config.ProbabilidadDeEvento = 0.25
Config.DuracionEventoSegundos = 90

-- Identificadores de sonido (reemplazar con los SoundId definitivos)
Config.Sonidos = {
	LimpiarBasura = "",
	SalaLimpia = "",
	TomarTurno = "",
	ProyectorPlay = "",
}

return Config
