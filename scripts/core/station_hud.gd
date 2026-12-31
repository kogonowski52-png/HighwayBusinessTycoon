extends CanvasLayer

signal serve_requested
signal upgrade_requested
signal lighting_requested
signal view_requested
signal page_requested(page: String)
signal income_requested
signal management_toggled

const REGULAR = preload("res://assets/fonts/OpenSans-Regular.ttf")
const BOLD = preload("res://assets/fonts/OpenSans-Bold.ttf")
const HEAVY = preload("res://assets/fonts/OpenSans-ExtraBold.ttf")
const NOZZLE = preload("res://assets/ui/northpoint/nozzle.svg")
const PUMP = preload("res://assets/ui/northpoint/fuel.tres")
const ROAD = preload("res://assets/ui/icon_road.png")
const STAFF = preload("res://assets/ui/icon_staff.png")
const CASH = preload("res://assets/ui/northpoint/cash.tres")
const NUMERALS = preload("res://assets/fonts/Route17Counter.ttf")
const DIAMOND = preload("res://assets/ui/northpoint/diamond.tres")
const REPUTATION = preload("res://assets/ui/icon_reputation.png")
const EVENT = preload("res://assets/ui/icon_event.png")
const UPGRADE_ART = preload("res://assets/ui/icon_upgrade.png")
const STAGE_ART := [preload("res://assets/ui/icon_stage_1.png"), preload("res://assets/ui/icon_stage_2.png"),
	preload("res://assets/ui/icon_stage_3.png"), preload("res://assets/ui/icon_stage_4.png"), preload("res://assets/ui/icon_stage_5.png")]
const SETTINGS = preload("res://assets/icons/gear.svg")
const SHIELD = preload("res://assets/icons/route_shield.svg")
const UP_ARROW = preload("res://assets/icons/upgrade.svg")
const CARDS = preload("res://assets/ui/icon_cards.png")
const BOLT = preload("res://assets/ui/premium/bolt.png")
const GIFT = preload("res://assets/ui/northpoint/gift.tres")
const REWARD_VIDEO = preload("res://assets/ui/premium/offers/reward_video.png")
const CALENDAR = preload("res://assets/ui/icon_calendar.png")
const HELP = preload("res://assets/ui/icon_help.png")
const NAV := {"sites": UPGRADE_ART, "team": STAFF, "managers": CARDS, "goals": preload("res://assets/ui/icon_goals.png"),
	"shop": GIFT, "boost": BOLT, "free_rewards": REWARD_VIDEO, "pass": CALENDAR, "reward_offer": GIFT, "finance": preload("res://assets/ui/icon_finance.png"), "settings": SETTINGS, "calendar": CALENDAR,
	"rank": REPUTATION, "achievements": REPUTATION, "help": HELP, "licenses": HELP, "privacy": HELP}
const Touch = preload("res://scripts/ui/touch_button.gd")
const IVORY = preload("res://assets/ui/presentation/shell.png")
const ACTION = preload("res://assets/ui/presentation/jade.png")
const UPGRADE = preload("res://assets/ui/presentation/honey.png")
const PETROL = preload("res://assets/ui/presentation/dock.png")
const CREAM_BUTTON = preload("res://assets/ui/presentation/paper.png")
const LAVENDER = preload("res://assets/ui/presentation/lavender.png")
const INK := Color("#0d2046")
const PANEL := Color("#fff9ed")
const RIM := Color("#d2bea1")
const CREAM := Color("#fff8e8")
const GOLD := Color("#956023")
const FADE := Color("#536760")
const MINT := Color("#098c39")

