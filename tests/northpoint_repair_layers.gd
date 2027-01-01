extends "res://tests/northpoint_repair.gd"
## Optional frozen-scene attribution. Buildings keep occluding their background.
## For each view the starting state is restored after every single change.
func sample_services(id: String) -> void:
	var args := OS.get_cmdline_user_args()
	if "--all-views" not in args and "--"+id not in args:
		return
	await super.sample_services(id+"-complete")
	var visible: Array[Node3D] = []
	for prop: Node3D in game.campus.interiors:
		if prop.visible:
			visible.append(prop)
			prop.hide()
	if not visible.is_empty():
		await super.sample_services(id+"-no-interior")
	for prop in visible:
		prop.show()
	visible.clear()
	for person: Node3D in game.crew.get_children():
		if person.visible:
			visible.append(person)
			person.hide()
	await super.sample_services(id+"-no-actors")
	for person in visible:
		person.show()
	var sun: DirectionalLight3D = game.lighting.sun
	var shadows := sun.shadow_enabled
	sun.shadow_enabled = false
	await super.sample_services(id+"-no-sun-shadows")
	sun.shadow_enabled = shadows
	# CPU-only cost of sampling the active repair actors. Don't advance
	# Dispatch or draw a frame during the loop.
	var samples: Array[float] = []
	for i in 210:
		var start := Time.get_ticks_usec()
		game.crew.show_repairs(traffic,game.traffic.vehicles,game.camera.size)
		if i >= 10:
			samples.append((Time.get_ticks_usec()-start)*.001)
	stats[id+"-animation-cpu"] = {"samples_ms":samples.duplicate(), "active":game.crew.repairs.size()}
	samples.sort()
	stats[id+"-animation-cpu"].p95_ms = samples[189]
	print(id, " active ",game.crew.repairs.size()," CPU animation p95 ",samples[189])
