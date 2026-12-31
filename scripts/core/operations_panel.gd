extends CanvasLayer

signal closed

const Rules = preload("res://scripts/employees/staff_rules.gd")
const Book = preload("res://data/economy/progression.gd")
const Managers = preload("res://data/economy/managers.gd")
const Journey = preload("res://data/economy/journey.gd")
const RARITY := {"common": Color("#dae9db"), "rare": Color("#d8e9f3"),
	"epic": Color("#ebe0f3"), "legendary": Color("#f6e2b6")}
const Extra = preload("res://scripts/ui/presentation_pages.gd")
const Campus = preload("res://scripts/buildings/roadside_campus.gd")
const RegionalCampus = preload("res://scripts/buildings/regional_campus.gd")
const DesertCampus = preload("res://scripts/buildings/desert_campus.gd")
const Premium = preload("res://scripts/ui/premium_pages.gd")
const Development = preload("res://scripts/ui/estate_pages.gd")
const Cutaway = preload("res://scripts/interiors/cutaway.gd")
const Practice = preload("res://scripts/challenges/service_practice.gd")
const Logistics = preload("res://scripts/ui/logistics_pages.gd")
const Expedition = preload("res://scripts/ui/expedition_pages.gd")
const TouchScroll = preload("res://scripts/ui/touch_scroll.gd")
const Shift = preload("res://scripts/ui/first_shift.gd")
const BusinessDirectory = preload("res://scripts/ui/business_directory.gd")

var controller: Node3D
var theme_source: CanvasLayer
var panel: PanelContainer
var header: Label
var page_icon: TextureRect
var back: Button
var shade: ColorRect
var scroll: TouchScroll
var rows: VBoxContainer
var page := ""
var opening: Tween
var goals_tab := "career"
var chapter_index := 0
var tutorial_targets: Dictionary = {}
var manager_render_state := ""
var expedition_render_state := ""
var extra := Extra.new()
var expedition := Expedition.new()
var logistics := Logistics.new()
var interior: SubViewportContainer
var development := Development.new()
var premium := Premium.new()
var business := BusinessDirectory.new()
var closing := false
var animate_bars := false
var upgrade_counts: Dictionary = {}
var refresh_pending := false
var shade_finger := -1
var shade_start := Vector2.ZERO
var shade_mouse := false

func setup(game: Node3D, hud: CanvasLayer) -> void:
	controller = game
	theme_source = hud
	extra.bind_to(self)
	expedition.bind(self)
	logistics.bind(self)
	development.bind(self)
	premium.bind(self)
	layer = 5
	shade = ColorRect.new()
	shade.color = Color("#10252aab")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.gui_input.connect(shade_tap)
	panel = PanelContainer.new()
	shade.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 42
	panel.offset_right = -42
	panel.offset_top = 218
	panel.offset_bottom = -140
	panel.add_theme_stylebox_override("panel", hud.style(hud.PANEL, hud.NAVY, 55, 25))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 14)
	panel.add_child(stack)
	var ribbon := PanelContainer.new()
	stack.add_child(ribbon)
	ribbon.add_theme_stylebox_override("panel", hud.style(hud.BLUE, hud.NAVY, 54, 13))
	var top := HBoxContainer.new()
	ribbon.add_child(top)
	top.add_theme_constant_override("separation", 9)
	page_icon = hud.icon(top, hud.UPGRADE_ART, 76)
	header = hud.caption(top, 45, hud.CREAM, hud.HEAVY)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	back = hud.action(top, 145, 90, false)
	back.pressed.connect(navigate_back)
	business.setup(self, stack)
	premium.setup_navigation(stack)
	scroll = TouchScroll.new()
	scroll.touch_area = panel
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var rail := scroll.get_v_scroll_bar()
	rail.custom_minimum_size.x = 13
	rail.add_theme_stylebox_override("scroll", hud.style(Color("#efe0c5"), hud.RIM, 6, 0))
	for style_name in ["grabber", "grabber_highlight", "grabber_pressed"]:
		rail.add_theme_stylebox_override(style_name, hud.style(Color("#a88c69"), Color("#826f55"), 7, 0))
	stack.add_child(scroll)
	scroll.interaction_finished.connect(flush_refresh)
	rows = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 15)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	get_viewport().size_changed.connect(func() -> void: apply_layout.call_deferred())
	visible = false

func modal_open() -> bool:
	return visible and not closing

