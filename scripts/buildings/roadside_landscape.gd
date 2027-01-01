extends Node3D

const Batch = preload("res://scripts/art/scenery_batch.gd")
const Finish = preload("res://scripts/art/north_finish.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Kit = preload("res://scripts/buildings/model_kit.gd")
const GROUND = preload("res://assets/materials/ground.gdshader")
const CONTACT = preload("res://assets/materials/contact.gdshader")
const PAVING_NOISE = preload("res://assets/textures/paving_noise.png")
const WATER = preload("res://assets/materials/retention_water.gdshader")
const WOODS = preload("res://assets/materials/north_woods.gdshader")
const GROVE = preload("res://assets/materials/north_grove.gdshader")
const WIND = preload("res://assets/materials/foliage_wind.gdshader")
const POND_AT := Vector3(3.5, -0.007, -26.55)
const POND_SCALE := Vector3(12.2, 1.0, 4.50)
const CREAM := Color("#ece4ba")
const WHITE := Color("#e4e5d3")
const GOLD := Color("#e7bb69")
const CURB := Color("#b9b9a5")

var rng := RandomNumberGenerator.new()
var stamps: Dictionary = {}
var breeze := ShaderMaterial.new()
var terrain_finish: Material
var forecourt_finishes: Array[ShaderMaterial] = []
var oil_marks: ShaderMaterial
var woods := Node3D.new()
var grove := Node3D.new()

var garage_span := Node3D.new()
var west_span := Node3D.new()

func _ready() -> void:
	add_child(west_span)
	add_child(garage_span)
	rng.seed = 174126
	grove.name = "LakesideGrove"
	add_child(grove)
	woods.name = "Woodland"
	add_child(woods)
	breeze.shader = WIND
	var plain := ground(Vector3(0, -0.35, -2), Vector3(544, 0.61, 580),
		Color("#486125"), Color("#99a442"), 0.30)
	terrain_finish = plain.material_override
	pavement()
	extension_paving()
	road_marking()
	furniture()
	forecourt_wear()
	scenic_edge()
	landscape_belt()
	treeline()
	planting()
	forecourt_garden()
	extension_landscaping()
	for tint in stamps:
		var shape := BoxMesh.new()
		shape.size = Vector3.ONE
		batch(shape, stamps[tint], Kit.material(tint), false)
	garage_span.hide()
	Batch.compact(self)
	garage_span.show()


func pavement() -> void:
	var blacktop := Color("#48565f")
	var worn := Color("#6a7372")
	var concrete := Color("#a4a28e")
	var paving := Color("#b8a487")
	ground(Vector3(23.15, -0.023, 5.53), Vector3(25.85, 0.049, 3.38), blacktop, worn, 0.11)
	ground(Vector3(32.13, -0.028, -4.01), Vector3(30.78, 0.048, 15.17), concrete, worn, 0.11)
	ground(Vector3(46.11, -0.015, 3.16), Vector3(4.24, 0.030, 11.82), blacktop, worn, 0.10)
	ground(Vector3(36.86, -0.017, 3.07), Vector3(3.44, 0.035, 11.51), blacktop, worn, 0.10)
	ground(Vector3(0, -0.035, 10.50), Vector3(127.0, 0.053, 8.64), concrete, paving, 0.20, 0.70, Vector2.ZERO, false, 0.54, 0.50)
	ground(Vector3(0, -0.016, 10.50), Vector3(127.0, 0.036, 7.34), blacktop, worn, 0.29, 0.65, Vector2.ZERO, true, 0.87, 0.16)
	ground(Vector3(-0.4, -0.041, -1.70), Vector3(21.27, 0.075, 14.08), concrete, paving, 0.12, 0.87)
	var plaza := ground(Vector3(0.08, -0.01, 2.21), Vector3(17.58, 0.029, 6.67),
		Color("#9f846f"), Color("#d9b393"), .133, .78, Vector2(.852, .512), false, .33)
	forecourt_finishes.append(plaza.material_override as ShaderMaterial)
	for x in [-8.96, 7.37]:
		var approach := ground(Vector3(x, -0.010, 5.73), Vector3(4.10, 0.036, 2.51),
			Color("#9f846f"), Color("#d9b393"), .133, .78, Vector2(.852, .512), false, .33)
		forecourt_finishes.append(approach.material_override as ShaderMaterial)
	Art.place(self, "landscape", "promenade")
	var shade: Array[Transform3D] = [
		Finish.footprint(Vector3(-6.11,.018,-.93),11.54,1.86),
		Finish.footprint(Vector3(-6.11,.179,-1.98),10.85,1.63),
		Finish.footprint(Vector3(-8.1,.181,-1.51),2.44,1.03),
		Finish.footprint(Vector3(-3.32,.181,-1.54),1.76,1.56),
		Finish.footprint(Vector3(-7.81,.019,-13.49),13.1,2.1),
		Finish.footprint(Vector3(8.68,.016,-13.15),9.48,1.54),
		Finish.footprint(Vector3(-.2,.018,-15.47),2.23,1.63)]
	Finish.footprints(self, shade)
	ground(Vector3(-12.08, -0.014, -3.51), Vector3(2.92, 0.035, 20.78), blacktop, worn, 0.19, 0.67, Vector2.ZERO, false, 0.47)
	ground(Vector3(-1.40, -0.013, -11.79), Vector3(27.30, 0.037, 2.75), blacktop, worn, 0.19, 0.62, Vector2.ZERO, false, 0.45)
	ground(Vector3(12.01, -0.013, -2.59), Vector3(3.13, 0.037, 18.97), blacktop, worn, 0.17, 0.62, Vector2.ZERO, false, 0.41)
	for pos in [Vector3(-15.65, -0.019, -4.78), Vector3(-7.89, -0.012, -13.50),
		Vector3(8.48, -0.012, -13.62), Vector3(11.46, -0.012, -5.19)]:
		ground(pos, Vector3(6.4, 0.034, 2.42),
			Color("#aaa08a"), Color("#c4ae8e"), 0.104, 0.63, Vector2(0.68, 0.451))
	ground(Vector3(-19.44, -0.018, -4.66), Vector3(14.34, 0.036, 4.90), concrete, paving, 0.11)
	for edge in [-25.83, -22.97, -20.11]:
		stamp(Vector3(edge, 0.015, -5.75), Vector3(0.074, 0.016, 3.32), WHITE)
	ground(Vector3(-7.10, -0.007, -8.95), Vector3(7.88, 0.039, 4.11), concrete, paving, 0.11)
	for edge in [-10.87, -8.46, -5.88, -3.24]:
		stamp(Vector3(edge, 0.016, -8.60), Vector3(0.074, 0.016, 2.84), WHITE)
	for pair in [[-7.13, 3.92], [-1.08, 4.52], [4.83, 3.4]]:
		ground(Vector3(pair[0], -0.003, -8.17), Vector3(pair[1], 0.051, 1.19),
			Color("#acac91"), Color("#bea98b"), 0.1, 0.64, Vector2(0.53, 0.36))

func road_marking() -> void:
	for i in range(-18, 19):
		stamp(Vector3(i * 3.33, 0.008, 10.5), Vector3(1.55, 0.013, 0.084), CREAM)
	for x in [15.8, 20.75, 25.70, 30.65]:
		stamp(Vector3(x + 2.25, 0.014, 5.41), Vector3(0.10, 0.015, 1.78), WHITE)
	for z in [-2.15, -5.21, -8.54, -11.55]:
		stamp(Vector3(25.6, 0.011, z), Vector3(11.80, 0.015, 0.083), GOLD)
	for z in [7.10, 13.90]:
		stamp(Vector3(0, 0.011, z), Vector3(87.4, 0.013, 0.083), WHITE)
		stamp(Vector3(0, -0.001, z + signf(z - 10.5) * 0.34), Vector3(89, 0.015, 0.07), Color("#777d6d"))
	for x in [-6.15, -3.06, 0.0, 3.04, 9.93]:
		stamp(Vector3(x, 0.048, 5.68), Vector3(2.85 if x < 9.0 else 0.52, 0.101, 0.22), CURB)
	for i in range(7):
		stamp(Vector3(-9.63 + i * 1.18, 0.019, 0.54), Vector3(0.071, 0.014, 1.80), WHITE)
	for i in range(5):
		stamp(Vector3(-6.51 + i * 0.21, 0.017, 1.68), Vector3(0.093, 0.012, 1.81), CREAM)
		stamp(Vector3(-12.84 + i * 0.375, 0.012, -4.8), Vector3(0.19, 0.013, 1.28), WHITE)
	for x in [-8.98, 7.46]:
		stamp(Vector3(x, 0.026, 4.5), Vector3(0.09, 0.016, 0.96), WHITE)
		stamp(Vector3(x - 0.17, 0.026, 4.85), Vector3(0.09, 0.016, 0.46), WHITE, -0.75)
		stamp(Vector3(x + 0.17, 0.026, 4.85), Vector3(0.09, 0.016, 0.46), WHITE, 0.75)
	for x in [-9.80, -1.41, 5.70, 9.78]:
		for j in range(3):
			stamp(Vector3(x + (j - 1) * 0.22, 0.016, -10.57),
				Vector3(0.088, 0.014, 0.41), WHITE)
	for x in [-13.83, 13.88]:
		for i in range(5):
			stamp(Vector3(x, 0.014, 2.43 - i * 2.78), Vector3(0.1, 0.012, 1.1), GOLD)

func extension_paving() -> void:
	var asphalt := Color("#686e71")
	var wear := Color("#8e9180")
	ground(Vector3(-24.1, -0.012, 3.67), Vector3(25.5, 0.032, 2.05), asphalt, wear, 0.14, 0.85)
	ground(Vector3(-26.55, -0.013, -3.75), Vector3(17.34, 0.034, 1.68), asphalt, wear, 0.12, 0.82)
	ground(Vector3(-33.2, -0.016, -0.07), Vector3(14.55, 0.039, 6.47), Color("#96a39a"), wear, 0.13, 0.83)
	ground(Vector3(-31.9, -0.020, -6.77), Vector3(8.86, 0.042, 5.47), Color("#98998a"), wear, 0.14, 0.84)
	ground(Vector3(48.9, -0.019, -3.20), Vector3(5.0, 0.042, 17.7), asphalt, wear, 0.12, 0.76)
	ground(Vector3(46.2, -0.020, -12.38), Vector3(8.56, 0.043, 4.3), Color("#aaa18a"), wear, 0.12, 0.80)
	for x in [-27.36, -30.38, -33.48, -36.55]:
		stamp(Vector3(x, 0.019, -0.04), Vector3(0.075, 0.012, 3.84), Color("#b0e3cb"))
	for x in [-28.79, -31.93, -35.05]:
		stamp(Vector3(x, 0.019, 1.98), Vector3(1.98, 0.012, 0.14), Color("#b0e3cb"))
	for z in [-5.88, -9.15, -12.25]:
		stamp(Vector3(37.55, 0.013, z), Vector3(8.55, 0.014, 0.074), GOLD)
	for z in [-10.84, -7.45]:
		stamp(Vector3(41.78, 0.013, z), Vector3(0.074, 0.013, 2.17), GOLD)
	for x in [-35.46, -31.86, -28.27]:
		stamp(Vector3(x, 0.023, -5.35), Vector3(0.081, 0.017, 1.39), CREAM)
	Art.place(self, "landscape", "lamp", Vector3(-26.75, 0, 4.83))
	Art.place(self, "landscape", "lamp", Vector3(48.21, 0, -12.0), PI)
	Art.place(self, "landscape", "cactus", Vector3(-37.7, 0, -6.3), 0.41)
	Art.place(self, "landscape", "hedge", Vector3(-40.65, 0, -1.5), 0.4)

func furniture() -> void:
	var lamp_positions: Array[Transform3D] = []
	for pos in [Vector3(-11.15, 0, 4.78), Vector3(8.145, 0, 2.81),
		Vector3(16.40, 0, 3.1), Vector3(-21.61, 0, 7.08),
		Vector3(15.09, 0, -9.78), Vector3(-12.72, 0, -12.79),
		Vector3(-3.09, 0, 14.8), Vector3(11.28, 0, 14.8)]:
		lamp_positions.append(transform_at(pos, PI if pos.z > 14.0 else 0.0, 1.0))
	batch(Art.extract_mesh("landscape", "lamp"), lamp_positions)
	Art.place(garage_span,"landscape","lamp",Vector3(5.5,0,-11.25))
	var rail_transforms: Array[Transform3D] = []
	for z in [6.48, 14.91]:
		for x in ([-24.1, -20.12, -16.14] if z < 8.0 else [-24.1, -20.12, -16.14, 17.8, 21.78, 25.76]):
			rail_transforms.append(transform_at(Vector3(x, 0.0, z), 0.0, 1.0))
	for x in [19.06, 23.04, 27.02, 31.0, 34.98, 38.96, 42.94]:
		rail_transforms.append(transform_at(Vector3(x, 0.0, -12.51), 0.0, 1.0))
	batch(Art.extract_mesh("landscape", "rail"), rail_transforms)
	var freight_stores: Array[Transform3D] = [transform_at(Vector3(18.18, 0, -11.47), 0.18, 1.16),
		transform_at(Vector3(28.38, 0, -12.12), 0.05, 1.08), transform_at(Vector3(12.68, 0, -15.71), -PI * 0.5, 0.79)]
	batch(Art.extract_mesh("landscape", "service_yard"), freight_stores)
	var compressors: Array[Transform3D] = [transform_at(Vector3(8.65, 0.022, 0.31), 0.28, 1.07),
		transform_at(Vector3(13.14, 0.025, -15.9), -0.82, 0.86)]
	batch(Art.extract_mesh("landscape", "air_service"), compressors)
	var tower := Art.place(self, "landscape", "water_tower", Vector3(-19.38, -0.018, -19.13), 0.12)
	Art.sign(tower, Vector3(0.02, 4.23, 1.085), "R17", 0.436, CREAM)
	var sign_board := Art.place(self, "landscape", "billboard", Vector3(16.89, 0, 0.92), -0.17)
	Art.sign(sign_board, Vector3(0, 2.93, 0.178), "NORTHPOINT", 0.43, CREAM)
	Art.sign(sign_board, Vector3(0, 2.592, 0.179), "ROUTE 17   /   500 m", 0.175, GOLD)
	var route := Art.place(self, "landscape", "route_sign", Vector3(-10.52, 0.01, 5.22), 0.11)
	Art.sign(route, Vector3(0.0, 1.758, 0.127), "R17  ↑", 0.28, CREAM)
	Art.sign(route, Vector3(0.0, 1.128, 0.113), "←  P", 0.25, Color("#213c3f"))
	var wires: Array[Transform3D] = []
	var wire_point := Vector3(-22.0, 0.0, -10.62)
	for i in range(4):
		var next := Vector3(-22.0 + i * 13.65, 0.0, -10.62)
		Art.place(west_span if i == 1 else garage_span if i == 2 else self, "landscape", "pole", next)
		# Underground crossing between the two rear poles.
		if i == 1 or i == 3:
			for dz in [-0.54, 0.43]:
				var start := wire_point + Vector3(0, 4.24, dz)
				for j in range(1, 6):
					var t := j / 5.0
					var end := wire_point.lerp(next, t) + Vector3(0, 4.24 - sin(t * PI) * 0.63, dz)
					var span := end - start
					var frame := Basis(Quaternion(Vector3.UP, span.normalized()))
					wires.append(Transform3D(frame.scaled_local(Vector3(1, span.length(), 1)), (start + end) * 0.5))
					start = end
		wire_point = next
	var cable := CylinderMesh.new()
	cable.height = 1.0
	cable.top_radius = 0.019
	cable.bottom_radius = 0.019
	cable.radial_segments = 6
	cable.rings = 0
	var insulator := Kit.material(Color("#465a4f"))
	Batch.instances(west_span,cable,wires.slice(0,10),insulator,GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	Batch.instances(garage_span,cable,wires.slice(10),insulator,GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

func forecourt_wear() -> void:
	oil_marks = ShaderMaterial.new()
	oil_marks.shader = CONTACT
	oil_marks.set_shader_parameter("ink", Color("#483d33"))
	oil_marks.set_shader_parameter("opacity", 0.25)
	var ground_patches := PlaneMesh.new()
	ground_patches.size = Vector2.ONE
	var placements: Array[Transform3D] = []
	for at in [Vector3(0.69, 0.013, 2.63), Vector3(3.51, 0.013, 3.35), Vector3(-4.11, 0.013, 3.06),
		Vector3(-8.12, 0.025, -0.03), Vector3(7.15, 0.013, 4.48), Vector3(27.55, 0.013, -6.18),
		Vector3(25.53, 0.013, -3.84), Vector3(10.77, 0.248, -15.20), Vector3(9.47, 0.248, -14.63)]:
		var size := Vector3(rng.randf_range(1.1, 2.5), 1, rng.randf_range(0.45, 1.14))
		placements.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.32, 0.28)).scaled_local(size), at))
	batch(ground_patches, placements, oil_marks, false)

