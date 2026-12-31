extends Node3D

const Finish = preload("res://scripts/art/north_finish.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const CREAM := Color("#fff0c7")
const GOLD := Color("#ffd081")
const MINT := Color("#c1f6dd")

const MARKET_AT := Vector3(-6.13, 0.0, -4.73)
const CANOPY_AT := Vector3(1.05, 0.0, 0.48)
const ISLAND_AT := Vector3(1.45, 0.0, 0.49)
const PRICE_AT := Vector3(8.17, 0.0, 3.70)
const HOSE_SOCKET := Vector3(0.54, 1.12, 0.15)
const SHELTERS := ["canopy_worn", "canopy_rehab", "canopy_service", "canopy_cantilever", "canopy_ridge"]
const STUDIES := ["canopy_arc", "canopy_ridge", "canopy_terrace"]
const SIGNAGE := {
	"canopy_arc": [Vector3(0.20, 4.28, 2.239), "NORTHPOINT", 0.34],
	"canopy_terrace": [Vector3(0.16, 4.10, 2.253), "NORTHPOINT", 0.332],
}

var structure: Node3D
var meter: MeshInstance3D
var newest_module: Node3D
var marquee: Node3D
var illumination: ShaderMaterial
var canopy: Node3D
var pump: Node3D
var market: Node3D
var market_open := false

# Offsets track the centre of the fascia of the four upgraded roofs.
static func mount_lights(roof: Node3D, tier: int) -> Node3D:
	var centre := [Vector3(0,3.73,1.51), Vector3(0,3.65,1.66),
		Vector3(0,3.84,1.81), Vector3(0,4.03,1.96)]
	var sign := Art.place(roof, "architecture", "north_marquee", centre[clampi(tier,2,5)-2])
	lit_trim(sign, "Skyline")
	return sign

static func lit_trim(sign: Node3D, part: String) -> void:
	Finish.enamel(sign)
	var lenses := ShaderMaterial.new()
	lenses.shader = preload("res://assets/materials/north_lamps.gdshader")
	lenses.set_shader_parameter("gain", 1.0)
	var face: MeshInstance3D = sign.find_child(part, true, false)
	for i in face.mesh.get_surface_count():
		if face.mesh.surface_get_material(i).resource_name == "Light":
			face.set_surface_override_material(i, lenses)
	sign.set_meta(&"lamps", lenses)

func setup(level: int, study := "") -> void:
	if is_instance_valid(structure):
		remove_child(structure)
		structure.queue_free()
	structure = Node3D.new()
	structure.name = "StationArchitecture"
	add_child(structure)
	market = null
	build_market()
	var shelter: String = study if study in STUDIES else SHELTERS[clampi(level, 1, SHELTERS.size()) - 1]
	var starter := level <= 3 and study.is_empty()
	var shift := Vector3(1.65, 0, 0) if starter else Vector3.ZERO
	canopy = Art.place(structure, "architecture", shelter, CANOPY_AT + shift)
	if SIGNAGE.has(shelter):
		var sign_spec: Array = SIGNAGE[shelter]
		Art.sign(canopy, sign_spec[0], sign_spec[1], sign_spec[2], CREAM)
	elif level >= 4:
		canopy.position.x = -1.30
	pump = Art.place(structure, "architecture", "pump_vintage" if level == 1 else "pump_north", ISLAND_AT + shift + (Vector3(0,0,.50) if starter else Vector3.ZERO))
	Finish.enamel(canopy)
	marquee = mount_lights(canopy, level) if level >= 2 and study.is_empty() else null
	illumination = marquee.get_meta(&"lamps") if marquee else null
	Finish.enamel(pump)
	var contacts: Array[Transform3D] = [Finish.footprint(pump.position + Vector3(.13,.027,-.08), 3.14, 2.17)]
	if starter:
		var display := Art.place(structure, "architecture", "north_booth", Vector3(5.28, 0, -1.02))
		Finish.enamel(display)
		contacts.append(Finish.footprint(display.position + Vector3.UP * .043, 3.40, 2.4))
		contacts.append(Finish.footprint(Vector3(2.94, .031, .44), 7.57, 3.21))
	var price := Art.place(structure, "architecture", "price_sign", PRICE_AT)
	Art.sign(price, Vector3(0.16, 3.246, 0.246), "NORTHPOINT", 0.198, CREAM)
	Art.sign(price, Vector3(0, 2.685, 0.298), "95  5.89", 0.226, MINT)
	Art.sign(price, Vector3(0, 2.291, 0.298), "98  6.39", 0.219, GOLD)
	Art.contact(structure, Vector3(-6.18, 0.018, -4.65), 8.8, 6.35)
	Finish.footprints(structure, contacts)
	Art.contact(structure, canopy.position + Vector3.UP * .020, 4.2 if level == 1 else 8.4, 2.08)
	Art.contact(structure, Vector3(8.17, 0.018, 3.7), 2.04, 1.88)

	var screen := BoxMesh.new()
	screen.size = Vector3(0.434, 0.058, 0.007)
	var finish := StandardMaterial3D.new()
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.albedo_color = MINT
	meter = MeshInstance3D.new()
	meter.mesh = screen
	meter.material_override = finish
	meter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	meter.position = pump.position + Vector3(-.042, 1.556, .524)
	structure.add_child(meter)
	newest_module = null
	for tier in range(2, level + 1):
		newest_module = Art.place(structure, "architecture", "stage_%d" % tier)
	if level >= 2:
		var seat := structure.find_child("stage_2", false, false) as Node3D
		if seat:
			Art.sign(seat, Vector3(5.31, 2.86, -0.762), "PIT STOP", 0.205, CREAM)

func set_market_open(opened: bool) -> void:
	if market_open == opened:
		return
	market_open = opened
	if is_instance_valid(structure):
		build_market()

func build_market() -> void:
	if is_instance_valid(market):
		structure.remove_child(market)
		market.queue_free()
	market = Art.place(structure, "architecture", "market" if market_open else "market_shuttered", MARKET_AT)
	if market_open:
		dress_market(market)
	else:
		Art.sign(market, Vector3(-0.57, 2.145, 1.775), "NORTHPOINT", 0.225, CREAM)

static func dress_market(building: Node3D) -> void:
	var facade := Art.place(building, "architecture", "market_front")
	var face: MeshInstance3D = facade.find_child("Storefront", true, false)
	var display := Art.surface_shader("north_display", preload("res://assets/materials/north_display.gdshader"))
	for i in face.mesh.get_surface_count():
		var finish := face.mesh.surface_get_material(i).resource_name
		face.set_surface_override_material(i, display if finish == "Tint" else Finish.material("Ceramic"))
	var sign := Art.sign(building, Vector3(0, 3.8, 3.24), "MARKET", 1.026, CREAM)
	sign.outline_size = 7
	sign.outline_modulate = Color("#482918")

func hose_anchor() -> Vector3:
	return pump.to_global(HOSE_SOCKET)

func set_service_progress(progress: float) -> void:
	meter.scale.x = maxf(progress, 0.055)
	meter.position.x = pump.position.x - 0.26 + 0.217 * meter.scale.x

func animate_construction() -> void:
	if marquee:
		illumination.set_shader_parameter("gain", .45)
		var pulse := marquee.create_tween().set_trans(Tween.TRANS_SINE)
		pulse.tween_property(illumination,"shader_parameter/gain",1.85,.27)
		pulse.parallel().tween_property(marquee,"scale",Vector3.ONE * 1.09,.27)
		pulse.tween_property(illumination,"shader_parameter/gain",1.0,.48)
		pulse.parallel().tween_property(marquee,"scale",Vector3.ONE,.48)
	if is_instance_valid(newest_module):
		Art.settle(canopy)
		Art.settle(newest_module)
