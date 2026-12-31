extends "res://tests/northpoint_window.gd"
## Separate from the natural movie. Freeze the same empty forecourt for the two portraits.
var graphical := DisplayServer.get_name() != "headless"

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="):
			captures = arg.trim_prefix("--capture-dir=")
			DirAccess.make_dir_recursive_absolute(captures)
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(540, 960)
	root.borderless = true
	root.position = Vector2i.ZERO
	for mode in ["fast", "reduced", "compare"]:
		save_path = "/tmp/hbt-new-light-%s-%d.cfg" % [mode, OS.get_process_id()]
		game = mount(AT)
		current_scene = game
		game.economy.preferences.auto_day = false
		game.choose_weather("clear")
		game.set_quality(1)
		game.set_look(game.lighting.Look.DAY)
		if mode == "reduced":
			game.set_language("en")
			game.toggle_power()
		step(.30)
		await settle_card()
		expect(matches("120") and not game.hud.serve.disabled and game.hud.upgrade.disabled, "ready " + mode)
		expect(game.station.marquee == null, "no light bar on level one")
		if mode == "reduced":
			await shot("en-ready")
		if mode == "fast":
			game.camera_rig.zoom_at(1.25, root.get_visible_rect().get_center())
		var zoom: float = game.camera_rig.zoom
		touch_twice(game.hud.serve)
		step(1.0)
		await settle_card()
		expect(game.hud.serve.disabled and game.hud.progress.value > .2 and game.hud.progress.value < .6, "real progress")
		expect(not game.tutorial.bubble.visible and game.tutorial.skip.is_visible_in_tree(), "single inline hint")
		if mode == "reduced":
			await shot("en-working")
		for tick in 50:
			step(.05)
			if not game.hud.upgrade.disabled:
				break
		expect(matches("155") and game.economy.customers == 1 and not game.hud.upgrade.disabled, "first affordable frame")
		if mode == "compare":
			step(1.26)
			await settle_card()
			var rig: Node = game.camera_rig
			# Only for the matched diagnostics. The movie never steers the camera.
			game.aim_camera(rig.target,rig.angle,7.97)
			await shot("poziom-1")
		elif mode == "reduced":
			await settle_card()
			await shot("en-paid")
		var before: Transform3D = game.camera.global_transform
		var size_before: float = game.camera.size
		touch_twice(game.hud.upgrade)
		expect(game.economy.level("fuel") == 2 and matches("0") and game.hud.upgrade.disabled, "one purchase " + mode)
		expect(is_instance_valid(game.station.marquee) and game.economy.capacity("fuel") == 1, "light bar with one bay")
		if mode == "fast":
			expect(game.camera_rig.film.is_empty() and game.camera_rig.adjusted and is_equal_approx(game.camera_rig.zoom, zoom),
				"manual zoom preserved through sale and purchase")
			if game.motion_enabled():
				expect(game.station.illumination.get_shader_parameter("gain") < 1.0, "new lamps react on purchase")
		if mode == "reduced":
			expect(not game.motion_enabled() and is_equal_approx(game.station.illumination.get_shader_parameter("gain"), 1.0), "static lights")
		var holds := true
		for i in 28:
			await process_frame
			holds = holds and matches("0") and game.hud.upgrade.disabled
		if game.motion_enabled():
			expect(is_equal_approx(game.station.illumination.get_shader_parameter("gain"), 1.0), "lamps settle")
		expect(holds, "no stale count animation " + mode)
		if mode == "compare":
			game.aim_camera(before.origin - game.camera_rig.angle,game.camera_rig.angle,size_before)
			expect(before.is_equal_approx(game.camera.global_transform) and is_equal_approx(size_before,game.camera.size), "matched camera")
			print("paired view ",before," width ",size_before)
			await shot("poziom-2")
			game.set_look(game.lighting.Look.NIGHT)
			await settle_card()
			await shot("poziom-2-noc")
		game.economy.checkpoint()
		game.free()
		await process_frame
		game = mount(AT)
		current_scene = game
		await settle_card()
		expect(game.economy.level("fuel") == 2 and matches("0") and is_instance_valid(game.station.marquee), "restored light and wallet")
		if mode == "reduced":
			await shot("en-reload")
		game.free()
		clean_save(save_path)
		await process_frame
	root.get_node("RouteAudio").shut_down()
	await create_timer(.14).timeout
	result("Northpoint first upgrade")

func matches(expected: String) -> bool:
	return game.economy.amount("cash").decimal() == expected and game.hud.shown_cash.decimal() == expected \
		and game.hud.cash.text == game.money(game.economy.amount("cash"))

func touch_twice(button: Button) -> void:
	for tap in 2:
		for down in [true, false]:
			var event := InputEventScreenTouch.new()
			event.pressed = down
			event.position = button.get_global_rect().get_center()
			root.push_input(event,true)

func settle_card() -> void:
	for i in 5:
		await process_frame

func shot(name: String) -> void:
	if not graphical or captures.is_empty():
		return
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png(captures.path_join(name + ".png")) == OK, name)
