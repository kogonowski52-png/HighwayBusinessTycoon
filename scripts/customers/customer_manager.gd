extends Node3D

signal arrived

const Finish = preload("res://scripts/art/north_finish.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Kit = preload("res://scripts/buildings/model_kit.gd")
const Clips = preload("res://scripts/art/character_clips.gd")
const Managers = preload("res://data/economy/managers.gd")
const ROLE_PROPS := {"driver": "Nozzle", "attendant": "Nozzle", "wash_worker": "Mop", "cleaner": "Mop",
	"mechanic": "Spanner", "server": "Tray", "manager": "Clipboard", "olu": "Spanner"}

@export var role := "driver"

var costume := ""
var north_guest := false
var north_attendant := false
var skeleton: Skeleton3D
var animation := AnimationPlayer.new()
var prop: BoneAttachment3D
var cycles := ""
var gait_route: Array[Vector3] = []
var gait_index := 1
var pace := 1.14
var looping_walk := true
var detailed_animation := true
var stripe: BoneAttachment3D
var marking := ""

func _ready() -> void:
	var model := "driver_north" if north_guest else "attendant_north" if north_attendant else role
	var visual := Art.place(self, "characters", costume if not costume.is_empty() else model)
	visual.scale = Vector3(1.055, 1.095, 1.055)
	if north_guest or north_attendant or not costume.is_empty():
		Finish.enamel(visual)
		visual.scale = Vector3(1.13, .933, 1.13) if costume.is_empty() else Vector3.ONE
		Finish.footprints(self, [
			Finish.footprint(Vector3(.10,.027,-.03), 1.63, 1.12),
			Finish.footprint(Vector3(-.17,.025,.09), .65, .95),
			Finish.footprint(Vector3(.17,.025,.09), .65, .95)])
	else:
		Art.contact(self, Vector3(0, 0.020, 0), 0.99, 0.89)
	skeleton = visual.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	skeleton.add_child(animation)
	animation.root_node = NodePath("..")
	var clips := Clips.library(skeleton)
	if north_attendant:
		clips = Clips.attendant_library(skeleton)
	elif north_guest and role == "customer":
		clips = Clips.parking_library(skeleton)
	animation.add_animation_library("", clips)
	var tool: String = ROLE_PROPS.get(role, "Clipboard" if Managers.ROSTER.has(role) else "")
	if not costume.is_empty():
		animation.active = false
		set_process(false)
		return
	if not tool.is_empty():
		attach_prop(tool)
	play("idle")
	set_process(false)

func set_detailed_animation(on: bool) -> void:
	if detailed_animation == on:
		return
	detailed_animation = on
	animation.active = on

func attach_prop(key: String) -> void:
	prop = BoneAttachment3D.new()
	prop.bone_name = "hand_l"
	skeleton.add_child(prop)
	var utensil := MeshInstance3D.new()
	utensil.mesh = Art.extract_mesh("landscape", "parcel_carton") if key == "Crate" else Art.extract_mesh("characters", "hand_props", key)
	utensil.position = Vector3(0.005, -0.028, 0.087)
	if key == "Tray":
		utensil.rotation.x = PI * 0.48
	prop.add_child(utensil)
	prop.visible = key != "Nozzle"

func play(clip: String, blend := 0.12) -> void:
	if cycles == clip:
		return
	cycles = clip
	animation.play(clip, blend)
	if role in ["driver", "attendant"] and is_instance_valid(prop):
		prop.visible = clip == "fuel"
		var tool: MeshInstance3D = prop.get_child(0)
		if tool.top_level:
			tool.top_level = false
			tool.transform = Transform3D(Basis.IDENTITY, Vector3(.005,-.028,.087))

func configure_walk(points: Array[Vector3], clip := "walk", speed := 1.10, loop := true) -> void:
	gait_route = points
	gait_index = 1
	looping_walk = loop
	position = points[0]
	pace = speed
	play(clip)
	set_process(true)

func _process(delta: float) -> void:
	if gait_route.is_empty():
		return
	var target := gait_route[gait_index]
	var along := target - position
	if along.length_squared() < 0.009:
		gait_index += 1
		if gait_index == gait_route.size():
			if looping_walk:
				gait_index = 0
			else:
				gait_route.clear()
				set_process(false)
				play("idle")
				arrived.emit()
		return
	rotation.y = lerp_angle(rotation.y, atan2(along.x, along.z), minf(1.0, delta * 8.0))
	position = position.move_toward(target, delta * pace)

func represent_service(waiting: bool, serving: bool, _delta: float) -> void:
	visible = waiting or serving
	if visible:
		play("fuel" if serving else "service")
	set_detailed_animation(visible)

func pose_at(clip: String, time: float) -> void:
	if cycles != clip:
		play(clip, 0.0)
	if detailed_animation:
		animation.seek(time, true)
		animation.advance(0)

func show_rank(rank: int, specialty: String) -> void:
	var identity := str([rank, specialty])
	if identity == marking:
		return
	marking = identity
	if is_instance_valid(stripe):
		stripe.queue_free()
		stripe = null
	if rank < 2:
		return
	stripe = BoneAttachment3D.new()
	stripe.bone_name = "spine"
	skeleton.add_child(stripe)
	var board := Color("#efc16c") if rank < 3 else Color("#a3d6df")
	var piping := Color("#f19467") if specialty == "speed" else Color("#b4cf97") if specialty == "quality" else board
	for side in [-1,1]:
		Kit.box(stripe, Vector3(side * .213,.298,.122), Vector3(.095,.030,.095), board)
		Kit.box(stripe, Vector3(side * .213,.316,.133), Vector3(.094,.008,.023), piping)

# Keep the hand at the handle and the spout on the filler throughout the skeleton clip.
func align_nozzle(filler: Vector3) -> Vector3:
	var nozzle: MeshInstance3D = prop.get_child(0)
	nozzle.top_level = true
	var pose := skeleton.get_bone_global_pose(prop.bone_idx)
	# Offset from the wrist to the mitten centre in the Blender bind pose.
	var palm := skeleton.get_bone_global_rest(prop.bone_idx).affine_inverse() * Vector3(.325,.951,.063)
	var grip := skeleton.to_global(pose * palm)
	var direction := filler - grip
	var axis := Basis.looking_at(-direction.normalized(), Vector3.UP)
	var scale_z := maxf(.2, direction.length() / .281)
	nozzle.global_transform = Transform3D(axis.scaled_local(Vector3(1,1,scale_z)), grip) \
		.translated_local(Vector3(-.008, -.041, -.016))
	return nozzle.to_global(Vector3(0, -.045, -.094))
