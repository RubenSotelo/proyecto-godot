extends Node
# Autoload: TimelineManager

# Señal para avisar a la interfaz gráfica que debe redibujarse
signal timeline_actualizada

# Diccionario principal que guarda todas las acciones planificadas.
# Estructura: { "id_accion": Diccionario_con_datos_de_la_accion }
var acciones_planificadas: Dictionary = {}

# Límite de tiempo del nivel en segundos (ej. 30 minutos = 1800 segundos)
var tiempo_limite_nivel: float = 1800.0 

# --- 1. CREACIÓN DE ACCIONES ---

# Función para añadir una nueva acción a la línea de tiempo
func agregar_accion(id_personaje: String, tipo_accion: String, nodo_destino: NodePath, duracion_viaje: float, duracion_ejecucion: float, depende_de_id: String = "") -> String:
	
	# Generamos un ID único para esta acción
	var id_accion = "acc_" + str(Time.get_ticks_msec()) + "_" + str(randi() % 1000)
	
	# Calculamos en qué segundo arranca esta acción
	var tiempo_inicio: float = 0.0
	
	if depende_de_id != "" and acciones_planificadas.has(depende_de_id):
		# Si depende de otra acción (ej. esperar a que la Hacker desactive la cámara)
		# esta acción arranca exactamente cuando la otra termina.
		var accion_padre = acciones_planificadas[depende_de_id]
		tiempo_inicio = accion_padre["tiempo_fin"]
	else:
		# Si no depende de un objeto externo, arranca cuando el personaje termina su última acción
		tiempo_inicio = _obtener_tiempo_fin_ultima_accion(id_personaje)
	
	var tiempo_fin = tiempo_inicio + duracion_viaje + duracion_ejecucion
	
	# Guardamos el bloque de datos
	var nueva_accion = {
		"id": id_accion,
		"id_personaje": id_personaje,
		"tipo": tipo_accion,
		"destino": nodo_destino,
		"dependencia_id": depende_de_id,
		"tiempo_inicio": tiempo_inicio,
		"duracion_viaje": duracion_viaje,
		"duracion_ejecucion": duracion_ejecucion,
		"tiempo_fin": tiempo_fin
	}
	
	acciones_planificadas[id_accion] = nueva_accion
	
	# Avisamos a la UI para que redibuje los rectángulos
	emit_signal("timeline_actualizada")
	return id_accion


# --- 2. CASCADA DESTRUCTIVA (La magia del algoritmo) ---

# Función que el jugador llama al hacer clic derecho en un bloque y darle a "Borrar"
func borrar_accion_en_cascada(id_accion_a_borrar: String) -> void:
	if not acciones_planificadas.has(id_accion_a_borrar):
		return
		
	print("Borrando acción principal: ", id_accion_a_borrar)
	
	# 1. Borramos la acción seleccionada
	var accion_borrada = acciones_planificadas[id_accion_a_borrar]
	acciones_planificadas.erase(id_accion_a_borrar)
	
	# 2. Buscamos todas las acciones que dependían de la que acabamos de borrar
	var acciones_hijas = _encontrar_dependencias(id_accion_a_borrar)
	
	# 3. Borramos recursivamente las dependencias
	for id_hijo in acciones_hijas:
		borrar_accion_en_cascada(id_hijo)
		
	# 4. Recalculamos los tiempos del personaje original por si quedó un "hueco" de tiempo
	_recalcular_tiempos_personaje(accion_borrada["id_personaje"])
	
	emit_signal("timeline_actualizada")

# Función auxiliar recursiva para encontrar dependencias
func _encontrar_dependencias(id_padre: String) -> Array:
	var hijas = []
	for id in acciones_planificadas.keys():
		if acciones_planificadas[id]["dependencia_id"] == id_padre:
			hijas.append(id)
	return hijas


# --- 3. FUNCIONES UTILITARIAS ---

# Busca cuándo el personaje se queda "libre" para asignarle su siguiente tarea
func _obtener_tiempo_fin_ultima_accion(id_personaje: String) -> float:
	var tiempo_maximo: float = 0.0
	for id in acciones_planificadas.keys():
		var accion = acciones_planificadas[id]
		if accion["id_personaje"] == id_personaje:
			if accion["tiempo_fin"] > tiempo_maximo:
				tiempo_maximo = accion["tiempo_fin"]
	return tiempo_maximo

# Si borramos una acción del medio, adelantamos las acciones futuras del mismo personaje
func _recalcular_tiempos_personaje(id_personaje: String) -> void:
	# (Aquí irá un algoritmo de ordenamiento por tiempo para juntar los bloques)
	# Lo implementaremos cuando la UI esté conectada para probarlo visualmente.
	pass

# Extrae la lista ordenada para que tu script TimelineView.gd la dibuje
func obtener_timeline_personaje(id_personaje: String) -> Array:
	var lista = []
	for id in acciones_planificadas.keys():
		if acciones_planificadas[id]["id_personaje"] == id_personaje:
			lista.append(acciones_planificadas[id])
			
	# Ordenar por tiempo de inicio
	lista.sort_custom(func(a, b): return a["tiempo_inicio"] < b["tiempo_inicio"])
	return lista
