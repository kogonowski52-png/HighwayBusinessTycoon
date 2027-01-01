extends Node3D
## A visual cycle for one existing reservation. The side boom works at
## forecourt height and carries its own jets, foam and drying mist.
const Meter = preload("res://scripts/art/parking_meter.gd")
const Finish = preload("res://scripts/art/north_finish.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Effects = preload("res://scripts/art/world_effects.gd")
const Phase = HbtVisit.Phase
const Route = preload("res://data/economy/routes.gd")
const SPRAY = preload("res://assets/materials/north_spray.gdshader")
const BUBBLE = preload("res://assets/materials/north_bubble.gdshader")
const SUDS = preload("res://assets/materials/north_suds.gdshader")
const JETS := [Vector3(-.701, 2.855, 2.011), Vector3(0, 2.855, 2.011), Vector3(.701, 2.855, 2.011)]
const SIDE := [Vector3(2.982, 2.142, 3.067), Vector3(2.982, 2.142, 3.637), Vector3(2.982, 2.142, 4.207)]
var brushes: Array[Node3D] = []
var status: MeshInstance3D
var jets := Node3D.new()
var mist: CPUParticles3D
var water: CPUParticles3D
var foam: CPUParticles3D
var flow := ShaderMaterial.new()
var pearls := MultiMeshInstance3D.new()
var lather := MultiMeshInstance3D.new()
var drops: Array[Vector4] = []
var owner_number := -1
var work_seconds := 0.0
var index := 0
var working := false
var progress := 0.0
var initial_angle := 0.0
var stop: Vector3

func setup(bay: int, effects: Effects) -> void:
	index = bay
	stop = Route.position_of("wash", index) - position
	flow.shader = SPRAY
	var mounts: Array = JETS if index == 0 else SIDE
	var direction := Vector3.DOWN if index == 0 else Vector3(-1, -.53, 0).normalized()
	var length := 2.34 if index == 0 else 1.94
	if index == 0:
		for side in [-1, 1]:
			var brush := Art.place(self,"architecture","wash_silk", Vector3(1.602 * side, 1.549, .806))
			Finish.enamel(brush)
			brushes.append(brush)
		water = effects.water
		foam = effects.foam
		mist = effects.steam
		status = Meter.lens(self, Vector3(2.686, 1.736, 2.24), Vector3(.254, .463, .211))
		Meter.lens(self, Vector3(-2.686, 1.736, 2.24), Vector3(.254, .463, .211)).material_override = status.material_override
	else:
		water = copy_source(effects, effects.water)
		foam = copy_source(effects, effects.foam)
		mist = copy_source(effects, effects.steam)
		status = Meter.lens(self, Vector3(3.139, 2.306, 3.637), Vector3(.324, .38, .324))
	add_child(jets)
	for at: Vector3 in mounts:
		var jet := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = .039
		cone.bottom_radius = .458
		cone.height = length
		cone.rings = 0
		cone.cap_bottom = false
		cone.cap_top = false
		jet.mesh = cone
		jet.material_override = flow
		jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jets.add_child(jet)
		jet.transform = Transform3D(Basis(Quaternion(Vector3.DOWN, direction)), at + direction * length * .5)
	water.position = position + mounts[1]
	water.emission_box_extents = Vector3.ONE * .014
	water.direction = direction
	water.spread = 12
	water.initial_velocity_min = 2.45
	water.initial_velocity_max = 3.65
	foam.position = position + stop + Vector3(0, .177, 1.48)
	mist.position = position + stop + Vector3(.14, .68, 1.43)
	mist.emission_box_extents = Vector3(.65, .39, .2)
	mist.gravity = Vector3(0, -.116, 1.47)
	var sphere := SphereMesh.new()
	sphere.radial_segments = 8
	sphere.rings = 4
	lather.multimesh = MultiMesh.new()
	lather.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	lather.multimesh.mesh = sphere
	lather.material_override = Art.surface_shader("north_suds", SUDS)
	lather.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lather)
	var bubble := SphereMesh.new()
	bubble.radial_segments = 15
	bubble.rings = 9
	pearls.multimesh = MultiMesh.new()
	pearls.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	pearls.multimesh.mesh = bubble
	pearls.multimesh.instance_count = 8
	pearls.material_override = Art.surface_shader("north_bubble", BUBBLE)
	pearls.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pearls)
	clear()

func copy_source(effects: Effects, original: CPUParticles3D) -> CPUParticles3D:
	var source := original.duplicate() as CPUParticles3D
	effects.add_child(source)
	effects.emitters[source] = effects.emitters[original]
	return source

func emission(source: CPUParticles3D, enabled: bool) -> void:
	if not enabled and source.emitting:
		source.restart()
	source.emitting = enabled
	source.visible = enabled

func clear() -> void:
	drops.clear()
	lather.hide()
	pearls.hide()
	jets.hide()
	for source in [water, foam, mist]:
		emission(source, false)