func show_page(name: String) -> void:
	var entering := not modal_open() or page != name
	if entering:
		scroll.cancel_interaction()
		refresh_pending = false
	if page != name or closing:
		scroll.scroll_vertical = 0
	if opening != null and opening.is_running() and entering:
		opening.kill()
	page = name
	if entering:
		controller.ads.cancel_wait()
		controller.purchases.cancel_selection()
	business.tabs.visible = page == "sites"
	premium.navigation.visible = page == "shop"
	if entering and page == "sites" and controller.economy.tutorial_step == 5:
		business.filter = "sites_all"
	closing = false
	scroll.listening = true
	shade_finger = -1
	shade_mouse = false
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	if entering:
		manager_render_state = ""
		expedition_render_state = ""
	apply_layout()
	panel.scale = Vector2.ONE
	panel.modulate.a = 1.0
	visible = true
	animate_bars = entering and controller.motion_enabled()
	refresh()
	animate_bars = false
	if entering and controller.motion_enabled():
		panel.pivot_offset = panel.size * Vector2(0.5, 1.0)
		panel.modulate.a = 0.64
		panel.scale = Vector2(0.984, 0.975)
		opening = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		opening.tween_property(panel, "scale", Vector2.ONE, 0.19)
		opening.tween_property(panel, "modulate:a", 1.0, 0.16)

func apply_layout() -> void:
	var size := get_viewport().get_visible_rect().size
	var safe: Vector4 = theme_source.inset
	var margin := maxf(25.0, (size.x - 1090.0) * .5)
	var compact := page in ["offline", "rank", "boost", "reward_offer"]
	var short_sheet := page == "upgrades"
	var boost_sheet := page in ["boost", "reward_offer"]
	var wide := size.x / maxf(1.0, size.y) > 0.85
	var upper := (0.24 if wide else 0.41) if boost_sheet else 0.38 if compact else 0.19 if short_sheet else 0.17 if not wide else 0.15
	if page == "team" and controller.economy.crew[controller.selected].is_empty():
		upper = 0.43 if wide else 0.44
	panel.set_anchor(SIDE_TOP, upper)
	panel.set_anchor(SIDE_BOTTOM, 0.84 if boost_sheet else 0.76 if compact else 1.0)
	panel.offset_left = margin + safe.x
	panel.offset_right = -margin - safe.z
	panel.offset_top = safe.y
	panel.offset_bottom = -safe.w - (0.0 if compact else 76.0)
	shade.color = Color("#14282e60") if short_sheet else Color("#14282e82")