func set_forecourt_tier(tier: int) -> void:
	var finish := clampf((tier - 1) / 4.0, 0.0, 1.0)
	for pavement_finish in forecourt_finishes:
		pavement_finish.set_shader_parameter("wear_level", lerpf(0.32, 0.12, finish))
	oil_marks.set_shader_parameter("opacity", lerpf(0.25, 0.075, finish))

func scenic_edge() -> void:
	for profile in [[Vector3(-23.07, 0.0, -24.1), Vector3(10.2, 2.14, 5.2), -0.16],
		[Vector3(25.46, 0.0, -24.16), Vector3(9.7, 2.40, 6.2), 0.32],
		[Vector3(14.61, -0.02, 19.60), Vector3(7.0, 0.32, 2.72), 0.07]]:
		var hill := Art.place(self, "landscape", "bank", profile[0], profile[2])
		hill.scale = profile[1]
		(hill.find_child("Bank", true, false) as MeshInstance3D).material_override = terrain_finish
		var trees: Array[Transform3D] = [transform_at(profile[0] + Vector3(-1.56, profile[1].y * 0.77, 0.19), -0.8, 0.71),
			transform_at(profile[0] + Vector3(1.63, profile[1].y * 0.77, -0.32), 1.40, 0.88)]
		if profile[1].y > 1.0:
			batch(Art.extract_mesh("landscape", "pine"), trees)
	var pond := Art.place(self, "landscape", "wetland", POND_AT)
	pond.scale = POND_SCALE
	var surface := ShaderMaterial.new()
	surface.shader = WATER
	surface.set_shader_parameter("wave_field", PAVING_NOISE)
	var water := pond.find_child("Water", true, false) as MeshInstance3D
	water.material_override = surface
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var marsh: Array[Transform3D] = []
	for degrees in [11, 16, 36, 56, 70, 87, 97, 118, 120, 146, 171, 194, 212, 226, 249, 290]:
		var angle := deg_to_rad(degrees)
		var ripple := 0.925 * (1.0 + 0.081 * sin(3.0 * angle + 0.5) + 0.062 * cos(5.0 * angle))
		var at := POND_AT + Vector3(cos(angle) * POND_SCALE.x * ripple, 0.042, sin(angle) * POND_SCALE.z * ripple)
		marsh.append(transform_at(at, angle, rng.randf_range(0.66, 1.04)))
	plant_group("Sedges", marsh)
	Art.place(self, "landscape", "overlook", Vector3(-3.68, -0.034, 18.67), -0.11)
	ground(Vector3(-3.68, -0.043, 16.56), Vector3(8.75, 0.031, 1.54),
		Color("#bfb198"), Color("#cfbd92"), 0.22, 0.50, Vector2(0.68, 0.46))
	var cacti: Array[Transform3D] = []
	for at in [Vector3(-7.33, -0.04, 17.9), Vector3(-6.89, -0.04, 19.1), Vector3(2.93, -0.04, 16.21),
		Vector3(3.51, -0.04, 16.96), Vector3(12.34, -0.04, 15.96), Vector3(16.7, -0.04, 18.01),
		Vector3(-25.7, -0.04, -10.94), Vector3(-23.28, -0.04, -10.61), Vector3(14.17, -0.04, -16.84)]:
		cacti.append(transform_at(at, rng.randf_range(-PI, PI), rng.randf_range(0.69, 1.22)))
	batch(Art.extract_mesh("landscape", "cactus"), cacti)

