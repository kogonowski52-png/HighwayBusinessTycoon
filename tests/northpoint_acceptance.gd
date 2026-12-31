extends "res://tests/mobile_input_window.gd"
## Real viewport input and save round trip on an isolated profile.
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="):
			captures = arg.trim_prefix("--capture-dir=")
			DirAccess.make_dir_recursive_absolute(captures)
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.borderless = true
	root.position = Vector2i.ZERO
	root.size = Vector2i(540,960)
	save_path = "/tmp/hbt-acceptance-%d.cfg" % OS.get_process_id()
	game = mount(WALL)
	current_scene = game
	game.set_quality(1)
	game.economy.preferences.auto_day = false
	game.choose_weather("clear")
	game.set_look(game.lighting.Look.DAY)
	game.set_language("en")
	var store: HbtEconomy = game.economy
	var dispatch: HbtDispatch = game.traffic.dispatch
	dispatch.spawning = false
	await settle()
	expect(not game.hud.serve.disabled and game.hud.upgrade.disabled, "unfunded English profile")
	await photo("01-en")
	await tap(game.hud.management_toggle)
	var point: Vector2 = game.camera.unproject_position(game.station.pump.position + Vector3.UP)
	touch(point, true)
	touch(point, false)
	await settle()
	expect(not game.hud.management_collapsed and not game.operations.modal_open(), "pump tap reopens its card")
	await tap(game.hud.serve)
	step(.45)
	expect(game.effects.hose[0].visible and store.customers == 0, "manual connection")
	game.set_look(game.lighting.Look.NIGHT)
	await photo("02-en-night")
	step(3)
	expect(store.customers == 1 and not game.hud.upgrade.disabled, "one actual sale across a light change")
	await tap(game.tutorial.skip)
	expect(store.tutorial_step == store.TUTORIAL_DONE, "tutorial skipped")
	game.set_language("pl")
	game.set_look(game.lighting.Look.DAY)
	store.credit("cash", HbtAmount.from("100000000000000000000000000000000"))
	store.credit("reputation", HbtAmount.from(175))
	await tap(game.hud.identity)
	await photo("03-location")
	expect(root.get_visible_rect().encloses(game.hud.tray.get_global_rect()), "location menu fits")
	await tap(game.hud.identity)
	for level in [1,2,3,4,5,14,15]:
		if level > 1:
			store.buy_levels("fuel", level - store.level("fuel"))
		game.select_site("fuel")
		await settle()
		expect(store.level("fuel") == level and game.campus.extra_islands.fuel[0].visible == (level >= 15), "bay threshold %d" % level)
		expect(game.station.canopy.scene_file_path.ends_with(game.station.SHELTERS[mini(level,5)-1] + ".glb"), "roof %d" % level)
		expect(is_instance_valid(game.station.marquee) == (level >= 2), "illuminated sign %d" % level)
		await photo("04-fuel-%03d" % level)
		if level in [1,2,5,14,15]:
			game.set_look(game.lighting.Look.NIGHT)
			await photo("04-night-%03d" % level)
			game.set_look(game.lighting.Look.DAY)
		if level == 14:
			await tap(game.hud.upgrade_preview)
			await photo("05-bays")
			await tap(game.operations.back)
	var first := dispatch.try_admit("local","fuel")
	for tick in 240:
		if not dispatch.guards.has("entry_car"):
			break
		step(.05)
	var second := dispatch.try_admit("local","fuel")
	for i in 560:
		step(.05)
		if first != null and second != null and first.phase == Phase.READY and second.phase == Phase.READY:
			break
	expect(first != null and second != null and first.bay != second.bay, "separate fuel reservations")
	await tap(game.hud.serve)
	await tap(game.hud.serve)
	step(.5)
	expect(game.effects.hose[0].visible and game.effects.second_hose[0].visible, "simultaneous nozzles")
	await photo("06-two-bays")
	step(8)
	expect(first != null and second != null and first.paid and second.paid and dispatch.consistent(), "both clients paid once")
	await tap(game.hud.upgrade_preview)
	await tap(game.operations.upgrade_counts[10])
	await tap(game.operations.tutorial_targets.upgrade_buy)
	await settle()
	expect(store.level("fuel") == 25, "buy ten")
	if not game.operations.modal_open():
		await tap(game.hud.upgrade_preview)
	await tap(game.operations.upgrade_counts[0])
	await tap(game.operations.tutorial_targets.upgrade_buy)
	await settle()
	expect(store.level("fuel") == 100 and not game.operations.tutorial_targets.has("upgrade_buy"), "MAX removes purchase")
	await photo("07-max")
	await tap(game.operations.back)
	await tap(game.hud.view)
	await tap(game.hud.pages.atlas)
	await photo("08-atlas")
	await tap(find_button(game.operations.rows, game.t("atlas_frontiers")))
	await photo("09-atlas")
	await tap(game.operations.back)
	await tap(game.hud.view)
	for page in ["sites","team","managers","shop_featured","free_rewards","fleet"]:
		game.open_page(page)
		await photo("10-" + page)
		game.operations.hide_page()
		await settle()
	store.checkpoint()
	var wallet := store.amount("cash").decimal()
	game.free()
	await process_frame
	game = mount(WALL)
	current_scene = game
	await settle()
	expect(game.economy.level("fuel") == 100 and game.economy.amount("cash").decimal() == wallet
		and game.economy.tutorial_step == store.TUTORIAL_DONE, "restart and wallet")
	game.free()
	root.get_node("RouteAudio").shut_down()
	await create_timer(.14).timeout
	clean_save(save_path)
	result("Northpoint acceptance")

func photo(id: String) -> void:
	if captures.is_empty():
		return
	await settle()
	await capture(id + ".png")