func absorb_clicks(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		absorb_clicks(child)

func navigate_back() -> void:
	if page == "manager_detail":
		extra.collection_back()
	else:
		hide_page()

func hide_page() -> void:
	if not modal_open():
		return
	closing = true
	controller.ads.cancel_wait()
	controller.purchases.cancel_selection()
	scroll.listening = false
	scroll.cancel_interaction()
	refresh_pending = false
	if opening != null:
		opening.kill()
	if not controller.motion_enabled():
		finish_close()
		return
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	absorb_clicks(rows)
	opening = create_tween().set_parallel()
	opening.tween_property(panel, "modulate:a", 0.0, 0.12)
	opening.tween_property(panel, "scale", Vector2(0.99, 0.97), 0.13)
	opening.chain().tween_callback(finish_close)

func finish_close() -> void:
	if is_instance_valid(interior):
		interior.queue_free()
		interior = null
	visible = false
	closing = false
	closed.emit()

func shade_tap(event: InputEvent) -> void:
	if not modal_open():
		return
	if event is InputEventScreenTouch:
		if event.pressed and shade_finger == -1:
			shade_finger = event.index
			shade_start = event.position
		elif not event.pressed and shade_finger == event.index:
			shade_finger = -1
			if not event.canceled and shade_start.distance_to(event.position) < TouchScroll.SLOP:
				hide_page()
	elif event is InputEventScreenDrag and shade_finger == event.index \
			and shade_start.distance_to(event.position) >= TouchScroll.SLOP:
		shade_finger = -1
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			shade_mouse = true
			shade_start = event.position
		elif shade_mouse:
			shade_mouse = false
			if shade_start.distance_to(event.position) < TouchScroll.SLOP:
				hide_page()

func flush_refresh() -> void:
	if refresh_pending:
		refresh_pending = false
		refresh.call_deferred()

func refresh() -> void:
	if not modal_open():
		return
	if scroll.interacting():
		refresh_pending = true
		return
	var store: HbtEconomy = controller.economy
	var state := expedition.signature(page)
	if state.is_empty():
		state = premium.signature(page)
	if state.is_empty():
		state = logistics.signature(page)
	if state.is_empty():
		state = development.signature(page)
	if page == "interior":
		state = str([page, store.language, controller.selected])
	if not state.is_empty() and expedition_render_state == state:
		return
	expedition_render_state = state
	if page == "managers":
		var card_state := str([store.language, store.cards.keys(), store.manager_ranks, store.equipped,
			store.amount("diamond").decimal(), store.player_level()])
		if card_state == manager_render_state:
			return
		manager_render_state = card_state
	else:
		manager_render_state = ""
	var previous_scroll := scroll.scroll_vertical
	tutorial_targets.clear()
	upgrade_counts.clear()
	header.text = controller.t(page + "_header")
	page_icon.texture = theme_source.NAV.get(page, theme_source.CASH if page == "offline" else theme_source.UPGRADE_ART)
	if store.district == "north" and ((page == "goals" and store.tutorial_step in [2,3]) \
			or (page == "team" and store.tutorial_step == 3) or (page == "sites" and store.tutorial_step == 5)):
		header.text = controller.t("nav_" + page)
		page_icon.texture = theme_source.DOCK_ART[page]
	back.text = controller.t("close")
	if page == "manager_detail":
		back.text = "←"
		back.tooltip_text = controller.t("back_collection")
	else:
		back.tooltip_text = back.text
	for node in rows.get_children():
		rows.remove_child(node)
		node.queue_free()
	match page:
		"sites": business.draw()
		"team": show_team()
		"goals": show_goals()
		"finance": show_finance()
		"offline": show_offline()
		"upgrades": show_upgrades()
		"interior": show_interior()
		_:
			if not premium.show(page) and not expedition.show(page) and not logistics.show(page) and not development.show(page):
				extra.show(page)
	if previous_scroll > 0:
		scroll.set_deferred("scroll_vertical", previous_scroll)

func section_tabs(keys: Array[String], selected: String, callback: Callable) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	rows.add_child(line)
	for key in keys:
		var tab := button(line, controller.t(key), callback.bind(key), false, key == selected)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func switch_goals(key: String) -> void:
	goals_tab = key
	scroll.scroll_vertical = 0
	refresh()

func mission_bar(parent: Control, have: float, goal: float) -> void:
	var gauge := ProgressBar.new()
	parent.add_child(gauge)
	gauge.custom_minimum_size.y = 18
	gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.show_percentage = false
	gauge.max_value = maxf(1.0, goal)
	var amount := clampf(have, 0.0, gauge.max_value)
	gauge.value = 0.0 if animate_bars else amount
	if animate_bars and amount > 0.0:
		gauge.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(gauge, "value", amount, 0.34)
	gauge.add_theme_stylebox_override("background", theme_source.style(Color("#e0d3ba"), theme_source.RIM, 8, 0))
	gauge.add_theme_stylebox_override("fill", theme_source.style(Color("#6ab18c"), theme_source.MINT, 8, 0))


func box(title: String, detail := "") -> VBoxContainer:
	var surface := PanelContainer.new()
	surface.add_theme_stylebox_override("panel", theme_source.style(Color("#fff0d9"), Color("#dfc8a9"), 33, 19))
	rows.add_child(surface)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	surface.add_child(stack)
	var main: Label = theme_source.caption(stack, 30, theme_source.INK, theme_source.HEAVY)
	main.text = title
	main.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not detail.is_empty():
		var body: Label = theme_source.caption(stack, 24, theme_source.FADE, theme_source.REGULAR)
		body.text = detail
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return stack

func button(parent: Control, label: String, operation: Callable, disabled := false, primary := false) -> Button:
	var action: Button = theme_source.action(parent, 0, 92, primary)
	action.text = label
	if primary:
		theme_source.enamel(action, theme_source.GREEN)
	else:
		theme_source.enamel(action, Color("fff3dc"), theme_source.NAVY, 28, 12)
	action.disabled = disabled
	action.pressed.connect(operation)
	return action

func crew_tabs() -> void:
	var line := HBoxContainer.new()
	rows.add_child(line)
	for id in ["team", "managers"]:
		var tab := button(line, controller.t("nav_" + id), show_page.bind(id))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if page == id:
			theme_source.enamel(tab, theme_source.BLUE)

func upgrade_pair(card: VBoxContainer, store: HbtEconomy, site: String, tier: int) -> void:
	var estimate := store.quote_upgrade(site, controller.quantity)
	var target: int = tier + estimate.count
	var preview := PanelContainer.new()
	card.add_child(preview)
	preview.add_theme_stylebox_override("panel", theme_source.style(Color("c8edff"), Color("73b9ed"), 35, 10))
	var pair := HBoxContainer.new()
	preview.add_child(pair)
	var next_capacity := store.capacity(site)
	for threshold in store.facilities[site].capacity_levels:
		next_capacity += int(tier < threshold and threshold <= target)
	for index in 2:
		var value := tier if index == 0 else target
		if index:
			var arrow: Label = theme_source.caption(pair, 58, Color("e97713"), theme_source.HEAVY)
			arrow.text = "➜"
		var side := VBoxContainer.new()
		pair.add_child(side)
		side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var art: Texture2D = business.illustration(store, site, value)
		var photo: TextureRect = theme_source.icon(side, art, 178)
		photo.custom_minimum_size.x = 0
		var title: Label = theme_source.caption(side, 26, theme_source.NAVY, theme_source.HEAVY)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.text = controller.t("level") % [value, store.CONFIG.max_level]
	var caption: Label = theme_source.caption(card, 29, theme_source.MINT, theme_source.HEAVY)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if next_capacity > store.capacity(site):
		caption.text = controller.t("venue_capacity") % store.capacity(site) + "  →  " + str(next_capacity)
	else:
		caption.text = controller.money(store.price(site, tier)) + "  →  " + controller.money(store.price(site, target))

func show_upgrades() -> void:
	var store: HbtEconomy = controller.economy
	var site: String = controller.selected
	var tier := store.level(site)
	var card: VBoxContainer
	if tier == 0:
		var quote := store.construction_quote(site)
		var picture := load("res://assets/ui/business/%s_%s.png" % [store.district, site]) as Texture2D
		card = feature(picture, controller.site_name(site), controller.t(business.availability(site, tier, quote)))
		var conditions := box(controller.t("site_card_cost") % controller.money(quote.cost),
			controller.t("site_projection") % controller.money(store.estimated_bay_income(site)))
		business.requirements(conditions, store.facilities[site], quote)
	else:
		card = box(controller.site_name(site), controller.t("level") % [tier, store.CONFIG.max_level])
	if tier > 0 and tier < store.CONFIG.max_level:
		upgrade_pair(card, store, site, tier)
		var options := HBoxContainer.new()
		card.add_child(options)
		options.add_theme_constant_override("separation", 7)
		for choice in [1, 10, 25, 0]:
			var toggle := button(options, "MAX" if choice == 0 else "+%d" % choice,
				controller.select_quantity.bind(choice), tier >= store.CONFIG.max_level, choice == controller.quantity)
			toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if choice == controller.quantity:
				theme_source.enamel(toggle, theme_source.BLUE)
			upgrade_counts[choice] = toggle
	if tier < store.CONFIG.max_level:
		var purchase := button(card, controller.hud.upgrade.text, controller.invest, controller.hud.upgrade.disabled, true)
		tutorial_targets["upgrade_buy"] = purchase
		if site == "market" and tier == 0:
			tutorial_targets["first_business"] = purchase
		theme_source.button_art(purchase, theme_source.CASH, 69)
	else:
		box(controller.t("max"))
	if not Cutaway.for_site(store, site).is_empty():
		button(card, controller.t("interior_action"), show_page.bind("interior"))
	var challenge := Practice.mode(store, site)
	if not challenge.is_empty():
		var remaining := Practice.wait(store, challenge)
		button(card, controller.t("practice_" + challenge) if remaining == 0 else controller.t("practice_wait") % controller.clock_text(remaining),
			controller.start_practice.bind(site), remaining > 0 or store.storage.read_only)
		var record: Dictionary = store.practice_state.get(challenge, {})
		if not record.is_empty():
			logistics.offer(card, "practice_bonus", {"target": challenge, "stamp": int(record.ready)})
	var ad_choice := {"site": site}
	if tier < store.CONFIG.max_level and controller.ads.available() and controller.ads.playable("upgrade", ad_choice):
		var reward: Button = button(card, controller.t("offer_upgrade"), premium.select_offer.bind("upgrade", ad_choice))
		theme_source.button_art(reward, theme_source.REWARD_VIDEO, 47)
	if controller.ads.available() and controller.ads.playable("cash") and store.tutorial_step == store.TUTORIAL_DONE:
		var could_pay: bool = store.construction_quote(site).cash_ok if tier == 0 else store.quote_upgrade(site, 1).affordable
		if tier < store.CONFIG.max_level and not could_pay:
			var aid: Button = button(card, controller.t("offer_cash"), premium.select_offer.bind("cash", {}))
			theme_source.button_art(aid, theme_source.REWARD_VIDEO, 47)
	var thresholds: Array = [1, 2, 3, 4, 5] if site == "fuel" else Campus.THRESHOLDS
	if controller.is_regional():
		thresholds = RegionalCampus.THRESHOLDS
	elif controller.is_desert():
		thresholds = DesertCampus.THRESHOLDS
	if tier > 0:
		var inventory := store.commerce.statistics(site, tier)
		if not inventory.is_empty():
			match store.commerce.operations[site]:
				"freight", "cold":
					box(controller.t("commerce_stock") % [inventory.stock, inventory.capacity],
						controller.t("commerce_freight") % [inventory.inbound, inventory.outbound])
				"motor":
					box(controller.t("commerce_showroom") % [inventory.stock, inventory.capacity],
						controller.t("commerce_sold") % inventory.sold)
				"rent", "scooter":
					box(controller.t("commerce_rental") % [inventory.stock, inventory.capacity],
						controller.t("commerce_leases") % [inventory.outbound, inventory.inbound])
				"retail":
					box(controller.t("commerce_shoppers") % inventory.shoppers, controller.t("venue_capacity") % store.capacity(site))
	for index in range(thresholds.size()):
		var stage_number: int = thresholds[index]
		var achieved := tier >= stage_number
		var picture: Texture2D = business.illustration(store, site, index + 1) if site == "fuel" and store.district == "north" else theme_source.NAV.sites
		var tile := PanelContainer.new()
		tile.add_theme_stylebox_override("panel", theme_source.style(Color("#e8efd9") if achieved else Color("#f6ecda"), theme_source.RIM, 19, 12))
		rows.add_child(tile)
		var slot := HBoxContainer.new()
		tile.add_child(slot)
		slot.add_theme_constant_override("separation", 14)
		theme_source.icon(slot, picture, 144)
		var copy := VBoxContainer.new()
		slot.add_child(copy)
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		var prefix := "desert_stage_" if controller.is_desert() else ("fuel_stage_" if site == "fuel" else "roof_stage_")
		if controller.is_regional():
			prefix = "regional_stage_"
			if index == 1 and site in ["warehouse", "logistics"]:
				prefix = "industry_stage_"
		var name_key := prefix + str(index + 1)
		var name: Label = theme_source.caption(copy, 29, theme_source.INK, theme_source.HEAVY)
		name.text = controller.t(name_key)
		name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var requirement: Label = theme_source.caption(copy, 22, theme_source.MINT if achieved else theme_source.FADE)
		requirement.text = controller.t("look_built") if achieved else controller.t("look_requires") % stage_number

func show_team() -> void:
	crew_tabs()
	var store: HbtEconomy = controller.economy
	var id: String = controller.selected
	var facility: HbtService = store.facilities[id]
	var employees: Array = store.crew[id]
	var cap := store.capacity(id)
	apply_layout()
	if id == "fuel" and store.district == "north" and store.tutorial_step == 3 and employees.is_empty():
		Shift.hire(self, store)
		return
	var summary := feature(theme_source.STAFF, controller.site_name(id),
		controller.t("crew_capacity") % [employees.size(), cap, controller.t("role_" + facility.role)])
	var cost := store.recruit_cost(id)
	tutorial_targets["hire"] = button(summary, controller.t("recruit") % controller.money(cost), controller.hire_worker,
		employees.size() >= cap or not store.can_afford(cost), true)
	for index in range(employees.size()):
		var worker: Dictionary = employees[index]
		var detail: String = controller.t("worker_detail") % [worker.xp, worker.training, Rules.MAX_TRAINING,
			int(Rules.speed(worker) / 100.0), int(Rules.efficiency(worker) / 100.0), worker.rank]
		if not Rules.promotion_ready(worker) and worker.rank < Rules.MAX_RANK:
			detail += "\n" + controller.t("promotion_require") % [worker.rank * 12, worker.rank * 2]
		var card := box(controller.t("worker") % [index + 1, worker.rank], detail)
		var actions := HBoxContainer.new()
		card.add_child(actions)
		var training := Rules.training_cost(facility, worker)
		var promotion := Rules.promotion_cost(facility, worker)
		var train := button(actions, controller.t("training") % controller.money(training), controller.train_worker.bind(index),
			worker.training >= Rules.MAX_TRAINING or not store.can_afford(training))
		var promote := button(actions, controller.t("promotion") % controller.money(promotion), controller.promote_worker.bind(index),
			not Rules.promotion_ready(worker) or not store.can_afford(promotion))
		if int(worker.rank) >= 2:
			var careers := HBoxContainer.new()
			card.add_child(careers)
			for specialty: String in Rules.SPECIALTIES:
				var choice := button(careers, controller.t("staff_" + specialty),
					set_specialty.bind(id, index, specialty), worker.get("specialty", "") == specialty,
					worker.get("specialty", "") == specialty)
				choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		train.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		promote.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ad_choice := {"site": id, "index": index}
		if controller.ads.available() and controller.ads.playable("training", ad_choice):
			button(card, controller.t("offer_training"), premium.select_offer.bind("training", ad_choice))
func card_source(store: HbtEconomy, id: String) -> Dictionary:
	for item in store.milestones:
		if item.reward.get("card") == id:
			return {"tab": "career", "chapter": 0, "label": controller.t("objective_" + item.id)}
	for item in store.missions.values():
		if item.reward.get("card") == id:
			return {"tab": "chapters", "chapter": store.chapters.keys().find(item.site), "label": controller.site_name(item.site)}
	return {"tab": "events_tab", "chapter": 0, "label": controller.t("events_tab")}

func open_card_source(source: Dictionary) -> void:
	goals_tab = source.tab
	chapter_index = source.chapter
	show_page("goals")

func set_specialty(site: String, index: int, focus: String) -> void:
	if controller.economy.specialize(site, index, focus):
		controller.economy.checkpoint()
		refresh()

func show_goals() -> void:
	if controller.ads.available() and controller.ads.playable("mission", controller.last_mission):
		button(rows, controller.t("offer_mission"), premium.select_offer.bind("mission", controller.last_mission))
	section_tabs(["career", "chapters", "events_tab"], goals_tab, switch_goals)
	var store: HbtEconomy = controller.economy
	var guided := store.district == "north" and store.tutorial_step in [2,3] and goals_tab == "career"
	if guided:
		Shift.rewards(self, store)
	var award_shelf := button(rows, controller.t("achievements_header"), show_page.bind("achievements"))
	theme_source.button_art(award_shelf, theme_source.REPUTATION, 58)
	match goals_tab:
		"chapters": show_chapter(store)
		"events_tab": show_event(store)
		"career":
			show_player_rank(store)
			for item in store.milestones:
				if guided and item.id in ["first", "upgrade"]:
					continue
				show_mission(store, item, controller.t("objective_" + item.id), true)

func show_player_rank(store: HbtEconomy) -> void:
	var rank := store.player_level()
	var card := box(controller.t("career_level") % rank)
	if rank < Journey.LEVEL_XP.size():
		var start: int = Journey.LEVEL_XP[rank - 1]
		var end: int = Journey.LEVEL_XP[rank]
		var label: Label = theme_source.caption(card, 23, theme_source.FADE)
		label.text = controller.t("career_xp") % [store.player_xp - start, end - start]
		mission_bar(card, store.player_xp - start, end - start)
	else:
		var label: Label = theme_source.caption(card, 23, theme_source.MINT)
		label.text = controller.t("career_max")
	if rank > store.paid_player_level:
		var reward := store.player_reward()
		var action := button(card, controller.t("career_reward") % [controller.money(HbtAmount.from(reward.cash)), reward.diamond],
			controller.claim_player_reward, false, true)
		theme_source.button_art(action, theme_source.REPUTATION, 61)

func show_chapter(store: HbtEconomy) -> void:
	var order := store.chapters.keys()
	var site: String = order[chapter_index]
	var missions: Array = store.chapters[site]
	var rank: int = missions.front().rank
	var done := 0
	for item in missions:
		done += int(store.claimed.has(item.id))
	var title := box(controller.site_name(site), controller.t("chapter_progress") % [chapter_index + 1, order.size(), done, missions.size()])
	mission_bar(title, done, missions.size())
	var movement := HBoxContainer.new()
	title.add_child(movement)
	movement.add_theme_constant_override("separation", 10)
	button(movement, "‹", open_chapter.bind(chapter_index - 1), chapter_index == 0).custom_minimum_size.x = 88
	var place := button(movement, controller.t("site_details"), go_to_site.bind(site), false, true)
	place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(movement, "›", open_chapter.bind(chapter_index + 1), chapter_index == order.size() - 1).custom_minimum_size.x = 88
	if store.player_level() < rank:
		box(controller.t("chapter_locked") % rank)
		return
	for item in missions:
		var available := store.mission_available(item)
		if not available:
			continue
		var title_text: String
		match item.counter:
			"site_level":
				title_text = controller.t("mission_open") % controller.site_name(site) if item.goal == 1 else \
					controller.t("mission_site_level") % [controller.site_name(site), item.goal]
			"site_revenue":
				title_text = controller.t("mission_site_revenue") % [controller.site_name(site), controller.money(HbtAmount.from(item.goal))]
			"reputation", "manager_ranks":
				title_text = controller.t("mission_" + item.counter) % item.goal
			_:
				title_text = controller.t("mission_" + item.counter) % [controller.site_name(site), item.goal]
		show_mission(store, item, title_text, false)
	if missions.any(func(item: Dictionary) -> bool: return not store.mission_available(item)):
		box(controller.t("mission_next_wave"))

func open_chapter(index: int) -> void:
	chapter_index = clampi(index, 0, controller.economy.chapters.size() - 1)
	scroll.scroll_vertical = 0
	refresh()

func go_to_site(site: String) -> void:
	controller.select_site(site)
	hide_page()

func show_mission(store: HbtEconomy, item: Dictionary, title: String, original: bool) -> void:
	var count := store.mission_progress(item)
	var rewards: PackedStringArray = []
	for key in item.reward:
		if key == "card":
			rewards.append(Book.MANAGERS[item.reward.card].name)
		else:
			rewards.append("%d %s" % [item.reward[key], controller.t("currency_" + key)])
	var current: String = str(count)
	var required: String = str(item.goal)
	if item.counter == "site_revenue":
		current = controller.money(HbtAmount.from(count))
		required = controller.money(HbtAmount.from(item.goal))
	var detail: String = controller.t("progress_pair") % [current, required]
	var category: String = controller.t(item.group if original else "mission")
	var row := box(title, "%s · %s\n%s" % [category, detail, "  +  ".join(rewards)])
	mission_bar(row, count, item.goal)
	var done := store.claimed.has(item.id)
	var action := button(row, controller.t("claimed" if done else "claim"), controller.claim_milestone.bind(item.id),
		done or count < item.goal, true)
	if item.id in ["first", "upgrade"]:
		tutorial_targets[item.id] = action

func show_event(store: HbtEconomy) -> void:
	button(rows, controller.t("seasons_header"), show_page.bind("seasons"), false, true)
	var event := store.current_event()
	var places: PackedStringArray = []
	for id in event.services:
		places.append(controller.site_name(id))
	var progress := mini(store.daily_progress(), int(event.goal))
	var event_detail: String = controller.t("event_rule") % ", ".join(places)
	event_detail += "\n" + controller.t("event_daily") % [progress, event.goal, event.reward]
	var event_box := box(event["name_" + store.language], event_detail)
	var claimed := store.event_claimed == store.day_index()
	button(event_box, controller.t("claimed" if claimed else "claim_daily"), controller.claim_daily,
		claimed or progress < event.goal)
	button(event_box, controller.t("event_card") % Book.EVENT_CARD_COST, controller.exchange_points.bind(true),
		store.cards.has("mira") or not store.can_afford(HbtAmount.from(Book.EVENT_CARD_COST), "event"))
	button(event_box, controller.t("event_trade") % [Book.EVENT_DIAMOND_COST, Book.EVENT_DIAMONDS],
		controller.exchange_points.bind(false), not store.can_afford(HbtAmount.from(Book.EVENT_DIAMOND_COST), "event"))

func show_interior() -> void:
	var id: String = controller.selected
	var file := "res://assets/ui/business/%s_%s.png" % [controller.economy.district, id]
	var artwork: Texture2D = load(file) if ResourceLoader.exists(file) else theme_source.NAV.sites
	var card := feature(artwork, controller.site_name(id), controller.t("interior_intro"))
	var live: Label = theme_source.caption(card, 25, theme_source.CREAM, theme_source.BOLD)
	live.text = controller.t("interior_loading")
	interior = Cutaway.new()
	rows.add_child(interior)
	interior.open(controller, id, live)
	button(rows, controller.t("interior_return"), show_page.bind("upgrades"), false, true)

func show_finance() -> void:
	button(rows, controller.t("empire_header"), show_page.bind("empire"), false, true)
	var store: HbtEconomy = controller.economy
	var till := store.holding()
	box(controller.t("fin_cash"), controller.money(store.amount("cash"), true))
	var registers := box(controller.t("fin_register"), controller.money(till, true))
	button(registers, controller.t("collect_action") % controller.money(till), controller.collect_income, till.empty(), true)
	box(controller.t("fin_gross"), controller.money(store.gross, true))
	box(controller.t("fin_spent"), controller.money(store.spent, true))
	box(controller.t("fin_flow"), controller.flow_text())
	var bonus := store.boost_until - store.clock
	var boost := box(controller.t("boost_running") % controller.clock_text(bonus) if bonus > 0 else
		controller.t("boost") % store.CONFIG.boost_cost)
	if bonus <= 0:
		button(boost, controller.t("boost") % store.CONFIG.boost_cost, controller.buy_boost,
			not store.can_afford(HbtAmount.from(store.CONFIG.boost_cost), "diamond"))
	if controller.ads.privacy_required():
		button(rows, controller.t("ad_privacy"), controller.ads.privacy)
	var away := box(controller.t("offline_header"), controller.t("fin_offline") % controller.clock_text(store.offline_limit()))
	var offer := store.offline_upgrade()
	if not offer.is_empty():
		var note: Label = theme_source.caption(away, 22, theme_source.FADE)
		note.text = controller.t("offline_gate") % offer.level
		button(away, controller.t("offline_upgrade") % [offer.hours, controller.money(offer.cost)],
			controller.upgrade_offline, not offer.ready, true)
	if not store.offline_pending.empty():
		button(away, controller.t("offline_banner") % controller.money(store.offline_pending), show_page.bind("offline"))
	for id in store.facilities:
		if store.level(id) > 0:
			var record: Dictionary = store.per_service[id]
			box(controller.site_name(id), "%d  ·  %s" % [record.count, controller.money(record.gross, true)])

func show_offline() -> void:
	var store: HbtEconomy = controller.economy
	var value := store.offline_pending
	if value.empty():
		box(controller.t("offline_no_income"))
		return
	var card := feature(theme_source.GIFT, controller.t("offline_panel"), "")
	var hero := HBoxContainer.new()
	card.add_child(hero)
	theme_source.icon(hero, theme_source.CASH, 172)
	var stats := VBoxContainer.new()
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.add_child(stats)
	var score: Label = theme_source.caption(stats, 48, Color("#ffde70"), theme_source.HEAVY)
	score.text = controller.money(value)
	var elapsed: Label = theme_source.caption(stats, 25, theme_source.CREAM)
	elapsed.text = controller.t("offline_away") % controller.clock_text(store.offline_away_seconds)
	var credited: Label = theme_source.caption(card, 24, theme_source.CREAM)
	credited.text = controller.t("offline_limit") % [controller.clock_text(store.offline_seconds), controller.clock_text(store.offline_limit())]
	mission_bar(card, store.offline_seconds, store.offline_limit())
	var collect := button(card, controller.t("claim_offline") % controller.money(value), controller.claim_offline,
		controller.ads.displaying(), true)
	theme_source.button_art(collect, theme_source.CASH, 68)
	if controller.ads.available() and controller.ads.playable("offline"):
		var desc: String = controller.t("claim_bonus") % controller.money(value.plus(store.offline_eligible()))
		premium.ad_action(card, "offline", {}, true, desc)

func feature(picture: Texture2D, title: String, detail := "") -> VBoxContainer:
	var surface := PanelContainer.new()
	rows.add_child(surface)
	surface.add_theme_stylebox_override("panel", theme_source.style(Color("#124da6"), theme_source.NAVY, 39, 20))
	var stack := VBoxContainer.new()
	surface.add_child(stack)
	stack.add_theme_constant_override("separation", 9)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 17)
	stack.add_child(head)
	theme_source.icon(head, picture, 135)
	var text := VBoxContainer.new()
	head.add_child(text)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	var headline: Label = theme_source.caption(text, 36, theme_source.CREAM, theme_source.HEAVY)
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headline.text = title
	if not detail.is_empty():
		var note: Label = theme_source.caption(text, 24, Color("#ffebba"), theme_source.BOLD)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.text = detail
	return stack

func section_row(parent: Control, labels: Array, current: String, callback: Callable, by_index := false) -> void:
	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 6)
	parent.add_child(options)
	for index in range(labels.size()):
		var value: Variant = index if by_index else labels[index]
		var option := button(options, labels[index], callback.bind(value), false, labels[index] == current)
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
