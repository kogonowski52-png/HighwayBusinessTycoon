extends "res://tests/northpoint_shift_profile.gd"
## Deterministic QA profile. Only setup and arrivals are scripted. Dispatch owns
## reservations, movement, service clocks, payment and release.
const Routes = preload("res://data/economy/routes.gd")
var record_views := "--bench" not in OS.get_cmdline_user_args()
var traffic: HbtDispatch
var store: HbtEconomy
var views := {}

func mount(at: int) -> Node3D:
	var world := super.mount(at)
	world.traffic.dispatch.spawning = false
	return world

func setup_services() -> void:
	store = game.economy
	traffic = game.traffic.dispatch
	traffic.spawning = false
	game.skip_tutorial()
	store.credit("cash", HbtAmount.from(5000000))
	store.buy_levels("fuel", 2)
	game.select_site("parking")
	step(.2)

func frame_bay(id: String) -> void:
	var park := id == "parking"
	var offset := Vector3(-4.3, 12.9, 25) if park else Vector3(1.12, 6.65, 25)
	var width := 9.55 if park else 7.72
	var point := Vector3(-16.54, 1.12, -.83) if park else Vector3(11.47, 1.91, -6.50)
	game.aim_camera(point - Basis.looking_at(-offset).y * width * .217, offset, width)

func admit_car(id: String, model: String, wait := true) -> HbtVisit:
	var ticket := traffic.try_admit("local", id, model)
	expect(ticket != null, "admit "+id)
	if ticket and wait:
		for i in 480:
			step(.05)
			if ticket.phase == Phase.READY:
				break
		expect(ticket.phase == Phase.READY and ticket.service == id,"arrived at "+id)
	return ticket

func update_until(ticket: HbtVisit, progress: float) -> void:
	for i in 200:
		if ticket.phase != Phase.WORKING or ticket.progress() >= progress:
			return
		step(.05)

func shot(id: String, benchmark := false) -> void:
	if "--detail" in OS.get_cmdline_user_args() and id not in [
			"parking-service","wash-service","parking-full","wash-double","wide"]:
		return
	if not record_views and not benchmark:
		return
	await settle()
	if id.ends_with("-player"):
		var rig: Node = game.camera_rig
		game.aim_camera(rig.target, rig.angle, rig.zoom)
	elif id != "wide":
		frame_bay(game.selected)
	# Flush the immediate camera change before sampling the viewport.
	game.update_scene(0.0)
	await process_frame
	await process_frame
	var active := []
	for v: HbtVisit in traffic.live.values():
		if v.service in ["parking","wash"]:
			active.append([v.service, v.bay, v.number, v.client.model, v.client.paint, v.phase, v.progress(), str(v.location), v.walked, v.paid])
	views[id] = {"camera":str(game.camera.transform),"size":str(root.size),"width":game.camera.size,
		"clock":store.clock,"quality":game.render_quality,"scale":root.scaling_3d_scale,"seed":game.seed_override,
		"weather":game.weather.weather,"light":game.lighting.current,"lang":store.language,
		"cash":store.amount("cash").decimal(),"levels":[store.level("parking"), store.level("wash")],"active":active}
	print(id," ", active)
	if record_views:
		RenderingServer.force_draw(false)
		expect(root.get_texture().get_image().save_png(captures.path_join(id+".png")) == OK, id)
	else:
		await sample_services(id)

func sample_services(id: String) -> void:
	var times: Array[float] = []
	var calls: Array[int] = []
	for i in 10:
		await RenderingServer.frame_post_draw
	var last := Time.get_ticks_usec()
	for i in 40:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append((now - last) * .001)
		calls.append(root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		last = now
	stats[id] = {"samples_ms":times.duplicate(),"samples_draws":calls.duplicate(),
		"mib":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0}
	times.sort()
	calls.sort()
	stats[id].p95_ms = times[37]
	stats[id].draws = calls[20]
	print(id," p95 ", times[37]," draws ", calls[20]," MiB ", stats[id].mib)

func first_customer(_tier: int, _preview: bool) -> void:
	setup_services()
	for site: String in ["parking","wash"]:
		game.select_site(site)
		frame_bay(site)
		await shot(site+"-locked")
		store.credit("reputation", HbtAmount.from(9 if site=="parking" else 14))
		store.touch()
		expect(store.construction_quote(site).ready,"real gate "+site)
		await shot(site+"-ready")
		expect(store.unlock(site),"purchase "+site)
		await shot(site+"-open")
		var v := admit_car(site,"sprint" if site == "parking" else "coast", false)
		for i in 600:
			step(.05)
			if v.phase == Phase.APPROACH and v.location.distance_to(Routes.position_of(site, 0)) < 2.46:
				break
		await shot(site+"-arriving")
		for i in 120:
			step(.05)
			if v.phase == Phase.READY:
				break
		expect(v.phase == Phase.READY,"ready "+site)
		step(1.3 if site=="parking" else .25)
		await shot(site+"-stopped")
		expect(traffic.start_manual(site),"manual "+site)
		update_until(v, .12)
		await shot(site+"-start")
		update_until(v, .44)
		await shot(site+"-service", site=="wash")
		if record_views:
			game.frame_camera()

			await shot(site+"-player")
			frame_bay(site)
			game.set_look(game.lighting.Look.NIGHT)
			await shot(site+"-night")
			game.set_look(game.lighting.Look.DAY)
			game.choose_weather("rain")
			await shot(site+"-rain")
			game.choose_weather("clear")
		update_until(v, .735)
		await shot(site+"-rinse")
		update_until(v, .924)
		await shot(site+"-finish")
		for i in 200:
			step(.05)
			if v.phase == Phase.DEPART:
				break
		step(.15)
		expect(v.paid and v.phase == Phase.DEPART,"reverse "+site)
		await shot(site+"-reverse")
		step(9)
		expect(traffic.visit_at(site, 0) == null and traffic.consistent(),"released "+site)
		await shot(site+"-clear")
	game.select_site("parking")
	store.buy_levels("parking", 43)
	store.buy_levels("wash", 24)
	expect(store.level("parking") == 44 and store.level("wash") == 25,"capacity levels")
	frame_bay("parking")
	for model in ["sprint","loop","pine"]:
		admit_car("parking", model)
	step(2)
	expect(traffic.bays.parking.size() == 3,"all three cars")
	traffic.start_manual("parking")
	step(.80)
	await shot("parking-full", true)
	game.select_site("wash")
	frame_bay("wash")
	var primary := admit_car("wash","sprint")
	var secondary := admit_car("wash","pine")
	expect(primary.bay == 0 and secondary.bay == 1,"two bays")
	traffic.start_manual("wash")
	step(.66)
	traffic.start_manual("wash")
	step(.86)
	expect(primary.phase == Phase.WORKING and secondary.phase == Phase.WORKING,"overlap")
	await shot("wash-double")
	game.aim_camera(Vector3(-2.451511, -1.227009, .225725), OFFSET, 38.43535)
	await shot("wide", true)
	if record_views:
		game.set_language("en")
		root.size = Vector2i(540, 1200)
		await settle()
		frame_bay("wash")
		await shot("tall")
		game.toggle_power()
		step(.05)
		await shot("reduced")
		expect(not game.motion_enabled(),"reduced")
	for key in ["views","benchmark"]:
		var file := FileAccess.open(captures.path_join(key+".json"), FileAccess.WRITE)
		file.store_line(JSON.stringify(views if key=="views" else stats,"  "))