func plant_group(part: String, poses: Array[Transform3D]) -> void:
	var shape := Art.extract_mesh("landscape", "lakeside", part)
	# Keep the more detailed deciduous stands local even in small batches.
	var cell := 18.0 if part in ["Linden", "October"] else Batch.CELL
	Batch.instances(grove, shape, poses, Art.surface_shader("lakeside_grove", GROVE),
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, cell)

func planting() -> void:
	var plots := {
		"Linden": [Vector3(-11.0, 0, -7.7), Vector3(2.42, 0, -8.52),
			Vector3(-22, 0, -13.7), Vector3(16.0, 0, -14.8), Vector3(-9.9, 0, 16.56),
			Vector3(14.2, 0, 16.8), Vector3(17.70, 0.0, -1.1), Vector3(-4.2, 0.0, -19.6)],
		"October": [Vector3(-10.54, 0, -3.87), Vector3(15.94, 0, -8.09),
			Vector3(-22.4, 0, -8.9), Vector3(8.68, 0, 16.42), Vector3(-0.32, 0, -15.55),
			Vector3(20.72, 0, -12.58), Vector3(-17.52, 0, -16.10), Vector3(15.51, 0, -17.66)],
		"Spruce": [Vector3(-3.43, 0, -8.37), Vector3(9.27, 0, -7.40),
			Vector3(-13.49, 0, -16.03), Vector3(-20.96, 0, 3.32), Vector3(17.32, 0, 2.3),
			Vector3(1.14, 0, 17.10), Vector3(4.44, 0, 19.93), Vector3(1.39, 0, -14.52), Vector3(2.64, 0, -16.78), Vector3(-2.87, 0, -19.01)],
		"hedge": [Vector3(-9.53, 0, -6.93), Vector3(-9.44, 0, -2.23),
			Vector3(8.25, 0, -1.64), Vector3(9.77, 0, 1.5), Vector3(9.93, 0, 4.83),
			Vector3(7.84, 0, 4.12), Vector3(-10.19, 0, -6.41), Vector3(0.03, 0, -8.52),
			Vector3(-19.31, 0, -4.1), Vector3(-2.11, 0, -14.27),
			Vector3(15.95, 0, -7.51), Vector3(8.41, 0, 15.82), Vector3(17.3, 0, -1.3),
			Vector3(-15.23, -0.03, -23.19), Vector3(20.60, 0.29, -21.91),
			Vector3(18.66, 0.05, 18.11), Vector3(-7.07, -0.025, 18.83)],
	}
	var contact_transforms: Array[Transform3D] = []
	for species in plots:
		var transforms: Array[Transform3D] = []
		for at in plots[species]:
			var factor := rng.randf_range(0.73, 1.08)
			if species == "October" and at.x > -1 and at.x < 1:
				factor = .988
			elif species == "Spruce":
				factor *= .921
			transforms.append(transform_at(at, rng.randf_range(-PI, PI), factor))
			var size := factor * (2.2 if species == "hedge" else 4.42)
			contact_transforms.append(Transform3D(Basis.from_scale(Vector3(size, 1.0, size * 0.77)), at + Vector3(0, 0.016, 0)))
		if species == "hedge":
			batch(Art.extract_mesh("landscape", species), transforms, tree_finish())
		else:
			plant_group(species, transforms)

	var grass: Array[Transform3D] = []
	var stones: Array[Transform3D] = []
	var distant_pines: Array[Transform3D] = []
	for i in range(236):
		var x := rng.randf_range(-32.0, 33.0)
		var z := rng.randf_range(-22.0, 22.0)
		if (z < 15.25 and z > 5.0) or (x > -27.6 and z > -19.85 and z <= 5.0):
			continue
		if x > -8.3 and x < 0.6 and z > 15.55 and z < 20.5:
			continue
		var at := Vector3(x, -0.032, z)
		if i % 9 == 0:
			stones.append(transform_at(at, rng.randf_range(-PI, PI), rng.randf_range(0.39, 1.05)))
		elif i % 7 == 0 and (absf(x) > 21.1 or z < -19.2):
			distant_pines.append(transform_at(at, rng.randf_range(-PI, PI), rng.randf_range(0.69, 1.07)))
		else:
			grass.append(transform_at(at, rng.randf_range(-PI, PI), rng.randf_range(0.55, 1.18)))
	for at in [Vector3(1.21, -0.03, 16.8), Vector3(-9.31, -0.03, 16.23),
		Vector3(7.58, -0.02, -8.92), Vector3(6.87, -0.025, 15.96)]:
		stones.append(transform_at(at, rng.randf_range(-PI, PI), 0.86))
	batch(Art.extract_mesh("landscape", "meadow"), grass.filter(outside_extension), breeze, false)
	batch(Art.extract_mesh("landscape", "stone"), stones.filter(outside_extension))
	woodland("Silver", distant_pines.filter(outside_extension),Batch.CELL)
	var blur := PlaneMesh.new()
	blur.size = Vector2.ONE
	var shadow := ShaderMaterial.new()
	shadow.shader = CONTACT
	shadow.set_shader_parameter("opacity", 0.37)
	batch(blur, contact_transforms, shadow, false)