var location: Label
var title: Label
var first_payment: HbtAmount
var shift_step: Label
var shift_hint: Label
var status_row: HBoxContainer
var cash_caption: Label
var cash: Label
var level: Label
var station: Label
var status: Label
var rate: Label
var serve: Button
var upgrade: Button
var upgrade_preview: Button
var rank: Button
var settings: Button
var badges: Dictionary = {}
var lighting: Button
var view: Button
var progress: ProgressBar
var wallet_stats: Dictionary = {}
var wallet_names: Dictionary = {}
var pages: Dictionary = {}
var income: Button
var shown_cash: HbtAmount
var next_cash: HbtAmount
var cash_locale := ""
var cash_pattern := ""
var counting: Tween
var overlay := Control.new()
var active_rewards := 0
var notice: PanelContainer
var top: PanelContainer
var bottom: PanelContainer
var framing: VBoxContainer
var dock: PanelContainer
var inset := Vector4.ZERO
var reward_layer := CanvasLayer.new()
var upgrade_pulse: Tween
var ready_glow := false
var boost_button: Button
var boost_caption: Label
var boost_meter: ProgressBar
var boost_status: Label
var boost_pulse: Tween
var boost_glow := false
var boost_active := false
var reward_pulse: Tween
var wallet_links := {}
var wallet_motion: Dictionary = {}
var wallet_previous: Dictionary = {}
var wallet_targets: Dictionary = {}
var wallet_languages: Dictionary = {}
var detail_icon: TextureRect
var management_body: VBoxContainer
var management_toggle: Button
var management_collapsed := false
var identity: Button
var route_number: Label
var tray: HBoxContainer
var boost_time: Button
var card_face: HBoxContainer
var open_tween: Tween
const NAVY := Color("#07183c")
const BLUE := Color("#0b55c6")
const GREEN := Color("#12af25")
const DOCK_ART := {
	"sites": preload("res://assets/ui/northpoint/build.tres"),
	"team": preload("res://assets/ui/northpoint/crew.tres"),
	"map": preload("res://assets/ui/northpoint/map.tres"),
	"goals": preload("res://assets/ui/northpoint/goals.tres"),
	"shop": preload("res://assets/ui/northpoint/shop.tres")}

func enamel(button: Button, fill: Color, ink := CREAM, radius := 42, pad := 8) -> void:
	for state in ["normal", "hover", "pressed"]:
		var color := fill.lightened(.08) if state == "hover" else fill.darkened(.18) if state == "pressed" else fill
		var face := style(color, fill.darkened(.42), radius, pad)
		face.border_width_bottom = 6
		face.border_width_top = 3
		face.border_color = fill.lightened(.36) if state != "pressed" else NAVY
		face.shadow_color = Color(.01,.04,.16,.68)
		face.shadow_size = 5
		button.add_theme_stylebox_override(state, face)
		button.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", ink)
	button.add_theme_color_override("font_focus_color", ink)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if ink == CREAM:
		button.add_theme_constant_override("outline_size", 5)
		button.add_theme_color_override("font_outline_color", fill.darkened(.58))

func set_collapsed(state: bool, animate := false) -> void:
	if management_collapsed == state:
		return
	management_collapsed = state
	management_body.visible = not state
	card_face.visible = not state
	if open_tween:
		open_tween.kill()
	bottom.modulate.a = 1.0
	if not state and animate:
		bottom.modulate.a = .25
		open_tween = create_tween()
		open_tween.tween_property(bottom, "modulate:a", 1.0, .20)
	resize_management.call_deferred()
	management_toggled.emit()

