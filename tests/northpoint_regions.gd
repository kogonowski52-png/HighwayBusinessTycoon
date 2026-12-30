extends "res://tests/northpoint_window.gd"
## Follow unlock rules, compare the supplied PL/EN service catalogue, render the actual scenes.
var manifest := {}
var photographed := 0

func run() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--capture-dir="):
			captures = arg.trim_prefix("--capture-dir=")
		if arg.begins_with("--manifest="):
			read_catalogue(arg.trim_prefix("--manifest="))
	if not captures.is_empty():
		DirAccess.make_dir_recursive_absolute(captures)
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.borderless = true
	root.position = Vector2i.ZERO
	root.size = Vector2i(450, 800)
	save_path = "/tmp/hbt-region-%d.cfg" % OS.get_process_id()
	var world := HbtCampaign.new(HbtEconomy.new())
	world.storage.path = save_path
	world.restore(AT)
	var total := 0
	for region: String in ATLAS.DESTINATIONS:
		if region != "north":
			expect(world.travel(region) == OK, "unlock " + region)
		var site := world.current()
		site.finish_tutorial()
		site.preferences.auto_day = false
		site.preferences.weather = "clear"
		var render := not captures.is_empty() and ("--samples" not in args or region in ["metro", "desert"])
		if render:
			var scene := load(ATLAS.DESTINATIONS[region].scene) as PackedScene
			game = scene.instantiate()
			game.campaign = world
			game.seed_override = 68427
			game.wall_override = AT
			root.add_child(game)
			game.set_physics_process(false)
			current_scene = game
			game.set_quality(1)
			game.choose_weather("clear")
			await pair(region + "-1-start")
		site.credit("cash", HbtAmount.from("100000000075000"))
		site.credit("reputation", HbtAmount.from(180))
		site.buy_levels("fuel", 24)
		for pass_index in 3:
			for id: String in site.facilities:
				if site.level(id) == 0 and site.unlock(id):
					site.buy_levels(id, 20)
		for id: String in site.facilities:
			total += 1
			var key := region + "/" + id
			var service: HbtService = site.facilities[id]
			if not manifest.is_empty():
				expect(manifest.has(key) and manifest[key] == [service.name_pl, service.name_en], "catalogue " + key)
			expect(site.level(id) > 0 and site.capacity(id) > 0, "open " + key)
			site.hire(id)
			if render:
				game.select_site(id)
				expect(game.selected == id and game.camera_rig.target.is_finite(), "camera " + key)
		if render:
			step(10)
			game.select_site("fuel")
			game.toggle_view()
			await pair(region + "-2-campus")
			expect(game.traffic.dispatch.consistent(), "traffic " + region)
			game.free()
			await process_frame
		print(region, " services=", site.facilities.size())
	expect(total == 84 and (manifest.is_empty() or total == manifest.size()), "84 services")
	expect(world.travel("north") == OK and world.current().district == "north", "return to Northpoint")
	print("PNG: ", photographed)
	root.get_node("RouteAudio").shut_down()
	await create_timer(.14).timeout
	clean_save(save_path)
	result("Regional tour")

func read_catalogue(file_name: String) -> void:
	var file := FileAccess.open(file_name, FileAccess.READ)
	if file == null:
		expect(false, "open provided manifest")
		return
	file.get_csv_line(";")
	while not file.eof_reached():
		var row := file.get_csv_line(";")
		if row.size() == 8:
			var key := row[0] + "/" + row[3]
			expect(FileAccess.file_exists("res://" + row[6]) and not manifest.has(key), "source " + key)
			manifest[key] = [row[4],row[5]]

func pair(prefix: String) -> void:
	game.set_look(game.lighting.Look.DAY)
	await take(prefix + "-day")
	game.set_look(game.lighting.Look.NIGHT)
	await take(prefix + "-night")
	photographed += 2
