extends SceneTree
## Movie Maker, 20 fps. Only the save path is injected. Gameplay runs on its own clock.
const Front = preload("res://scenes/ui/front_gate.tscn")
const FPS := 20
var out := ""
var events: Dictionary = {}
var frame := 0
var inconsistent := 0

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="):
			out = arg.trim_prefix("--capture-dir=")
	run.call_deferred()

func tap(item: Button) -> void:
	var point := item.get_global_rect().get_center()
	for state in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = point
		touch.pressed = state
		root.push_input(touch, true)

func note(key: String) -> void:
	events[key] = frame
	print(key, " frame ", frame, "  ", frame / float(FPS), "s")

func photo(key: String) -> void:
	if root.get_texture().get_image().save_png(out.path_join(key + ".png")) != OK:
		push_error("Missing photo: " + key)

func run() -> void:
	if out.is_empty() or DisplayServer.get_name() == "headless":
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out)
	var path := "/tmp/hbt-new-shift-%d.cfg" % OS.get_process_id()
	var log := FileAccess.open(out.path_join("frames.csv"), FileAccess.WRITE)
	log.store_line("frame,seconds,cash,shown,upgrade_enabled,serve_enabled,customers,level")
	var title := Front.instantiate()
	title.profile_path = path
	root.add_child(title)
	current_scene = title
	var passed := false
	var game: Node
	for i in 650:
		frame = i
		if i == 16:
			note("play")
			tap(title.play)
		if current_scene is Node3D:
			game = current_scene
			if not events.has("world"):
				note("world")
				print("default ",root.size," tier ",game.render_quality, " auto ",game.economy.preferences.quality_auto,
					" spawning ", game.traffic.dispatch.spawning, " scale ", root.scaling_3d_scale)
			if not events.has("ready") and not game.hud.serve.disabled:
				note("ready")
				print("First vehicle ",game.traffic.dispatch.visit_at("fuel", 0).client.model)
			if frame == events.get("ready",-100) + 18:
				note("fuel")
				tap(game.hud.serve)
			if frame == events.get("paid",-100) + 22:
				note("upgrade")
				tap(game.hud.upgrade)
			if frame == events.get("second",-100) + 16:
				note("fuel2")
				tap(game.hud.serve)
		await RenderingServer.frame_post_draw
		if is_instance_valid(game):
			var count: int = game.economy.customers
			var amount: String = game.economy.amount("cash").decimal()
			var shown: String = game.hud.shown_cash.decimal()
			var buy: bool = not game.hud.upgrade.disabled
			var serve: bool = not game.hud.serve.disabled
			var level: int = game.economy.level("fuel")
			log.store_csv_line(PackedStringArray([str(frame),str(frame/float(FPS)),amount,shown,str(buy),str(serve),str(count),str(level)]))
			if count == 1 and (buy or level == 2) and amount != shown:
				inconsistent += 1
			if frame == events.get("ready",-100) + 10:
				photo("01-start")
			if frame == events.get("fuel",-100) + 30:
				photo("02-tankowanie")
			if count == 1 and not events.has("paid"):
				note("paid")
				photo("03-zaplata")
			if frame == events.get("paid",-100) + 4:
				photo("04-saldo")
			if frame == events.get("upgrade",-100) + 8:
				photo("05-ulepszenie")
			if frame == events.get("upgrade",-100) + 25:
				photo("06-poziom2")
			if count == 1 and serve and not events.has("second"):
				note("second")
				print("Next vehicle ",game.traffic.dispatch.visit_at("fuel", 0).client.model)
				photo("07-klient")
			if frame == events.get("fuel2",-100) + 21:
				photo("08-obsluga")
			if count == 2 and not events.has("paid2"):
				note("paid2")
				photo("09-zaplata")
			if frame == events.get("paid2",-100) + 15:
				passed = level == 2 and game.traffic.dispatch.spawning and game.economy.storage.path == path
				break
		await process_frame
	log.close()
	print("Mismatched frames: ", inconsistent, ". Events: ", events)
	var report := FileAccess.open(out.path_join("events.json"), FileAccess.WRITE)
	report.store_line(JSON.stringify({"fps":FPS,"events":events,"mismatches":inconsistent}))
	report.close()
	await process_frame
	root.get_node("RouteAudio").shut_down()
	if is_instance_valid(game):
		game.free()
	for suffix in ["", ".backup", ".tmp", ".backup.tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)
	quit(0 if passed and (inconsistent == 0 or "--baseline" in OS.get_cmdline_user_args()) else 1)
