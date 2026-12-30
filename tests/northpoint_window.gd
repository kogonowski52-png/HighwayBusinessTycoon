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
	root.size = Vector2i(540, 960)
	save_path = "/tmp/hbt-compare-%d.cfg" % OS.get_process_id()
	game = mount(AT)
	current_scene = game
	game.economy.preferences.auto_day = false
	game.choose_weather("clear")
	game.set_quality(1)
	game.set_look(game.lighting.Look.DAY)
	step(.3)
	await take("01-start")
	if "--quick" not in args:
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