func outside_extension(placement: Transform3D) -> bool:
	var at := placement.origin
	return not (at.x < -27.2 and at.z > -11.0 and at.z < 5.0)

func tree_finish() -> ShaderMaterial:
	return Art.surface_shader("north_crown", preload("res://assets/materials/regional_foliage.gdshader"))

func woodland(part: String, poses: Array[Transform3D], cell := 36.0) -> void:
	var shape := Art.extract_mesh("landscape", "overview", part)
	Batch.instances(woods, shape, poses, Art.surface_shader("north_woods", WOODS),
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, cell)

func landscape_belt() -> void:
	# Leave alternating bays of meadow between the stands. Keep the low shore,
	# service roads and the sight line to the bench clear of tall foreground trees.
	var dice := RandomNumberGenerator.new()
	dice.seed = 1817
	var silver: Array[Transform3D] = []
	var spires: Array[Transform3D] = []
	var far: Array[Transform3D] = []
	var gold: Array[Transform3D] = []
	var roses: Array[Transform3D] = []
	var roots: Array[Transform3D] = []
	for i in 320:
		var x := dice.randf_range(-74,74)
		var z := dice.randf_range(19,57) if i%2 else dice.randf_range(-67,-26)
		if (z < 0 and absf(x) < 23 and z > -55) or (z > 0 and absf(x+3) < 22 and z < 28):
			continue
		if sin(.36*x) + cos(.51*z) > 1.25:
			continue
		var h := dice.randf_range(.52,1.31)
		var at := Vector3(x,-.047,z)
		far.append(transform_at(at,dice.randf_range(0,TAU),h))
		roots.append(Finish.footprint(at+Vector3(.58,.011,.23),5.41*h,3.04*h))
	# Centre of each pad and mature height relative to the nursery mesh.
	for site in [Vector3(-19,1.36,-32),Vector3(-16,.78,-31),Vector3(-12,1.16,-29),
			Vector3(-8.1,.69,-34),Vector3(-5.4,.84,-35.8),Vector3(1,.76,-36.8),
			Vector3(6.24,.61,-34.2),Vector3(12.2,1.43,-37),Vector3(17,1.24,-30),
			Vector3(20,.64,-31.2),Vector3(-13.1,.87,-39.2),Vector3(-11,1.29,-40.7),
			Vector3(-8.86,.8,-39.8),Vector3(-6,1.03,-43),Vector3(-3.23,.89,-41),
			Vector3(-1.63,1.33,-43.1),Vector3(1.54,.56,-45),Vector3(5.2,.84,-41.3),
			Vector3(9.71,1.2,-43.4),Vector3(12.58,.81,-41.82),Vector3(17.39,1.39,-47),
			Vector3(19.2,.63,-44),Vector3(-12,1.18,-46.61),Vector3(-10.2,1.34,-49),
			Vector3(-5.89,.63,-49),Vector3(-3.23,.94,-48.3),Vector3(3.43,1.39,-49.36),
			Vector3(5.85,.92,-51.42),Vector3(14.03,1.42,-50),Vector3(19,.76,-51),
			Vector3(-16.26,1.1,18.16),Vector3(-13.03,.86,19.41),Vector3(3.2,1.19,20),
			Vector3(13.13,.91,18.21),Vector3(11.9,.61,20.3),Vector3(-21,1.2,-19.2)]:
		var at := Vector3(site.x,-.045,site.z)
		var stand := silver if dice.randf() > .47 else spires
		stand.append(transform_at(at,dice.randf_range(0,TAU),site.y))
		roots.append(Finish.footprint(at+Vector3(.66,.01,.32),5.9*site.y,3.42*site.y))
	for pad in [Vector3(-9.72,1.22,-30.7),Vector3(9.01,1.33,-32.84),
			Vector3(13.12,.87,-47.48),Vector3(-18.91,.79,-38),Vector3(20.78,.87,-26)]:
		var at := Vector3(pad.x,-.045,pad.z)
		gold.append(transform_at(at,dice.randf_range(0,TAU),pad.y))
		roots.append(Finish.footprint(at+Vector3(.6,.01,.32),5.6*pad.y,3.45*pad.y))
	for point in [Vector2(-8.1,-31),Vector2(-4,-32.7),Vector2(-2.44,-33),Vector2(3.31,-39.2),
			Vector2(7.7,-32.4),Vector2(13.19,-32.9),Vector2(14.1,-32.88),Vector2(-1.21,-47.1),
			Vector2(-5.58,-36.6),Vector2(15,-43),Vector2(3.1,-31.7),Vector2(-12.2,-26),
			Vector2(-7.09,17.74),Vector2(-.08,17.71),Vector2(6.49,16.33),Vector2(-10.94,17.9),
			Vector2(-20.9,.26),Vector2(-20.85,-1.47),Vector2(-12.512,-1.569)]:
		var at := Vector3(point.x,-.042,point.y)
		roses.append(transform_at(at,dice.randf_range(-.4,.4),dice.randf_range(.81,1.32)))
		roots.append(Finish.footprint(at+Vector3(.17,.008,.01),3.12,2.1))
	woodland("Hill", far)
	woodland("Silver",silver)
	woodland("Spire",spires)
	woodland("Aspen",gold,Batch.CELL)
	woodland("Dogrose",roses)
	var shade := PlaneMesh.new()
	shade.size = Vector2.ONE
	Batch.add_batch(woods, shade, roots, Art.surface_shader("forest_floor", CONTACT),
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

func extension_landscaping() -> void:
	for profile in [
		[Vector3(-34.60, -0.040, -15.55), Vector3(7.85, 1.24, 3.76), -0.22],
		[Vector3(43.10, -0.042, -18.25), Vector3(8.94, 1.08, 3.71), 0.17],
	]:
		var mound := Art.place(self, "landscape", "bank", profile[0], profile[2])
		mound.scale = profile[1]
		(mound.find_child("Bank", true, false) as MeshInstance3D).material_override = terrain_finish
	var groves: Array[Transform3D] = [
		transform_at(Vector3(-36.45, 0.67, -14.07), -0.37, 0.91),
		transform_at(Vector3(-32.15, 0.64, -14.84), 1.16, 0.76),
		transform_at(Vector3(39.42, 0.59, -17.17), 0.64, 0.84),
		transform_at(Vector3(47.86, 0.51, -17.42), 0.13, 0.79),
	]
	batch(Art.extract_mesh("landscape", "pine"), groves)
	var gravel: Array[Transform3D] = [
		transform_at(Vector3(-30.94, -0.025, -12.07), 0.54, 0.62),
		transform_at(Vector3(-36.74, -0.019, -10.32), 1.32, 0.54),
		transform_at(Vector3(39.80, -0.013, -14.74), 0.30, 0.70),
		transform_at(Vector3(48.04, -0.027, -15.57), -0.75, 0.86),
	]
	batch(Art.extract_mesh("landscape", "stone"), gravel)
	var edges: Array[Transform3D] = [
		transform_at(Vector3(-29.50, 0.025, -11.25), -0.48, 0.86),
		transform_at(Vector3(-39.89, 0.008, -3.17), 0.57, 0.84),
		transform_at(Vector3(36.68, 0.013, -13.92), 0.82, 0.91),
		transform_at(Vector3(43.21, 0.055, -14.96), 0.24, 1.00),
	]
	batch(Art.extract_mesh("landscape", "hedge"), edges)

func ground(at: Vector3, size: Vector3, tint: Color, accent: Color, grain: float, field := 1.0,
		tile := Vector2.ZERO, highway := false, wear := 0.0, verge := 0.0) -> MeshInstance3D:
	var piece := BoxMesh.new()
	piece.size = size
	var surface := ShaderMaterial.new()
	surface.shader = GROUND
	surface.set_shader_parameter("tint", tint)
	surface.set_shader_parameter("accent", accent)
	surface.set_shader_parameter("grain", grain)
	surface.set_shader_parameter("field", field)
	surface.set_shader_parameter("tile", tile)
	surface.set_shader_parameter("paving_noise", PAVING_NOISE)
	surface.set_shader_parameter("highway", highway)
	surface.set_shader_parameter("wear_level", wear)
	surface.set_shader_parameter("verge", verge)
	surface.set_shader_parameter("plot", Vector4(at.x, at.z, size.x * 0.5, size.z * 0.5))
	var instance := MeshInstance3D.new()
	instance.mesh = piece
	instance.material_override = surface
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance

func stamp(at: Vector3, size: Vector3, tint: Color, yaw := 0.0) -> void:
	if not stamps.has(tint):
		var placements: Array[Transform3D] = []
		stamps[tint] = placements
	stamps[tint].append(Transform3D(Basis(Vector3.UP, yaw).scaled_local(size), at))

func transform_at(at: Vector3, yaw: float, scale: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale), at)

