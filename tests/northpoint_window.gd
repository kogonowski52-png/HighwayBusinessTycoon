extends "res://tests/publishing_listing_window.gd"
## Deterministic gameplay states shared by the before / after runs.

func run() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--capture-dir="):
			captures = arg.trim_prefix("--capture-dir=")
	if captures.is_empty() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(captures)
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.borderless = true
	root.position = Vector2i.ZERO
	var hd := "--high" in args
	root.size = Vector2i(1080, 1920) if hd else Vector2i(540, 960)
	save_path = "/tmp/hbt-compare-%d.cfg" % OS.get_process_id()
	game = mount(AT)
	current_scene = game
	game.economy.preferences.auto_day = false
	game.choose_weather("clear")
	game.set_quality(2 if hd else 1)
	game.set_look(game.lighting.Look.DAY)
	step(.3)
	if "--comfort" in args:
		await comfort()
	elif "--customer" in args:
		await first_customer(2 if hd else 1, "--quick" in args)
	else:
		await take("01-start")
	if "--quick" not in args and "--customer" not in args and "--comfort" not in args:
		develop_site(24)
		step(16)
		game.select_site("fuel")
		await take("02-stacja")
		game.toggle_view()
		await take("03-panorama")
		game.toggle_view()
		game.set_look(game.lighting.Look.NIGHT)
		await take("04-noc")
		if "--bench" in args:
			await benchmark()
	game.free()
	root.get_node("RouteAudio").shut_down()
	await create_timer(.18).timeout
	clean_save(save_path)
	result("Northpoint")

func take(id: String) -> void:
	game.frame_camera()
	var rig: Node = game.camera_rig
	game.aim_camera(rig.target, rig.angle, rig.zoom)
	for frame in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var pixels := root.get_texture().get_image()
	expect(pixels.save_png(captures.path_join(id + ".png")) == OK, id)

func benchmark() -> void:
	root.size = Vector2i(360, 640)
	game.set_look(game.lighting.Look.DAY)
	for frame in 12:
		await process_frame
	game.aim_camera(Vector3(0, .6, -.9), Vector3(15.3, 34.7, 31.5), 22.6)
	game.set_physics_process(true)
	for frame in 12:
		await RenderingServer.frame_post_draw
	var times: Array[float] = []
	var calls: Array[int] = []
	var start := Time.get_ticks_usec()
	var prev := start
	while prev - start < 60000000:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append((now - prev) * .001)
		calls.append(root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		prev = now
	times.sort()
	calls.sort()
	var n := times.size()
	var stats := {"frames":n, "median_fps":1000.0/times[n/2], "p95_ms":times[ceili(.95*n)-1],
		"median_draws":calls[n/2], "memory_static_mib":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0}
	print(stats)
	var file := FileAccess.open(captures.path_join("benchmark.json"), FileAccess.WRITE)
	file.store_line(JSON.stringify(stats))

# Both presets retain the same game state and the same logical viewport.
func first_customer(tier: int, preview: bool) -> void:
	var traffic: HbtDispatch = game.traffic.dispatch
	var visit: HbtVisit = traffic.visit_at("fuel", 0)
	var car: Node3D = game.traffic.vehicles[visit.number]
	expect(visit.client.model == "sprint" and car.model_id == "sprint" and visit.client.paint == 0, "yellow Sprint")
	print("car ", car.model_id, " ", car.chassis_art.scene_file_path, " ", car.global_position, " yaw ", car.rotation.y, " driver ", game.driver.global_position)
	await take("01-start")
	var stats := {"size":str(root.size), "tier":tier, "scale":root.scaling_3d_scale, "msaa":root.msaa_3d,
		"camera":str(game.camera.transform), "width":game.camera.size, "model":car.model_id}
	print(stats)
	expect(is_equal_approx(root.scaling_3d_scale, .88 if tier == 1 else 1.0), "3D resolution")
	expect(root.msaa_3d == (Viewport.MSAA_DISABLED if tier == 1 else Viewport.MSAA_2X), "MSAA")
	if not preview:
		await detail("04-auto", car.global_position + Vector3.UP * .68, Vector3(-16, 12, 22), 3.84)
		await detail("05-klient", game.driver.global_position + Vector3.UP * 1.12, Vector3(-13.8, 10.1, 25), 2.32)
		game.frame_camera()
		var rig: Node = game.camera_rig
		game.aim_camera(rig.target, rig.angle, rig.zoom)
		for frame in 8:
			await process_frame
	click(game.hud.serve)
	step(.85)
	expect(game.effects.hose[0].visible and game.economy.customers == 0, "manual connection")
	print("socket ",game.station.hose_anchor()," grip ",game.driver.prop.global_position)
	await take("02-tankowanie")
	if preview:
		return
	var times: Array[float] = []
	var calls: Array[int] = []
	for frame in 10:
		await RenderingServer.frame_post_draw
	var last := Time.get_ticks_usec()
	for frame in 72:
		game.tick_game(1.0 / 60.0)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append((now - last) * .001)
		calls.append(root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		last = now
	times.sort()
	calls.sort()
	stats.merge({"frames":times.size(),"median_fps":1000.0/times[36],"p95_ms":times[68],
		"median_draws":calls[36],"memory_static_mib":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0})
	var file := FileAccess.open(captures.path_join("benchmark.json"), FileAccess.WRITE)
	file.store_line(JSON.stringify(stats))
	file.close()
	print(stats)
	for tick in 60:
		if game.economy.customers == 1:
			break
		step(.05)
	step(.15)
	expect(game.economy.customers == 1 and not game.hud.upgrade.disabled, "single payment")
	await take("03-zaplata")
	game.set_look(game.lighting.Look.NIGHT)
	await take("06-noc")

func detail(id: String, center: Vector3, offset: Vector3, width: float) -> void:
	game.hud.hide()
	game.tutorial.stage.hide()
	game.aim_camera(center, offset, width)
	for frame in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png(captures.path_join(id + ".png")) == OK, id)
	game.hud.show()
	game.tutorial.stage.show()

# Low power disables both the camera tween and the movement into the filling pose.
func comfort() -> void:
	var rig: Node = game.camera_rig
	game.set_look(game.lighting.Look.NIGHT)
	await take("01-noc")
	game.toggle_power()
	game.frame_camera()
	expect(not game.motion_enabled() and game.render_quality == 0, "power saver")
	expect(is_equal_approx(game.camera.size, rig.zoom), "snap to frame")
	click(game.hud.serve)
	step(.1)
	expect(game.effects.hose[0].visible and game.driver.position.is_equal_approx(Vector3(3.04, 0, 2.76)), "no slide")
	await take("02-tankowanie")
	var start: float = rig.zoom
	rig.zoom_at(1.48, root.get_visible_rect().get_center())
	var adjusted: float = rig.zoom
	step(3)
	for frame in 6:
		await process_frame
	print("before purchase ", game.hud.upgrade.disabled, " ", game.economy.customers, " ", rig.adjusted, " ", rig.zoom)
	click(game.hud.upgrade)
	step(.2)
	print("after purchase ", game.economy.level("fuel"), " ", rig.adjusted," ", rig.zoom, " requested ", adjusted)
	expect(game.economy.level("fuel") == 2 and rig.adjusted and adjusted > start and is_equal_approx(adjusted, rig.zoom), "manual zoom survives upgrade")
