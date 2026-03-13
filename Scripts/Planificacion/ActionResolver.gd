class_name ActionResolver
extends RefCounted

const VELOCIDAD_BASE_PIXELES = 150.0

static func calcular_tiempo_viaje(id_personaje: String, distancia_pixeles: float) -> float:
	var rapidez_final = SquadManager.get_character_speed(id_personaje)
	if rapidez_final <= 0: return 999.0 
	return distancia_pixeles / (VELOCIDAD_BASE_PIXELES * (rapidez_final / 100.0))

static func obtener_acciones_posibles(id_personaje: String, tipo_objeto: String, estado_objeto: String) -> Array:
	var acciones = []
	var herramienta_id = SquadManager.crew_loadout[id_personaje]["tool_id"]
	var herramienta = SquadManager.tool_db.get(herramienta_id) if herramienta_id != "" else null
	
	match tipo_objeto:
		"DOOR", "PUERTA":
			if estado_objeto == "CERRADA":
				acciones.append({"id": "forzar", "nombre": "Forzar Cerradura"})
				if herramienta != null and "nombre" in herramienta and herramienta.nombre == "C4":
					acciones.append({"id": "explotar", "nombre": "Colocar C4"})
			elif estado_objeto == "ABIERTA":
				acciones.append({"id": "cruzar", "nombre": "Cruzar"})
				
		"CAMARA":
			if estado_objeto == "ACTIVA":
				acciones.append({"id": "desactivar", "nombre": "Desactivar Manual"})
				if herramienta != null and "funcion" in herramienta and herramienta.funcion == "Camaras":
					acciones.append({"id": "hackear_red", "nombre": "Hackear Red (Bucle)"})
					
		"VAULT": # ¡CORREGIDO! Antes decía BOVEDA
			if estado_objeto == "CERRADA":
				if herramienta != null and "funcion" in herramienta and herramienta.funcion == "Caja_Fuerte":
					acciones.append({"id": "abrir_seguro", "nombre": "Apertura Silenciosa"})
				else:
					acciones.append({"id": "forzar_boveda", "nombre": "Forzar (Ruidoso)"})
					
		"HOSTAGE": # ¡NUEVO! No podías interactuar con los rehenes por esto
			if estado_objeto == "FREE":
				acciones.append({"id": "tomar_rehen", "nombre": "Capturar Rehén"})
					
	return acciones

static func calcular_tiempo_ejecucion(id_personaje: String, id_accion: String) -> float:
	var pj = SquadManager.character_db[id_personaje]
	var herramienta_id = SquadManager.crew_loadout[id_personaje]["tool_id"]
	var herramienta = SquadManager.tool_db.get(herramienta_id) if herramienta_id != "" else null
	
	var tiempo_base: float = 0.0
	var multiplicador_habilidad: float = 1.0 - (pj.habilidad * 0.1) 
	multiplicador_habilidad = max(0.2, multiplicador_habilidad) 
	
	match id_accion:
		"forzar":
			tiempo_base = 10.0 
			if pj.nombre == "Cerrajera": tiempo_base = 5.0
		"explotar":
			tiempo_base = 3.0 
			multiplicador_habilidad = 1.0 
		"desactivar":
			tiempo_base = 15.0
		"hackear_red":
			tiempo_base = 5.0
			if pj.nombre == "Hacker" and herramienta != null and "nombre" in herramienta and herramienta.nombre == "PC":
				tiempo_base = 2.0 
		"abrir_seguro":
			tiempo_base = 30.0
			if pj.nombre == "Cerrajera": tiempo_base = 15.0
		"forzar_boveda":
			tiempo_base = 60.0 
		"tomar_rehen":
			tiempo_base = 5.0
			if pj.nombre == "Exconvicta": tiempo_base = 1.0 # Pasiva especial
			
	return tiempo_base * multiplicador_habilidad
