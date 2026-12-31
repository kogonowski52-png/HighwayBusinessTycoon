extends SceneTree
## Full shift on a new profile. No clock, traffic, camera, balance or quality overrides.
const Front = preload("res://scenes/ui/front_gate.tscn")
const FPS := 15
var out := ""
var game: Node
var log_file: FileAccess
var frame := 0
var action := ""
var shots := {}
var stage := 0
var next := 12
var offer_at := -1
var checks := {}
var headless := DisplayServer.get_name() == "headless"

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="):
			out = arg.trim_prefix("--capture-dir=")
	run.call_deferred()

func tap(item: Button, key: String, wait := 13) -> void:
	if not is_instance_valid(item) or not item.is_visible_in_tree() or item.disabled:
		print("Unavailable ",key)
		stage = -1
		return
	var point := item.get_global_rect().get_center()
	if game and game.operations.scroll.is_ancestor_of(item) and not game.operations.scroll.get_global_rect().has_point(point):
		game.operations.scroll.ensure_control_visible(item)
		next = frame + 8
		print("Reveal ", key)
		return
	action = key
	print(frame, " ",key, " ", item.text)
	for state in [true,false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = state
		root.push_input(event,true)
	next = frame + wait
	stage += 1

func snap(key: String) -> void:
	if shots.has(key) or headless:
		return
	shots[key] = frame
	if root.get_texture().get_image().save_png(out.path_join(key+".png")) != OK:
		push_error(key)

func play_shift() -> void:
	var hud: CanvasLayer = game.hud
	var menu: CanvasLayer = game.operations
	var store: HbtEconomy = game.economy
	match stage:
		1:
			if not hud.serve.disabled:
				next = frame + 12
				stage = 2
		2: tap(hud.serve,"tankuj")
		3:
			if not hud.upgrade.disabled:
				next = frame + 12
				stage = 4
		4: tap(hud.upgrade,"ulepsz",21)
		5: tap(hud.pages.goals,"misje",19)
		6: tap(menu.tutorial_targets.get("first"),"pierwsza",17)
		7: tap(menu.tutorial_targets.get("upgrade"),"druga",11)
		8:
			if menu.modal_open():
				tap(menu.back,"powrot")
			else:
				stage += 1
		9: tap(hud.pages.team,"ekipa",21)
		10: tap(menu.tutorial_targets.get("hire"),"zatrudnij",7)
		11:
			if menu.modal_open():
				tap(menu.back,"zamknij",6)
			else:
				stage += 1
		12:
			if not store.holding().empty():
				next = frame + 13
				stage = 13
		13: tap(hud.income,"utarg",14)
		14:
			if store.construction_quote("market").ready:
				if offer_at == -1:
					offer_at = frame
					next = frame + FPS
				else:
					tap(hud.pages.sites, "buduj", 25)
			elif not store.holding().empty():
				tap(hud.income,"kolejny utarg",12)
				stage = 14
		15: tap(menu.tutorial_targets.get("first_business"),"sklep",47)

func record() -> void:
	var e: HbtEconomy = game.economy
	var ticket: HbtVisit = game.traffic.dispatch.visit_at("fuel",0)
	var working := ticket != null and ticket.phase == HbtVisit.Phase.WORKING
	var rewards := ",".join(e.claimed.keys())
	log_file.store_csv_line(PackedStringArray([str(frame),str(frame/float(FPS)),str(mini(6,e.tutorial_step+1)),e.amount("cash").decimal(),
		e.holding().decimal(),e.amount("diamond").decimal(),rewards,str(e.customers),str(e.crew.fuel.size()),
		str(e.amount("reputation").decimal()),str(e.level("market")),action,str(ticket.worker if working else -1),game.hud.cash.text]))
	if stage == 2 and next-frame == 4:
		checks.ready = e.amount("cash").decimal() == "120" and not game.hud.serve.disabled
		snap("01-start")
	if stage == 4 and next-frame == 6:
		checks.payment = e.customers == 1 and e.amount("cash").decimal() == "155"
		snap("02-wyplata")
	if action == "ulepsz":
		checks.upgrade = e.level("fuel") == 2 and e.amount("cash").empty() and game.hud.shown_cash.empty()
	if stage == 11 and next - frame == 3:
		checks.rewards = e.claimed.has("first") and e.claimed.has("upgrade") and e.crew.fuel.size() == 1
	if stage == 11 and next-frame == 1:
		snap("06b-powitanie")
	if stage == 5 and next-frame == 5:
		snap("03-poziom2")
	if stage == 6 and next-frame == 5:
		snap("04-misje")
	if stage == 7 and next-frame == 4:
		snap("05-nagroda")
	if stage == 10 and next-frame == 4:
		snap("06-ekipa")
	if stage >= 11 and not game.operations.visible and working and ticket.worker >= 0 and ticket.progress() >= .5:
		checks.employee = not game.driver.visible and game.crew.performer(ticket).prop.visible and game.effects.hose[0].visible
		snap("07-praca")
	if stage == 13 and next-frame == 4:
		checks.till = not e.holding().empty() and game.hud.income.visible
		snap("08-kasa")
	if offer_at >= 0 and frame == offer_at + 10:
		snap("09b-plac")
	if stage == 14 and next-frame == 3:
		snap("09-portfel")
	if stage == 15 and next-frame == 5:
		snap("10-buduj")
	if stage == 16 and next-frame == 10:
		snap("11-sklep")

func run() -> void:
	if out.is_empty():
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out)
	var path := "/tmp/hbt-shift-%d.cfg" % OS.get_process_id()
	var title := Front.instantiate()
	title.profile_path = path
	root.add_child(title)
	current_scene = title
	log_file = FileAccess.open(out.path_join("frames.csv"), FileAccess.WRITE)
	log_file.store_line("frame,seconds,step,wallet,till,diamonds,rewards,clients,staff,reputation,market,action,worker,display")
	var passed := false
	for i in 6000:
		frame = i
		action = ""
		if current_scene is Node3D:
			if not game:
				print("World ",frame," at ",root.size," tier ",current_scene.render_quality,
					" spawning ",current_scene.traffic.dispatch.spawning, " scale ",root.scaling_3d_scale)
			game = current_scene
		if frame >= next:
			if stage == 0:
				tap(title.play,"graj",1)
			elif is_instance_valid(game):
				if stage == 16:
					var e: HbtEconomy = game.economy
					passed = e.tutorial_step == e.TUTORIAL_DONE and e.level("market") == 1 and e.crew.fuel.size() == 1 and game.traffic.dispatch.spawning
					print("Checks ", checks)
					passed = passed and checks.size() == 6 and not checks.values().has(false)
					break
				play_shift()
		if not headless:
			await RenderingServer.frame_post_draw
		if game:
			record()
			if stage < 0:
				snap("stop")
				break
		await process_frame
	log_file.close()
	print("Full shift ",passed," frame ",frame," stage ",stage," shots ",shots)
	root.get_node("RouteAudio").shut_down()
	if is_instance_valid(game):
		game.free()
	for suffix in ["", ".backup", ".tmp", ".backup.tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)
	quit(0 if passed else 1)
