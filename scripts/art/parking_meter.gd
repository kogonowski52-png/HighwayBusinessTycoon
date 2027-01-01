extends Node3D
## Presentation of the Northpoint ticket machine. Dispatch owns the queue,
## slot release, and the sole transaction. No state here survives a load.
const Actor = preload("res://scripts/customers/customer_manager.gd")
const Kit = preload("res://scripts/buildings/model_kit.gd")
const Phase = HbtVisit.Phase
const DARK := Color("394357")
const FREE := Color("8dfa23")
const BUSY := Color("ff8206")
const ACTIVE := Color("24eaff")
var lenses: Array[MeshInstance3D] = []
var crosses: Array[Node3D] = []
var screen: MeshInstance3D
var pulse: MeshInstance3D
var ticket: MeshInstance3D
var seconds := {}
var line: Array[int] = []

static func lens(parent: Node3D, at: Vector3, size: Vector3) -> MeshInstance3D:
	var bulb := SphereMesh.new()
	bulb.radial_segments = 16
	bulb.rings = 8
	var light := Kit.mesh(parent, bulb, at, DARK)
	light.scale = size
	illuminate(light)
	return light

static func illuminate(part: MeshInstance3D) -> void:
	var face := StandardMaterial3D.new()
	face.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	face.albedo_color = DARK
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.material_override = face

func _ready() -> void:
	for i in 3:
		var x := -1.84 + i * 1.87
		lenses.append(lens(self, Vector3(x, .202, 2.44), Vector3(.442, .241, .234)))
		var cross := Node3D.new()
		add_child(cross)
		cross.position = Vector3(x, .186, .65)
		for side in [-1, 1]:
			Kit.box(cross, Vector3.ZERO, Vector3(1.42, .006, .136), Color("bc9f84")).rotation.y = side * .885
		crosses.append(cross)
	screen = Kit.box(self, Vector3(-.743, 1.237, -1.803), Vector3(.449, .336, .018), DARK)
	illuminate(screen)
	pulse = Kit.box(self, Vector3(-.743, 1.237, -1.784), Vector3(.332, .046, .023), Color.WHITE)
	ticket = Kit.box(self, Vector3(-.743, .823, -1.753), Vector3(.197, .017, .168), Color.WHITE)
	ticket.rotation.x = .55

func work_time(visit: HbtVisit) -> float:
	var work: float = seconds.get(visit.number, visit.duration)
	return clampf(1.0 - visit.timer/work, 0, 1)

func update(dispatch: HbtDispatch) -> void:
	var store := dispatch.economy
	var active := -1.0
	var receipt := false
	var available := store.capacity("parking")
	for i in lenses.size():
		var v := dispatch.visit_at("parking", i)
		var closed := i >= available
		crosses[i].visible = closed
		var light := DARK if closed else FREE if v == null else BUSY
		if v and v.phase == Phase.WORKING:
			active = maxf(active, work_time(v))
		if v and v.paid and v.phase == Phase.EXIT_WAIT:
			receipt = true
		lenses[i].material_override.albedo_color = light
	ticket.visible = receipt
	pulse.visible = active >= 0.0
	pulse.position.y = 1.116 + .228 * (.5 - .5 * cos(active * TAU)) if not store.low_power else 1.237
	var tint := DARK if available == 0 else Color("239bbd")
	if receipt:
		tint = FREE
	elif active >= 0:
		tint = Color("fff4a8") if not store.low_power and active >= .4 and active < .62 else ACTIVE
	screen.material_override.albedo_color = tint

func forget(number: int) -> void:
	line.erase(number)
	seconds.erase(number)

func destination(visit: HbtVisit, guest: Actor, delta: float) -> Vector3:
	# Spread only the last segment on the pavement. Move the next visitor
	# forward when the current one returns to their car.
	if not line.has(visit.number):
		line.append(visit.number)
	var corner := visit.footpath[1]
	var distance := visit.footpath[0].distance_to(corner)
	if visit.walked <= distance:
		return visit.foot_position(visit.walked)
	var end := visit.footpath[-1] + Vector3(.875 * line.find(visit.number), 0, -.076)
	var at := corner.lerp(end, (visit.walked - distance)/(visit.foot_length - distance))
	return guest.position.move_toward(at, delta * 3.4)

func face_screen(guest: Actor, visit: HbtVisit, delta: float) -> void:
	var target := to_global(Vector3(-.743, 1.237, -1.803)) - guest.position
	var yaw := atan2(target.x, target.z)
	var first: bool = line.front() == visit.number
	guest.rotation.y = lerp_angle(guest.rotation.y, yaw - (.37 if first else 0.0), minf(delta * 11, 1))
	if visit.phase == Phase.WORKING:
		guest.pose_at("meter", work_time(visit))
		guest.animation.pause()
	else:
		guest.play("idle")