func batch(mesh: Mesh, transforms: Array[Transform3D], surface: Material = null, shadows := true) -> void:
	Batch.instances(self, mesh, transforms, surface, GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

func treeline() -> void:
	var shore: Array[Transform3D] = []
	var stones := RandomNumberGenerator.new()
	stones.seed = 1924
	for pos in [Vector3(-12.13,1.89,-27.1),Vector3(-10.89,.66,-26.74),
			Vector3(-1.79,2.1,-38.21),Vector3(-2.78,.68,-38.37),Vector3(2.42,1.95,-31.73),
			Vector3(18.47,1.53,-38.36),Vector3(6.31,.91,-49.2)]:
		shore.append(transform_at(Vector3(pos.x, -.04, pos.z),pos.x,pos.y))
	for degrees in [19,28,44,65,68,83,98,101,115,129,137,139,145,164,187,209,224,237,254,286,317]:
		var a := deg_to_rad(degrees)
		var radius := (.858 if degrees in [44,101,209] else .97) * (1.0+.081*sin(3*a+.5)+.062*cos(5*a))
		var at := POND_AT + Vector3(POND_SCALE.x * cos(a), .047, POND_SCALE.z * sin(a))*radius
		shore.append(transform_at(at, a, stones.randf_range(.86, 1.73)))
	plant_group("Granite", shore)

func forecourt_garden() -> void:
	var brush: Array[Transform3D] = []
	for x in [-5.9, -4.7, -3.5, 2.8, 4.0, 5.2]:
		brush.append(transform_at(Vector3(x, .05, 5.93), 0, .56))
	for x in [-9.7, -9.1, -8.5, -4.2, -3.6]:
		brush.append(transform_at(Vector3(x, .07, -1.92), 0, .47))
	ground(Vector3(2.32, .001, -4.55), Vector3(8.76,.054,7.36),
		Color("507525"), Color("aac43c"), .18, .80)
	var firs: Array[Transform3D] = []
	var roots: Array[Transform3D] = []
	var flowers: Array[Transform3D] = []
	var mix_rng := RandomNumberGenerator.new()
	mix_rng.seed = 18791
	for site in [Vector3(-1.39, .63, -2.94), Vector3(-.32, .56, -3.72),
			Vector3(1.45, .803, -6.86), Vector3(3.64, .686, -6.22),
			Vector3(5.43, .49, -6.79), Vector3(4.41, .71, -5.53), Vector3(7.46, .71, -5.67),
			Vector3(7.13, .92, -3.79), Vector3(4.79, .47, -4.27), Vector3(.334, .93, -8.97)]:
		var at := Vector3(site.x, .02, site.z)
		firs.append(transform_at(at, mix_rng.randf_range(0,TAU), site.y))
		roots.append(Finish.footprint(at + Vector3.UP*.021, 3.32*site.y, 2.43*site.y))
	Finish.footprints(grove, roots)
	for location in [Vector2(-1.27,-1.614),Vector2(-.047,-13.802),Vector2(-2.01,-13.661),Vector2(4.29,-18.96),Vector2(-.28,-8.6),Vector2(.32,-2.14),Vector2(2.36,-2.93),Vector2(.23,-3.47),Vector2(3.6,-4.88),
			Vector2(6.77,-1.72),Vector2(4.23,5.98),Vector2(1.09,5.98),Vector2(1.89,-7.12)]:
		for i in 4:
			var point := Vector3(location.x + (i-1.5)*.49,.056,location.y + mix_rng.randf_range(-.16,.16))
			brush.append(transform_at(point,mix_rng.randf_range(-.7,.7),mix_rng.randf_range(.62,1.04)))
			if i != 2:
				flowers.append(transform_at(point+Vector3(.1,.085,.24),mix_rng.randf_range(0,TAU),.93))
	# The whole bed fits a single cell, but straddles the origin on both axes.
	var leaf := Finish.material("Leaf")
	var off := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plant_group("Spruce", firs)
	Batch.add_batch(grove, Art.extract_mesh("landscape","north_heath"), brush, leaf, off)
	plant_group("Daisies", flowers)
