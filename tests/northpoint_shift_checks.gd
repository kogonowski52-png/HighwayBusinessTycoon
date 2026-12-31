extends "res://tests/northpoint_upgrade.gd"
## Isolated profiles. Exercise both claim orders and a hire during a manual job.
const SAFE := Vector4(26, 74, 30, 58)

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
	for language: String in ["pl", "en"]:
		save_path = "/tmp/hbt-first-shift-%d-%s.cfg" % [OS.get_process_id(), language]
		await exercise(language)
		game.free()
		clean_save(save_path)
		await process_frame
	root.get_node("RouteAudio").shut_down()
	await create_timer(.14).timeout
	result("Northpoint first shift")

func restore(stage: int) -> void:
	var stamp := AT
	if is_instance_valid(game):
		stamp = game.economy.clock
		game.economy.checkpoint()
		game.free()
		await process_frame
	game = mount(stamp)
	current_scene = game
	game.set_quality(1)
	step(.1)
	await settle_card()
	game.hud.apply_safe(SAFE)
	game.frame_camera()
	game.operations.apply_layout()
	await settle_card()
	expect(game.economy.tutorial_step == stage, "restored step %d" % (stage+1))
	if stage < 6:
		expect(game.hud.shift_step.is_visible_in_tree() and game.hud.shift_step.text.contains("%d/6" % (stage+1)), "correct resumed hint")
		expect(game.tutorial.skip.is_visible_in_tree(), "skip still available")