func _ready() -> void:
	var root := Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top = band(root, false, PETROL)
	top.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	top.resized.connect(position_framing)
	var header := VBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(header)
	header.add_theme_constant_override("separation", 13)
	var hero := HBoxContainer.new()
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(hero)
	identity = action(hero, 0, 100, true)
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.size_flags_stretch_ratio = 2.5
	enamel(identity, NAVY)
	add_badge(identity, "identity")
	var nameplate := HBoxContainer.new()
	identity.add_child(nameplate)
	nameplate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	nameplate.offset_right = -24
	nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	route_number = caption(nameplate, 43, CREAM, HEAVY)
	route_number.custom_minimum_size.x = 100
	route_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var shield := StyleBoxTexture.new()
	shield.texture = SHIELD
	route_number.add_theme_stylebox_override("normal", shield)
	route_number.add_theme_constant_override("outline_size", 5)
	route_number.add_theme_color_override("font_outline_color", NAVY)
	nameplate.add_theme_constant_override("separation", 14)
	title = caption(nameplate, 37, CREAM, HEAVY)
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.add_spacer(false).mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings = action(hero, 104, 100, false)
	enamel(settings, NAVY)
	button_art(settings, SETTINGS, 68)
	settings.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings.pressed.connect(func() -> void: page_requested.emit("settings"))
	pages.settings = settings
	var counter := HEAVY
	var balances := HBoxContainer.new()
	balances.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(balances)
	balances.add_theme_constant_override("separation", 15)
	var treasury := tile(balances, CASH, NAVY, "shop_cash")
	treasury.get_parent().get_parent().size_flags_stretch_ratio = 1.3
	cash_caption = caption(treasury, 17, FADE, HEAVY)
	cash_caption.hide()
	cash = caption(treasury, 34, CREAM, counter)
	cash.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var purse := tile(balances, DIAMOND, NAVY, "shop_gems")
	wallet_names.diamond = caption(purse, 16, CREAM)
	wallet_names.diamond.hide()
	wallet_stats.diamond = caption(purse, 34, CREAM, counter)
	wallet_stats.diamond.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	boost_time = action(balances, 168, 78, false)
	enamel(boost_time, Color("7d41bb"))
	boost_time.pressed.connect(func() -> void: page_requested.emit("boost"))
	balances.add_spacer(false).mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray = HBoxContainer.new()
	header.add_child(tray)
	tray.add_theme_constant_override("separation", 8)
	tray.hide()
	identity.pressed.connect(func() -> void: tray.visible = not tray.visible)
	page_requested.connect(func(_page: String) -> void: tray.hide())
	var rep := tile(tray, REPUTATION, NAVY)
	location = caption(rep, 16, CREAM, HEAVY)
	wallet_names.reputation = caption(rep, 16, CREAM)
	wallet_stats.reputation = caption(rep, 26, CREAM, counter)
	for key in ["rank", "finance", "calendar", "managers", "shop_special"]:
		var item := action(tray, 94, 103, false)
		enamel(item, BLUE, CREAM, 28, 4)
		button_art(item, NAV.get(key, GIFT), 52)
		item.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		item.add_theme_font_size_override("font_size", 19)
		item.pressed.connect(page_requested.emit.bind(key))
		pages[key] = item
	rank = pages.rank
	add_badge(rank, "rank")
	add_badge(pages.calendar, "calendar")
	lighting = action(tray, 105, 97, false)
	lighting.add_theme_font_size_override("font_size", 21)
	lighting.pressed.connect(func() -> void:
		tray.hide()
		lighting_requested.emit())
	framing = VBoxContainer.new()
	root.add_child(framing)
	framing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	framing.set_anchor(SIDE_LEFT, 1.0)
	framing.set_anchor(SIDE_RIGHT, 1.0)
	framing.add_theme_constant_override("separation", 10)
	var atlas := action(framing, 146, 96, false)
	enamel(atlas, BLUE)
	atlas.pressed.connect(func() -> void: page_requested.emit("atlas"))
	pages.atlas = atlas
	boost_button = action(tray, 140, 129, false)
	boost_button.clip_contents = true
	boost_button.add_theme_stylebox_override("normal", sculpted(UPGRADE, 33, 10))
	boost_button.add_theme_stylebox_override("hover", sculpted(UPGRADE, 33, 10))
	boost_button.add_theme_stylebox_override("pressed", sculpted(CREAM_BUTTON, 33, 10))
	var bolt := icon(boost_button, BOLT, 50)
	bolt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	bolt.offset_left = -25
	bolt.offset_right = 25
	bolt.offset_top = 8
	bolt.offset_bottom = 58
	boost_button.pressed.connect(func() -> void: page_requested.emit("boost"))
	boost_caption = boost_line(23, -75, -43)
	boost_status = boost_line(17, -43, -17)
	boost_meter = ProgressBar.new()
	boost_button.add_child(boost_meter)
	boost_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boost_meter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	boost_meter.offset_top = -13
	boost_meter.offset_bottom = -6
	boost_meter.offset_left = 17
	boost_meter.offset_right = -17
	boost_meter.show_percentage = false
	boost_meter.add_theme_stylebox_override("background", style(Color("#b17b47"), Color("#a06d36"), 4, 0))
	boost_meter.add_theme_stylebox_override("fill", style(Color("#fff086"), Color("#dcc565"), 4, 0))
	var rewards := shortcut(framing, "free_rewards", GIFT, ACTION)
	for state in ["normal", "hover", "pressed", "focus"]:
		rewards.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	rewards.add_theme_constant_override("icon_max_width", 119)
	add_badge(rewards, "free_rewards")

	dock = band(root, true, PETROL)
	dock.add_theme_stylebox_override("panel", style(NAVY, Color("425ac0"), 43, 9))
	var tabs := HBoxContainer.new()
	dock.add_child(tabs)
	for page: String in DOCK_ART:
		var tab := action(tabs, 0, 178, false)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_theme_font_size_override("font_size", 32)
		enamel(tab, NAVY, CREAM, 30, 2)
		tab.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		button_art(tab, DOCK_ART[page], 122)
		tab.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		tab.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if page == "map":
			view = tab
			view.pressed.connect(func() -> void:
				tray.hide()
				view_requested.emit())
		else:
			tab.pressed.connect(page_requested.emit.bind("shop_featured" if page == "shop" else page))
			pages[page] = tab
	add_badge(pages.goals, "goals")

	bottom = band(root, true, IVORY)
	var card := VBoxContainer.new()
	bottom.add_child(card)
	bottom.add_theme_stylebox_override("panel", style(PANEL, NAVY, 48, 23))
	card.add_theme_constant_override("separation", 6)
	var heading := HBoxContainer.new()
	card.add_child(heading)
	var top_row := HBoxContainer.new()
	card_face = top_row
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(top_row)
	top_row.add_theme_constant_override("separation", 11)
	detail_icon = icon(top_row, PUMP, 128)
	var detail := VBoxContainer.new()
	top_row.add_child(detail)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level = caption(detail, 24, BLUE, HEAVY)
	station = caption(detail, 46, INK, HEAVY)
	station.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	upgrade_preview = action(top_row, 172, 92, false)
	upgrade_preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button_art(upgrade_preview, UPGRADE_ART, 51)
	upgrade_preview.pressed.connect(func() -> void: page_requested.emit("upgrades"))
	management_toggle = action(heading, 89, 84, false)
	management_toggle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	management_toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	management_toggle.size_flags_stretch_ratio = .10
	management_toggle.pressed.connect(func() -> void:
		set_collapsed(not management_collapsed, get_parent().motion_enabled()))

	management_body = VBoxContainer.new()
	management_body.add_theme_constant_override("separation", 6)
	card.add_child(management_body)
	var details := HBoxContainer.new()
	status_row = details
	details.add_theme_constant_override("separation", 9)
	management_body.add_child(details)
	shift_step = caption(details, 27, Color("ffe497"), HEAVY)
	shift_step.add_theme_stylebox_override("normal", style(NAVY, BLUE, 22, 8))
	shift_step.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shift_step.hide()
	shift_hint = caption(details, 32, INK, HEAVY)
	shift_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	shift_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shift_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shift_hint.hide()
	status = caption(details, 32, INK, HEAVY)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	rate = caption(details, 23, MINT, counter)
	rate.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	progress = ProgressBar.new()
	management_body.add_child(progress)
	progress.custom_minimum_size.y = 14
	progress.max_value = 1.0
	progress.step = 0.0
	progress.show_percentage = false
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.add_theme_stylebox_override("background", style(Color("#cfc0a4"), Color("#af9879"), 8, 0))
	progress.add_theme_stylebox_override("fill", style(Color("#5cad8a"), Color("#2e745a"), 8, 0))
	var actions := HBoxContainer.new()
	management_body.add_child(actions)
	actions.add_theme_constant_override("separation", 9)
	serve = action(actions, 0, 128, true)
	serve.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_art(serve, PUMP, 65)
	upgrade = action(actions, 0, 128, false)
	upgrade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_art(upgrade, UP_ARROW, 65)
	upgrade.add_theme_stylebox_override("normal", sculpted(UPGRADE, 42, 14))
	upgrade.add_theme_stylebox_override("hover", style(Color("#ffe5a8"), Color("#b48443"), 26, 10))
	upgrade.add_theme_stylebox_override("pressed", style(Color("#ecb35e"), Color("#b48443"), 26, 10))
	serve.pressed.connect(func() -> void: serve_requested.emit())
	upgrade.pressed.connect(func() -> void: upgrade_requested.emit())
	income = action(card, 0, 94, false)
	button_art(income, CASH, 54)
	enamel(serve, GREEN)
	enamel(income, GREEN)
	enamel(upgrade, Color("#ffb708"), NAVY)
	enamel(upgrade_preview, BLUE, CREAM, 33)
	serve.add_theme_font_size_override("font_size", 43)
	upgrade.add_theme_font_size_override("font_size", 32)
	income.add_theme_font_size_override("font_size", 38)
	if get_parent().economy.district == "north":
		style_forecourt()
	income.visible = false
	income.pressed.connect(func() -> void: income_requested.emit())
	bottom.minimum_size_changed.connect(func() -> void: resize_management.call_deferred())
	add_child(reward_layer)
	reward_layer.layer = 7
	reward_layer.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visibility_changed.connect(func() -> void: reward_layer.visible = visible)
	get_viewport().size_changed.connect(layout_safe)
	call_deferred("layout_safe")

