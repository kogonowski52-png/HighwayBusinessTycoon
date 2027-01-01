extends "res://tests/northpoint_services.gd"
## Fixed, reproducible admissions. No edits to visit clocks or guest motion.
func prepare_counters() -> void:
	setup_services()
	store.credit("cash", HbtAmount.from(500000000))
	store.credit("reputation", HbtAmount.from(70))
	store.touch()
	for id: String in ["market","parking"]:
		expect(store.unlock(id),id)
		store.buy_levels(id,2)

func frame_bay(id: String, close := false) -> void:
	if id == "parking":
		super.frame_bay(id)
		return
	var diner := id == "restaurant"
	var offset := Vector3(-5.6,10.8,25) if diner else Vector3(1.6,12.25,25)
	var width := 8.86 if diner else 11.6
	var point := Vector3(-16.38,2.1,-7.41) if diner else Vector3(-7.66,2.15,-15.55)
	if close:
		point = Vector3(-17.72,1.15,-5.84) if diner else Vector3(-10.18,1.26,-14.53)
		offset = Vector3(-3.1,10.6,25) if diner else Vector3(1.82,11.86,25)
		width = 3.65
	game.aim_camera(point - Basis.looking_at(-offset).y * width * .217, offset, width)

func shot(id: String, benchmark := false) -> void:
	if "--detail" in OS.get_cmdline_user_args() and id not in [
			"restaurant-service","motel-service","restaurant-full","motel-full","restaurant-close","motel-close","restaurant-player","motel-player","motel-evening","wide"]:
		return
	if not record_views and not benchmark:
		return
	await settle()
	if id.ends_with("-player"):
		var rig: Node = game.camera_rig
		game.aim_camera(rig.target, rig.angle, rig.zoom)
	elif id != "wide":
		frame_bay(game.selected, id.ends_with("-close"))
	# Flush the immediate camera change before sampling the viewport.
	game.update_scene(0.0)
	await process_frame
	await process_frame
	var active := []
	for v: HbtVisit in traffic.live.values():
		if v.service in ["parking","restaurant","motel"]:
			active.append([v.service, v.bay, v.number, v.client.model, v.client.paint, v.phase, v.progress(), str(v.location), v.walked, v.paid])
	views[id] = {"camera":str(game.camera.transform),"size":str(root.size),"width":game.camera.size,
		"clock":store.clock,"quality":game.render_quality,"scale":root.scaling_3d_scale,"seed":game.seed_override,
		"weather":game.weather.weather,"light":game.lighting.current,"lang":store.language,
		"cash":store.amount("cash").decimal(),"levels":store.levels.duplicate(),"active":active}
	print(id," ", active)
	if record_views:
		RenderingServer.force_draw(false)
		expect(root.get_texture().get_image().save_png(captures.path_join(id+".png")) == OK, id)
	else:
		await sample_services(id)

func first_customer(_tier: int, _preview: bool) -> void:
	prepare_counters()
	for site: String in ["restaurant","motel"]:
		game.select_site(site)
		frame_bay(site)
		await shot(site+"-locked")
		expect(store.unlock(site),"purchase "+site)
		var v := admit_car(site,"sprint" if site == "restaurant" else "coast")
		step(.66)
		await shot(site+"-walking")
		expect(traffic.start_manual(site),"manual "+site)
		var work := store.duration(site,-1)
		while v.timer > work * .35:
			step(.05)
		await shot(site+"-service")
		await shot(site+"-close")
		if record_views:
			game.frame_camera()
			await shot(site+"-player")
			game.set_look(game.lighting.Look.EVENING)
			await shot(site+"-evening")
			game.set_look(game.lighting.Look.NIGHT)
			await shot(site+"-night")
			game.set_look(game.lighting.Look.DAY)
			game.choose_weather("rain")
			await shot(site+"-rain")
			game.choose_weather("clear")
		step(v.timer + .42)
		await shot(site+"-return")
		step(14)
		expect(v.paid and traffic.visit_at(site,0) == null,site+" cleared")
	for site: String in ["parking","restaurant","motel"]:
		game.select_site(site)
		var level: int = store.facilities[site].capacity_levels.back()
		store.buy_levels(site,level-store.level(site))
		expect(store.level(site)==level,site+" capacity")
		frame_bay(site)
		for index in store.capacity(site):
			admit_car(site,["sprint","loop","pine"][index])
		step(2 if site=="parking" else 3.6 if site=="restaurant" else 5.32)
		for index in (1 if site=="parking" else store.capacity(site)):
			expect(traffic.start_manual(site),"manual "+site)
			step(.12)
		step(.68 if site=="parking" else store.duration(site,-1)*.65-store.capacity(site)*.12)
		await shot(site+"-full",true)
	game.aim_camera(Vector3(-2.451511,-1.227009,.225725), OFFSET,38.43535)
	await shot("wide",true)
	if record_views:
		game.set_language("en")
		root.size = Vector2i(540,1200)
		await settle()
		frame_bay("motel")
		await shot("tall")
		game.toggle_power()
		step(.05)
		await shot("reduced")
		expect(not game.motion_enabled(),"reduced")
	for key in ["views","benchmark"]:
		var file := FileAccess.open(captures.path_join(key+".json"),FileAccess.WRITE)
		file.store_line(JSON.stringify(views if key=="views" else stats,"  "))
