extends "res://tests/northpoint_overview.gd"
## Independent QA save. Only the last exercise grants the prerequisites and cost.
const FOCUS := ["parking", "restaurant", "motel", "wash", "workshop"]

func touch(at: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = down
	root.push_input(event,true)

func tap_button(button: Button) -> void:
	expect(button.is_visible_in_tree() and not button.disabled, button.name)
	var at := button.get_global_rect().get_center()
	touch(at,true)
	touch(at,false)
	await settle()

func unobstructed() -> bool:
	var used: Array[Rect2] = []
	for b: Button in game.site_buttons.buttons.values():
		if not b.is_visible_in_tree():
			continue
		var rect := b.get_global_rect()
		if game.hud.overlaps_world(rect) or not root.get_visible_rect().encloses(rect):
			return false
		for other in used:
			if rect.intersects(other):
				return false
		used.append(rect)
	return true

func sweep() -> void:
	var entered := {}
	var last := {}
	var smooth := true
	var clear := true
	for i in 281:
		game.aim_camera(wide_focus,OFFSET,18.3+i*.1)
		await process_frame
		clear = clear and unobstructed()
		for key: String in FOCUS:
			var b: Button = game.site_buttons.buttons[key]
			if not b.visible:
				if last.has(key):
					smooth = false
				continue
			if not last.has(key):
				entered[key] = game.camera.size
			elif b.position.distance_to(last[key]) > 5.0:
				smooth = false
			last[key] = b.position
	print("Sweep 18.3..46.3 entered ",entered," clear ",clear," continuous ",smooth)
	expect(clear and smooth and entered.size() == FOCUS.size(),"281 camera widths, no collisions, disappearance or jumps")

func verify_conditions(id: String) -> void:
	var store: HbtEconomy = game.economy
	var service: HbtService = store.facilities[id]
	var q := store.construction_quote(id)
	var wallet := store.amount("cash").decimal()
	var b: Button = game.site_buttons.buttons[id]
	expect(b.tooltip_text == game.site_name(id)+" · "+game.t("site_closed"),id+" accessibility")
	await tap_button(b)
	var page: CanvasLayer = game.operations
	expect(page.modal_open() and page.page == "upgrades" and game.selected == id,id+" hit")
	if not page.modal_open():
		return
	var texts: Array[String] = []
	for label: Label in page.find_children("*","Label",true,false):
		if label.is_visible_in_tree():
			texts.append(label.text)
	var level: String = game.t("site_needs_level") % [game.site_name(service.prerequisite),q.level,service.prerequisite_level]
	var rep: String = game.t("site_needs_rep") % [q.reputation,service.reputation_gate]
	var cost: String = game.t("site_card_cost") % game.money(q.cost)
	print(store.language," tap ",id," -> ",game.selected," ",level," ",rep," ",cost," ",game.camera.size)
	var body := " ".join(texts)
	expect(body.contains(level) and body.contains(rep) and body.contains(cost),id+" actual gates")
	expect(page.tutorial_targets.upgrade_buy.disabled and store.level(id) == 0 and store.amount("cash").decimal() == wallet,id+" locked")
	if id == "restaurant":
		await still("conditions-"+store.language)
	await tap_button(page.back)
	expect(not game.operations.visible and is_equal_approx(game.camera_rig.zoom,wide_width),id+" preserves panorama")

func drag_across() -> void:
	var a: Vector2 = game.site_buttons.buttons.restaurant.get_global_rect().get_center()
	var from: Vector3 = game.camera_rig.target
	var chosen: String = game.selected
	touch(a,true)
	for j in 6:
		var move := InputEventScreenDrag.new()
		move.relative = Vector2(18,3)
		move.position = a+move.relative*(j+1)
		root.push_input(move,true)
		await process_frame
	touch(a+Vector2(108,18),false)
	await settle()
	expect(not game.operations.visible and game.selected == chosen and game.camera_rig.target.distance_to(from) > 1.0,
		"drag starting on restaurant moves the map without opening a sheet")
	print("Drag ",from," -> ",game.camera_rig.target," modal ",game.operations.visible)
	await panorama()
	var to: Vector2 = game.site_buttons.buttons.wash.get_global_rect().get_center()
	touch(to-Vector2(184,95),true)
	var end := InputEventScreenDrag.new()
	end.position = to
	end.relative = Vector2(184,95)
	root.push_input(end,true)
	touch(to,false)
	await settle()
	expect(not game.operations.visible and game.selected == chosen,"drag ending on wash does not open a sheet")

func panorama() -> void:
	game.aim_camera(wide_focus,OFFSET,wide_width)
	game.camera_rig.zoom_at(1.0,root.get_visible_rect().get_center())
	await settle()

func check_state(id: String) -> void:
	var b: Button = game.site_buttons.buttons.parking
	print("Parking ",id," ",game.site_buttons.states.parking," ",b.get_global_rect()," ",b.text)
	expect(game.site_buttons.states.parking == id and b.visible and unobstructed(),id+" visible")
	await still("fixture-"+id)

func parking_fixture() -> void:
	print("TEST SAVE ONLY – supply the parking prerequisites and exact cash")
	var store: HbtEconomy = game.economy
	var site: HbtService = store.facilities.parking
	expect(game.site_buttons.states.parking == "locked","parking initially locked")
	store.levels[site.prerequisite] = site.prerequisite_level
	store.wallet.reputation = HbtAmount.from(site.reputation_gate)
	var cost: HbtAmount = store.construction_quote("parking").cost
	store.wallet.cash = cost
	store.touch()
	game.select_site("parking",true)
	await panorama()
	await check_state("build")
	var b: Button = game.site_buttons.buttons.parking
	expect(b.text == game.money(cost),"construction quote")
	await tap_button(b)
	expect(store.level("parking") == 0 and store.amount("cash").compare(cost) == 0,"no implicit payment")
	await still("fixture-confirm")
	var confirm: Button = game.operations.tutorial_targets.upgrade_buy
	game.operations.scroll.ensure_control_visible(confirm)
	await settle()
	await tap_button(confirm)
	await close_panel()
	await create_timer(3.2).timeout
	expect(store.level("parking") == 1 and store.amount("cash").empty(),"single payment after confirmation")
	game.toggle_view()
	await create_timer(1.5).timeout
	await check_state("built")
	store.checkpoint()
	var at := store.clock
	game.free()
	await process_frame
	game = mount(at)
	current_scene = game
	await settle()
	store = game.economy
	if not game.overview:
		game.toggle_view()
	await create_timer(1.5).timeout
	expect(store.level("parking") == 1 and game.site_buttons.states.parking == "built","reloaded")
	print("Resumed parking ",store.level("parking")," ",game.site_buttons.states.parking)
	await still("fixture-resumed")
	store.credit("cash",store.quote_upgrade("parking",1).cost)
	store.touch()
	await settle()
	await check_state("upgrade")
	expect(game.site_buttons.buttons.parking.icon is AtlasTexture and game.site_buttons.buttons.parking.text.is_empty(),
		"upgrade has no construction price")
	for id: String in game.campus.roof_ads:
		expect(not game.campus.roof_ads[id].visible,id+" unbranded when closed")
		store.levels[id] = 1
		store.touch()
		expect(game.campus.roof_ads[id].visible,id+" roof prop appears on opening")
	for n in [1,14,15,34,35,64,65,89,90,100]:
		store.levels.parking = n
		store.touch()
		var count := 0
		for threshold in [1,15,35,65,90]:
			count += int(n >= threshold)
		expect(game.campus.roof_counts.parking == count,"parking roof at "+str(n))

func first_customer(tier: int, preview: bool) -> void:
	pictures = true
	await super.first_customer(tier,preview)
	game.toggle_power()
	for language in ["en","pl"]:
		game.set_language(language)
		root.size = Vector2i(540,1200 if language=="en" else 960)
		await settle()
		await sweep()
		await panorama()
		expect(unobstructed(),"no collisions with HUD or signs")
		for id: String in FOCUS:
			await verify_conditions(id)
		expect(not game.operations.visible and game.economy.level("market") == 1,language+" sheets closed")
	await drag_across()
	for id in ["truck","charge","tires","truck_park"]:
		var anchor: Vector3 = game.site_buttons.world_anchor(id)
		game.aim_camera(anchor,OFFSET,26.0)
		await settle()
		var b: Button = game.site_buttons.buttons[id]
		expect(b.visible and b.icon is AtlasTexture and unobstructed(),id+" outer sign")
		await tap_button(b)
		print("Outer ",id," -> ",game.selected)
		expect(game.operations.visible and game.selected == id,id+" hit")
		await close_panel()
		game.aim_camera(anchor,OFFSET,26.0)
		await still("pan-"+id)
	await parking_fixture()
