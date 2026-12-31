extends RefCounted
## Featured rows share the directory's scroll view, touch buttons and live quotes.
const BURST = preload("res://assets/ui/northpoint/spotlight.svg")
const GREEN = preload("res://assets/ui/northpoint/serve.svg")
const CASH = preload("res://assets/ui/northpoint/cash.tres")
const GEMS = preload("res://assets/ui/northpoint/diamond.tres")

static func feature(panel: CanvasLayer, id: String, image: Texture2D, width: int, paid := false) -> VBoxContainer:
	var hud: CanvasLayer = panel.theme_source
	var shell := PanelContainer.new()
	shell.name = id
	panel.rows.add_child(shell)
	var skin: StyleBoxTexture = hud.sculpted(BURST, 0, 20)
	if paid:
		skin.modulate_color = Color(.49, .69, .74)
	shell.add_theme_stylebox_override("panel", skin)
	var row := HBoxContainer.new()
	shell.add_child(row)
	row.add_theme_constant_override("separation", 13)
	hud.icon(row, image, width)
	var details := VBoxContainer.new()
	row.add_child(details)
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", 8)
	return details

static func line(hud: CanvasLayer, parent: Control, text: String, size: int, tint := Color.WHITE) -> Label:
	var label: Label = hud.caption(parent, size, tint, hud.HEAVY)
	label.text = text
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color("#073171"))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if parent is VBoxContainer:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

static func action(panel: CanvasLayer, parent: Control, text: String, callback: Callable, disabled := false) -> Button:
	var hud: CanvasLayer = panel.theme_source
	var button: Button = panel.button(parent, text, callback, disabled, true)
	button.custom_minimum_size.y = 113
	button.add_theme_font_size_override("font_size", 39)
	for state in ["normal", "hover", "pressed"]:
		var face: StyleBoxTexture = hud.sculpted(GREEN, 50, 12)
		if state == "pressed":
			face.modulate_color = Color(.82,.88,.86)
		button.add_theme_stylebox_override(state, face)
	if disabled:
		button.add_theme_constant_override("outline_size", 0)
	return button

static func rewards(panel: CanvasLayer, store: HbtEconomy) -> void:
	var game: Node3D = panel.controller
	var hud: CanvasLayer = panel.theme_source
	# Keep both rows in place across a claim so a second tap can't pay the other one.
	for item: Dictionary in store.milestones:
		if item.id not in ["first", "upgrade"]:
			continue
		var done := store.claimed.has(item.id)
		var art: Texture2D = hud.GIFT if item.id == "first" else hud.DOCK_ART.sites
		var box := feature(panel, "Reward_" + item.id, art, 227, done)
		line(hud, box, game.t("objective_" + item.id), 35)
		var amounts := HBoxContainer.new()
		box.add_child(amounts)
		amounts.add_theme_constant_override("separation", 12)
		hud.icon(amounts, CASH, 79)
		line(hud, amounts, "+" + game.money(HbtAmount.from(item.reward.cash)), 44, Color("#ffec84"))
		if item.reward.has("diamond"):
			hud.icon(amounts, GEMS, 77)
			line(hud, amounts, "+%d" % item.reward.diamond, 44)
		panel.tutorial_targets[item.id] = action(panel, box, game.t("claimed" if done else "claim"),
			game.claim_milestone.bind(item.id), done or store.mission_progress(item) < item.goal)

static func hire(panel: CanvasLayer, store: HbtEconomy) -> void:
	var game: Node3D = panel.controller
	var hud: CanvasLayer = panel.theme_source
	var box := feature(panel, "Attendant", load("res://assets/ui/northpoint/attendant.png"), 380)
	line(hud, box, game.site_name("fuel"), 32, Color("#ffe67f"))
	line(hud, box, game.t("role_" + store.facilities.fuel.role), 45)
	line(hud, box, game.t("shift_benefit"), 30)
	var cost := store.recruit_cost("fuel")
	var offer := action(panel, box, game.t("recruit") % game.money(cost), game.hire_worker, not store.can_afford(cost))
	hud.button_art(offer, CASH, 80)
	panel.tutorial_targets.hire = offer
	var tip: Label = hud.caption(panel.rows, 29, hud.INK, hud.BOLD)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.text = game.t("shift_tip" if not offer.disabled else "shift_earn")

static func market(panel: CanvasLayer, quote: Dictionary) -> void:
	var game: Node3D = panel.controller
	var store: HbtEconomy = game.economy
	var hud: CanvasLayer = panel.theme_source
	var box := feature(panel, "Business_market", load("res://assets/ui/northpoint/market.png"), 395)
	line(hud, box, game.site_name("market"), 57)
	var service: HbtService = store.facilities.market
	if quote.ready:
		line(hud, box, game.t("site_ready"), 32, Color("#fff394"))
		line(hud, box, game.t("site_projection") % game.money(store.estimated_bay_income("market")), 27)
		var buy := action(panel, box, game.t("unlock") % game.money(quote.cost), game.build_site.bind("market"))
		hud.button_art(buy, CASH, 80)
		panel.tutorial_targets.first_business = buy
	else:
		line(hud, box, game.t("site_needs_level") % [game.site_name(service.prerequisite), quote.level, service.prerequisite_level], 27)
		line(hud, box, game.t("site_needs_rep") % [quote.reputation, service.reputation_gate], 27)
		line(hud, box, game.t("shift_wallet") % [game.money(store.amount("cash")), game.money(quote.cost)], 28, Color("#ffe67f"))
		panel.tutorial_targets.first_business = action(panel, box, game.t("shift_return"), game.return_to_pump)
	if game.camera_rig.adjusted or game.overview or game.selected != "fuel":
		panel.button(box, game.t("shift_locate"), game.locate_market)