func update(dispatch: HbtDispatch, vehicles: Dictionary, simplified: bool, still: bool) -> void:
	var v := dispatch.visit_at("wash", index)
	var number := v.number if v else -1
	if owner_number != number:
		clear()
		owner_number = number
		if index == 0:
			initial_angle = brushes[1].rotation.y
	var opened := dispatch.economy.level("wash") > 0 and index < dispatch.economy.capacity("wash")
	working = v != null and v.phase == Phase.WORKING
	progress = clampf(1.0 - v.timer/work_seconds, 0, 1) if working and work_seconds > 0 else 0.0
	var p := progress
	var tint := Meter.FREE if opened else Meter.DARK
	if v:
		tint = Meter.BUSY
	if p > 0:
		tint = Meter.ACTIVE if p < .824 else Color("fff5c3")
	status.material_override.albedo_color = tint
	if index == 0:
		move_tools(v, still, dispatch.visit_at("wash", 1) != null)
	if not working or p <= 0 or still:
		if not drops.is_empty() or lather.visible or jets.visible or mist.visible or foam.visible or water.visible:
			clear()
		return
	var intensity := smoothstep(.0, .052, p) * (1.0 - smoothstep(.74, .822, p))
	var coverage := smoothstep(.182, .443, p) * (1.0 - smoothstep(.553, .795, p))
	jets.visible = not simplified and intensity > 0
	if jets.visible:
		flow.set_shader_parameter("flow", intensity * (1.0 - .31 * coverage))
		flow.set_shader_parameter("travel", p * work_seconds)
	# At overview scale only the initial splash and steady lamp remain.
	emission(water, jets.visible or p < .18)
	emission(foam, p < .18 or (not simplified and p < .754))
	emission(mist, not simplified and p >= .814 and p < .986)
	pearls.visible = not simplified and coverage > 0
	if pearls.visible:
		for i in 8:
			var t := fposmod(p * 2.7 + i * .3819, 1.0)
			var at := stop + Vector3(sin(i * 13.4 + p * 3.1) * 1.17, .73 + t * 1.801, 1.83 + sin(i) * .35)
			var d := maxf(.001, (.144 + .083 * cos(i)) * sin(PI * t) * coverage)
			pearls.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * d), at))
	lather.visible = not simplified and coverage > 0
	if lather.visible and vehicles.has(number):
		if drops.is_empty():
			fit_lather(vehicles[number], v)
		spread(coverage, p)

func move_tools(v: HbtVisit, still: bool, shared: bool) -> void:
	var p := 0.0 if still else progress
	var press := smoothstep(.097, .284, p) * (1.0 - smoothstep(.626, .809, p))
	var half := float(v.client.width) * .5 if v else .75
	# Spindles stay beyond the actual body. Only flexible cloth overlaps.
	for i in brushes.size():
		var side := float(i * 2 - 1)
		var x := lerpf(1.625, half + .536, press)
		var z := .806 + press * .78 * sin((p - .23) * TAU * 1.52)
		if i == 1 and shared:
			z = minf(z, .422)
		brushes[i].position = Vector3(side * x, 1.549, z)
		var turns := minf(6.0, work_seconds * 1.31)
		# Leave the cloth at its final angle
		# between cars rather than snapping it back when dispatch releases.
		if not still and p > 0:
			brushes[i].rotation.y = side * (initial_angle + TAU * (.05 * p + turns * smoothstep(0, .812, p)))

func fit_lather(car: Node3D, visit: HbtVisit) -> void:
	# Cast once per vehicle, in body space. The contact pattern follows the
	# real roof, rear glass and hatch, including the shorter/longer cars.
	var body := car.chassis_art.find_child("Chassis", true, false) as MeshInstance3D
	if not body:
		return
	var surface := body.mesh.generate_triangle_mesh()
	# Traffic skips world transforms on culled cars. Build the parked pose
	# from the reservation even if the player is viewing the other venue.
	var parked := Transform3D(Basis(Vector3.UP, visit.yaw), stop)
	var body_to_pad := parked * car.global_transform.affine_inverse() * body.global_transform
	var inverse := body_to_pad.affine_inverse()
	var rng := RandomNumberGenerator.new()
	rng.seed = visit.number * 923 + 3361
	var width := float(visit.client.width)
	var length := float(visit.client.length)
	for j in 154:
		var high := j < 110
		var point := stop + Vector3(rng.randf_range(-.47, .47) * width, 3, rng.randf_range(-.295, .336) * length)
		var axis := Vector3.DOWN
		if not high:
			point.y = stop.y + rng.randf_range(.84, 1.623)
			point.z = stop.z + length * .65
			axis = Vector3.FORWARD
		var hit := surface.intersect_ray(inverse * point, inverse.basis * axis)
		if hit.is_empty():
			continue
		var anchor: Vector3 = body_to_pad * hit.position
		var diameter := rng.randf_range(.129, .363) if high else rng.randf_range(.054, .133)
		drops.append(Vector4(anchor.x, anchor.y, anchor.z, diameter))
		if not high:
			for k in range(1, 4):
				drops.append(Vector4(anchor.x + .014 * cos(k), anchor.y - .051 * k, anchor.z, diameter * (1 - .163 * k)))
	lather.multimesh.instance_count = drops.size()

func spread(coverage: float, p: float) -> void:
	for i in drops.size():
		var bead := drops[i]
		var size := bead.w * smoothstep(.24 * absf(sin(i * 12.23)), .77 + .225 * sin(i), coverage)
		size = maxf(.0001, size * (1.0 + .087 * sin(i + p * 32)))
		var at := Vector3(bead.x, bead.y, bead.z)
		if bead.z > stop.z + 1.18:
			at.y -= .21 * smoothstep(.4, .759, p)
			at.z += .021
		lather.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1, .79, 1) * size), at))