func band(root: Control, at_bottom: bool, art: Texture2D) -> PanelContainer:
	var panel := PanelContainer.new()
	root.add_child(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", sculpted(art, 45, 18))
	panel.anchor_right = 1.0
	panel.anchor_top = float(at_bottom)
	panel.anchor_bottom = float(at_bottom)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN if at_bottom else Control.GROW_DIRECTION_END
	return panel

static func safe_insets(area: Rect2, screen: Vector2, canvas: Vector2) -> Vector4:
	if not area.has_area() or screen.x <= 0 or screen.y <= 0:
		return Vector4.ZERO
	var ratio := canvas / screen
	return Vector4(maxf(0.0, area.position.x) * ratio.x, maxf(0.0, area.position.y) * ratio.y,
		maxf(0.0, screen.x - area.end.x) * ratio.x, maxf(0.0, screen.y - area.end.y) * ratio.y)

func layout_safe() -> void:
	inset = Vector4.ZERO
	var viewport := get_viewport().get_visible_rect().size
	if OS.has_feature("mobile"):
		inset = safe_insets(Rect2(DisplayServer.get_display_safe_area()), Vector2(get_window().size), viewport)
	apply_safe(inset)

func apply_safe(safe: Vector4) -> void:
	inset = safe
	var width := get_viewport().get_visible_rect().size.x
	var gutter := maxf(22.0, (width - 1150.0) * 0.5)
	for frame in [top, bottom, dock]:
		frame.offset_left = gutter + inset.x
		frame.offset_right = -gutter - inset.z
	top.offset_top = 15.0 + inset.y
	dock.offset_bottom = -12.0 - inset.w
	bottom.offset_bottom = -228.0 - inset.w
	framing.offset_left = -171.0 - gutter - inset.z
	framing.offset_right = -19.0 - gutter - inset.z
	position_framing()

func position_framing() -> void:
	if not is_instance_valid(framing):
		return
	var edge := top.get_global_rect().end.y + 13.0
	framing.offset_top = edge
	framing.offset_bottom = edge

func resize_management() -> void:
	bottom.offset_top = bottom.offset_bottom - bottom.get_combined_minimum_size().y

func add_badge(button: Button, key: String) -> void:
	var pin := Panel.new()
	button.add_child(pin)
	pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pin.add_theme_stylebox_override("panel", style(Color("#f6bf69"), Color("#723729"), 18, 0))
	pin.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pin.offset_left = -31
	pin.offset_right = -9
	pin.offset_top = 9
	pin.offset_bottom = 31
	pin.hide()
	badges[key] = pin

func set_boost(left: int, cap: int, time_text: String, active_text: String, status: String, motion: bool) -> void:
	if not is_instance_valid(boost_button):
		return
	boost_caption.text = "×2  " + time_text if left > 0 else "BOOST ×2"
	boost_status.text = status
	boost_time.visible = left > 0
	boost_time.text = "×2 " + time_text
	boost_button.tooltip_text = "%s · %s" % [active_text + " · " + time_text if left > 0 else "BOOST ×2", status]
	boost_meter.max_value = cap
	boost_meter.value = left
	var active := left > 0
	if active != boost_active:
		boost_active = active
		var face := sculpted(UPGRADE if active else CREAM_BUTTON, 33, 10)
		boost_button.add_theme_stylebox_override("normal", face)
		boost_button.add_theme_stylebox_override("hover", face)
	cash.add_theme_color_override("font_color", Color("#ffdd59") if left > 0 else CREAM)
	var glow := left > 0 and motion
	if boost_glow == glow:
		return
	boost_glow = glow
	if boost_pulse != null:
		boost_pulse.kill()
	boost_button.modulate = Color.WHITE
	if glow:
		boost_pulse = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		boost_pulse.tween_property(boost_button, "modulate", Color(1.21, 1.15, .87), .76)
		boost_pulse.tween_property(boost_button, "modulate", Color.WHITE, .76)

func boost_line(font_size: int, top_offset: float, bottom_offset: float) -> Label:
	var line := caption(boost_button, font_size, INK, HEAVY)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	line.offset_left = 8
	line.offset_right = -8
	line.offset_top = top_offset
	line.offset_bottom = bottom_offset
	line.clip_text = true
	line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return line

func shortcut(parent: Control, page: String, icon_art: Texture2D, paint: Texture2D) -> Button:
	var control := action(parent, 146, 88, false)
	control.add_theme_stylebox_override("normal", sculpted(paint, 34, 8))
	if paint == ACTION:
		control.add_theme_color_override("font_color", CREAM)
	control.add_theme_font_size_override("font_size", 20)
	control.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	control.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	control.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button_art(control, icon_art, 41)
	control.pressed.connect(func() -> void: page_requested.emit(page))
	pages[page] = control
	return control

func set_reward_pin(ready: bool, animated: bool) -> void:
	var pin: Control = badges.free_rewards
	pin.visible = ready
	if ready and animated:
		if reward_pulse == null or not reward_pulse.is_running():
			pin.pivot_offset = pin.size * .5
			reward_pulse = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
			reward_pulse.tween_property(pin, "scale", Vector2.ONE * 1.18, .7)
			reward_pulse.tween_property(pin, "scale", Vector2.ONE, .7)
	elif reward_pulse != null:
		reward_pulse.kill()
		pin.scale = Vector2.ONE

func set_upgrade_ready(enabled: bool, motion: bool) -> void:
	var glow := enabled and motion
	if ready_glow == glow:
		return
	ready_glow = glow
	if upgrade_pulse != null:
		upgrade_pulse.kill()
	upgrade.modulate = Color.WHITE
	if glow:
		upgrade_pulse = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		upgrade_pulse.tween_property(upgrade, "modulate", Color(1.15, 1.10, 0.99), 0.67)
		upgrade_pulse.tween_property(upgrade, "modulate", Color.WHITE, 0.67)

func tile(parent: Control, texture: Texture2D, tint: Color, destination := "") -> VBoxContainer:
	var shell := PanelContainer.new()
	parent.add_child(shell)
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.add_theme_stylebox_override("panel", style(tint, Color("375483"), 44, 8))
	var row := HBoxContainer.new()
	shell.add_child(row)
	row.add_theme_constant_override("separation", 4)
	icon(row, texture, 75)
	var body := VBoxContainer.new()
	row.add_child(body)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not destination.is_empty():
		var plus := action(row, 75, 75, false)
		plus.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		plus.text = "+"
		plus.add_theme_font_size_override("font_size", 34)
		enamel(plus, GREEN, CREAM, 38, 0)
		plus.pressed.connect(func() -> void: page_requested.emit(destination))
		wallet_links[destination] = plus
	return body

func caption(parent: Control, font_size: int, color: Color, font: Font = BOLD) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func icon(parent: Control, texture: Texture2D, side: int) -> TextureRect:
	var image := TextureRect.new()
	parent.add_child(image)
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(side, side)
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image

func button_art(button: Button, picture: Texture2D, width: int) -> void:
	button.icon = picture
	button.add_theme_constant_override("icon_max_width", width)
	button.add_theme_constant_override("h_separation", 6)

func action(parent: Control, width: int, height: int, primary: bool) -> Button:
	var button := Touch.new()
	parent.add_child(button)
	button.custom_minimum_size = Vector2(width, height)
	button.add_theme_font_override("font", HEAVY)
	button.add_theme_font_size_override("font_size", 28 if height > 82 else 24)
	var normal := Color("#32846e") if primary else PANEL
	var text := CREAM if primary else INK
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var fill := normal
		match state:
			"hover": fill = normal.lightened(0.12)
			"pressed": fill = normal.darkened(0.12)
			"focus": fill = Color.TRANSPARENT
			"disabled": fill = Color("#e7decc")
		button.add_theme_stylebox_override(state, style(fill, GOLD if state == "focus" else RIM, 18, 10))
	if primary:
		button.add_theme_stylebox_override("normal", sculpted(ACTION, 42, 13))
	else:
		button.add_theme_stylebox_override("normal", sculpted(CREAM_BUTTON, 42, 13))
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(key, text)
	button.add_theme_color_override("font_disabled_color", Color("#68756a"))
	return button

func style(fill: Color, border: Color, radius: int, padding: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(2)
	box.border_width_bottom = 3
	box.set_corner_radius_all(radius)
	if fill.a >= 0.96 and radius >= 17:
		box.shadow_size = 4
		box.shadow_offset = Vector2(0, 3)
		box.shadow_color = Color(0.12, 0.18, 0.21, 0.16)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_content_margin(side, padding)
	return box

func sculpted(texture: Texture2D, corner: int, padding: int) -> StyleBoxTexture:
	var style_box := StyleBoxTexture.new()
	style_box.texture = texture
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style_box.set_texture_margin(side, corner)
		style_box.set_content_margin(side, padding)
	return style_box

func style_forecourt() -> void:
	# Reserve the skip button's height before the tutorial appears.
	status_row.custom_minimum_size.y = 61
	var panel := style(PANEL, NAVY, 48, 11)
	panel.set_border_width_all(6)
	bottom.add_theme_stylebox_override("panel", panel)
	detail_icon.custom_minimum_size = Vector2(159, 136)
	level.add_theme_stylebox_override("normal", style(NAVY, Color("174588"), 18, 5))
	level.add_theme_color_override("font_color", CREAM)
	level.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	station.add_theme_font_size_override("font_size", 49)
	rate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rate.add_theme_font_size_override("font_size", 26)
	progress.custom_minimum_size.y = 14
	progress.add_theme_stylebox_override("fill", style(Color("18cc82"), Color("067c65"), 10, 0))
	button_art(income, CASH, 79)
	income.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	for state in ["normal", "hover", "pressed"]:
		var face := sculpted(preload("res://assets/ui/northpoint/serve.svg"), 45, 8)
		if state == "pressed":
			face.modulate_color = Color(.82,.88,.86)
		income.add_theme_stylebox_override(state, face)
	button_art(serve, NOZZLE, 105)
	button_art(upgrade, UP_ARROW, 90)
	serve.add_theme_font_size_override("font_size", 47)
	upgrade.add_theme_font_size_override("font_size", 39)
	for button: Button in [serve, upgrade]:
		button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var left := 69 if button == serve else 19
		var art := preload("res://assets/ui/northpoint/serve.svg") if button == serve else preload("res://assets/ui/northpoint/buy.svg")
		for state in ["normal", "hover", "pressed"]:
			var skin := sculpted(art, 50, 12)
			skin.content_margin_left = left
			if state == "pressed":
				skin.modulate_color = Color(.91,.91,.91)
				skin.content_margin_top = 18
				skin.content_margin_bottom = 6
			button.add_theme_stylebox_override(state, skin)
		var off := style(Color("e5dfcd"), Color("ac9e85"), 42, 12)
		off.content_margin_left = left
		off.set_border_width_all(4)
		off.border_width_bottom = 7
		button.add_theme_stylebox_override("disabled", off)
		button.add_theme_color_override("font_disabled_color", Color("535963"))
		button.add_theme_color_override("icon_disabled_color", Color(1,1,1,.65))
		button.add_theme_constant_override("h_separation", 3)
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var focus := style(Color.TRANSPARENT, Color("1552a3"), 44, 0)
		focus.set_border_width_all(4)
		button.add_theme_stylebox_override("focus", focus)

func show_filling(active: bool, fraction: float, action_text: String) -> void:
	var ink := Color.TRANSPARENT if serve.disabled else Color("06461c")
	if not serve.get_theme_color("font_outline_color").is_equal_approx(ink):
		serve.add_theme_color_override("font_outline_color", ink)
	serve.text = "%d%%" % floori(100.0 * fraction) if active else action_text

func update_cash(value: HbtAmount, locale: String, pattern: String, animate: bool, live_quote := false) -> void:
	var locale_changed := cash_locale != locale
	var in_motion := counting != null and counting.is_running()
	var sync_price := live_quote and not upgrade.disabled and shown_cash != null and shown_cash.compare(value) != 0
	if next_cash != null and next_cash.compare(value) == 0 and not locale_changed and (animate or not in_motion) and not sync_price:
		return
	if in_motion:
		counting.kill()
	cash.modulate = Color.WHITE
	next_cash = value
	cash_locale = locale
	cash_pattern = pattern
	if shown_cash == null or not animate or locale_changed or shown_cash.compare(value) == 0:
		display_cash(value)
		return
	var origin := shown_cash
	var growing := value.compare(origin) > 0
	if live_quote and (not growing or not upgrade.disabled):
		display_cash(value)
		if growing:
			# Animate emphasis only. A second purchase cancels this tween above.
			cash.modulate = Color(1.0, .80, .20)
			counting = create_tween().set_trans(Tween.TRANS_SINE)
			counting.tween_property(cash, "modulate", Color.WHITE, .48)
		return
	var distance := value.minus(origin) if growing else origin.minus(value)
	counting = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	counting.tween_method(func(step: int) -> void:
		var moved := distance.times(step).divided(1000)
		display_cash(origin.plus(moved) if growing else origin.minus(moved)), 0, 1000, 0.38)
	if growing:
		cash.modulate = Color(1.30, 1.16, 1.04)
		counting.parallel().tween_property(cash, "modulate", Color.WHITE, 0.34)

func display_cash(value: HbtAmount) -> void:
	shown_cash = value
	cash.text = cash_pattern % value.compact(cash_locale)

func update_balance(key: String, value: HbtAmount, locale: String, motion: bool) -> void:
	var label: Label = wallet_stats[key]
	var before: HbtAmount = wallet_previous.get(key)
	var target: HbtAmount = wallet_targets.get(key)
	var language_changed: bool = wallet_languages.get(key, "") != locale
	if target != null and target.compare(value) == 0 and not language_changed and motion:
		return
	if wallet_motion.has(key):
		wallet_motion[key].kill()
	wallet_targets[key] = value
	wallet_languages[key] = locale
	if before == null or not motion or language_changed or before.compare(value) == 0:
		wallet_previous[key] = value
		label.text = value.compact(locale)
		return
	var upward := value.compare(before) > 0
	var distance := value.minus(before) if upward else before.minus(value)
	var count := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	wallet_motion[key] = count
	count.tween_method(func(tick: int) -> void:
		var moved := distance.times(tick).divided(100)
		var shown := before.plus(moved) if upward else before.minus(moved)
		wallet_previous[key] = shown
		label.text = shown.compact(locale), 0, 100, 0.27)

func animate_reward(origin: Vector2, direct: bool, currency := "cash") -> void:
	if not visible or active_rewards >= 3 or not get_viewport().get_visible_rect().has_point(origin):
		return
	active_rewards += 1
	var reward := icon(overlay, DIAMOND if currency == "diamond" else CASH, 79)
	reward.size = Vector2(79, 79)
	reward.position = origin - reward.size * 0.5
	reward.pivot_offset = reward.size * 0.5
	var destination: Control = wallet_stats.diamond if currency == "diamond" else cash if direct or not income.is_visible_in_tree() else income
	var target := destination.get_global_rect().get_center() - reward.size * 0.5
	var flight := create_tween()
	flight.tween_property(reward, "position:y", reward.position.y - 73, 0.20).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	flight.tween_property(reward, "position", target, 0.46).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	flight.parallel().tween_property(reward, "scale", Vector2(0.54, 0.54), 0.46)
	flight.parallel().tween_property(reward, "modulate:a", 0.1, 0.44)
	flight.tween_callback(func() -> void:
		active_rewards -= 1
		reward.queue_free())

func announce(message: String, picture: Texture2D, animate: bool) -> void:
	if is_instance_valid(notice):
		notice.queue_free()
	notice = PanelContainer.new()
	overlay.add_child(notice)
	var banner := notice
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	banner.offset_left = -305
	banner.offset_right = 305
	banner.offset_top = 236 + inset.y
	banner.add_theme_stylebox_override("panel", sculpted(PETROL, 35, 14))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 13)
	banner.add_child(row)
	icon(row, picture, 70)
	var label := caption(row, 30, CREAM, HEAVY)
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var reveal := banner.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if animate:
		banner.modulate.a = 0.0
		reveal.tween_property(banner, "modulate:a", 1.0, 0.25)
	reveal.tween_interval(2.10)
	reveal.tween_property(banner, "modulate:a", 0.0, 0.30)
	reveal.tween_callback(banner.queue_free)

func blocks_world(point: Vector2) -> bool:
	return overlaps_world(Rect2(point, Vector2.ONE))

func overlaps_world(bounds: Rect2) -> bool:
	if not visible:
		return false
	for frame: Control in [identity, settings, cash.get_parent().get_parent().get_parent(),
			wallet_stats.diamond.get_parent().get_parent().get_parent(), boost_time, tray,
			pages.atlas, pages.free_rewards, bottom, dock]:
		if frame.is_visible_in_tree() and frame.get_global_rect().intersects(bounds):
			return true
	return false