func touch(point: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = down
	event.position = point
	root.push_input(event, true)

func press_button(button: Button, twice := false) -> void:
	if not is_instance_valid(button) or not button.is_visible_in_tree() or button.disabled:
		expect(false, "unavailable action")
		return
	var point := button.get_global_rect().get_center()
	for repeat in (2 if twice else 1):
		touch(point, true)
		touch(point, false)
	await settle_card()

func check_offer(key: String) -> void:
	var button: Button = game.operations.tutorial_targets.get(key)
	expect(is_instance_valid(button), key + " target")
	if not is_instance_valid(button):
		return
	for height in [960,1200]:
		root.size = Vector2i(540,height)
		await settle_card()
		game.hud.apply_safe(SAFE)
		game.frame_camera()
		game.operations.apply_layout()
		await settle_card()
		var rect := button.get_global_rect()
		var safe := root.get_visible_rect().grow_individual(-SAFE.x,-SAFE.y,-SAFE.z,-SAFE.w)
		expect(safe.encloses(rect) and game.operations.scroll.get_global_rect().encloses(rect), key + " safe " + str(height))
		expect(not game.tutorial.bubble.get_global_rect().intersects(rect) and safe.encloses(game.tutorial.skip.get_global_rect()), "bubble clear")
		await shot("%s-%d-%s" % [game.economy.language, height, key])

func back() -> void:
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle_card()
	expect(not game.operations.visible, "system Back")

func exercise(language: String) -> void:
	root.size = Vector2i(540,960)
	await restore(0)
	var manual := language == "en"
	game.set_language(language)
	if not manual:
		game.toggle_power()
	await press_button(game.hud.serve)
	step(3)
	expect(matches("155"), "first sale")
	await press_button(game.hud.upgrade)
	expect(matches("0"), "upgrade")
	for i in 500:
		step(.05)
		if not game.hud.serve.disabled:
			break
	expect(not game.hud.serve.disabled and game.tutorial.control_for(2) == game.hud.pages.goals, "Tankuj and Misje both available")
	await press_button(game.hud.management_toggle)
	expect(game.tutorial.bubble.visible and game.tutorial.instruction.text.contains(game.hud.pages.goals.text), "collapsed missions")
	await press_button(game.hud.pages.goals)
	var first := "upgrade" if manual else "first"
	var second := "first" if manual else "upgrade"
	await check_offer(first)
	var button: Button = game.operations.tutorial_targets[first]
	var origin := button.get_global_rect().get_center()
	touch(origin, true)
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(0,-183)
	drag.position = origin + drag.relative
	root.push_input(drag, true)
	touch(drag.position, false)
	expect(game.operations.scroll.scroll_vertical > 0 and game.economy.claimed.is_empty(), "drag across reward never claims")
	await back()
	await press_button(game.hud.pages.goals)
	await press_button(game.operations.tutorial_targets[first], true)
	var balance := "65" if manual else "40"
	expect(matches(balance) and game.economy.claimed.size() == 1, "one reward per double tap")
	await restore(2)
	expect(matches(balance), "one reward persists")
	await press_button(game.hud.pages.goals)
	expect(game.tutorial.control_for(2) == game.operations.tutorial_targets[second] and game.operations.tutorial_targets[first].disabled, "highlight remaining only")
	await press_button(game.operations.tutorial_targets[second], true)
	expect(matches("105") and game.economy.amount("diamond").decimal() == "2" and game.tutorial.control_for(3) == game.operations.back, "both claims and exit")
	await restore(3)
	await press_button(game.hud.management_toggle)
	expect(game.tutorial.instruction.text.contains(game.hud.pages.team.text), "collapsed crew")
	await press_button(game.hud.management_toggle)
	if manual:
		for i in 700:
			step(.05)
			if not game.hud.serve.disabled:
				break
		await press_button(game.hud.serve)
		step(.2)
	await press_button(game.hud.pages.team)
	await check_offer("hire")
	await press_button(game.operations.tutorial_targets.hire, true)
	var store: HbtEconomy = game.economy
	expect(matches("15") and store.crew.fuel.size() == 1 and not game.operations.modal_open(), "one hire and one cost")
	var actor: Node3D = game.crew.staff.fuel[0]
	expect(actor.north_attendant and actor.prop.bone_name == "hand_l", "north rig")
	expect((game.crew.welcome_left > 0) == game.motion_enabled(), "welcome respects motion")
	if manual:
		var job: HbtVisit = game.traffic.dispatch.visit_at("fuel",0)
		step(.85)
		expect(job and job.worker == -1 and game.driver.prop.visible and not actor.prop.visible and game.effects.hose[0].visible, "manual job keeps its single nozzle")
		await shot("manual-hire")
		step(2.8)
		expect(job and job.paid and store.customers == 2 and store.holding().empty() and store.amount("cash").compare(HbtAmount.from(15).plus(job.invoice)) == 0, "manual payment once")
	await restore(4)
	store = game.economy
	expect(game.crew.welcome_left == 0 and store.crew.fuel.size() == 1 and store.holding().empty(), "no second welcome or payment")
	var wallet := store.amount("cash")
	var clients := store.customers
	var connected := false
	for i in 900:
		step(.05)
		if not store.holding().empty():
			break
		if game.crew.staff.fuel[0].prop.visible and game.effects.hose[0].visible and not game.driver.visible:
			connected = true
	var till := store.holding()
	expect(connected and store.customers == clients+1 and not till.empty() and store.amount("cash").compare(wallet) == 0, "automatic sale only to till")
	await restore(4)
	store = game.economy
	expect(store.holding().compare(till) == 0 and matches(wallet.decimal()) and game.hud.income.text.contains(game.money(till)), "resumed till and wallet")
	expect(game.hud.income.icon_alignment == HORIZONTAL_ALIGNMENT_LEFT, "amount clear of icon")
	await shot(language+"-income")
	await press_button(game.hud.income,true)
	expect(store.holding().empty() and matches(wallet.plus(till).decimal()), "single collection")
	await restore(5)
	store = game.economy
	expect(store.holding().empty() and matches(wallet.plus(till).decimal()), "collection persisted")
	if not store.construction_quote("market").ready:
		await press_button(game.hud.pages.sites)
		var retry: Button = game.operations.tutorial_targets.first_business
		expect(retry.text == game.t("shift_return"), "actionable gate")
		await shot(language+"-gate")
		await press_button(retry)
		expect(store.level("market") == 0 and game.selected == "fuel", "back to pending income")
	await earn_for_shop()
	await settle_card()
	await press_button(game.hud.management_toggle)
	expect(game.tutorial.instruction.text.contains(game.hud.pages.sites.text), "collapsed Build")
	await press_button(game.hud.management_toggle)
	await press_button(game.hud.pages.sites)
	await check_offer("first_business")
	if manual:
		await back()
		game.camera_rig.zoom_at(1.14,root.get_visible_rect().get_center())
		await press_button(game.hud.pages.sites)
		expect(game.camera_rig.adjusted and find_button(game.operations.rows, game.t("shift_locate")) != null, "opt-in preview after manual zoom")
	var before := store.amount("cash")
	var cost: HbtAmount = store.construction_quote("market").cost
	var width: float = game.camera_rig.zoom
	var target: Vector3 = game.camera_rig.target
	await press_button(game.operations.tutorial_targets.first_business, true)
	expect(store.level("market") == 1 and store.amount("cash").compare(before.minus(cost)) == 0 and not game.tutorial.visible, "one opening")
	print(language, " camera ", target, " ", width, " -> ",game.camera_rig.target, " ",game.camera_rig.zoom)
	expect(game.camera_rig.film.is_empty() and is_equal_approx(game.camera_rig.zoom,width) and game.camera_rig.target.is_equal_approx(target), "stable or manually zoomed")
	await restore(6)
	expect(game.station.market_open and game.station.market.find_child("Storefront", true, false) != null, "storefront restored")
	var market_point: Vector2 = game.camera.unproject_position(game.station.market.position + Vector3.UP)
	expect(game.camera_rig.zoom >= 18 and root.get_visible_rect().has_point(market_point), "two buildings in frame after resizing")
	await shot(language+"-restored")
	for id: String in ["market", "fuel"]:
		var at: Vector3 = game.station.market.position if id == "market" else game.station.pump.position
		var point: Vector2 = game.camera.unproject_position(at + Vector3.UP)
		touch(point, true)
		touch(point, false)
		await settle_card()
		expect(game.selected == id and game.operations.modal_open(), "tap " + id)
		if game.operations.modal_open():
			await back()

# Optional CI mode with --disable-render-loop and --on-demand. The viewport still renders each
# screenshot in Godot, without drawing every intermediate layout frame.
func shot(name: String) -> void:
	if not graphical or captures.is_empty():
		return
	if "--on-demand" not in OS.get_cmdline_user_args():
		await super.shot(name)
		return
	RenderingServer.force_draw(false)
	expect(root.get_texture().get_image().save_png(captures.path_join(name + ".png")) == OK, name)
