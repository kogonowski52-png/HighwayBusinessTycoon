extends RefCounted

const Batch = preload("res://scripts/art/scenery_batch.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Shade = preload("res://assets/materials/north_contact.gdshader")
const FINISH = preload("res://assets/materials/north_enamel.gdshader")
static var surfaces: Dictionary = {}

static func material(kind: String, swatch := Color.WHITE) -> ShaderMaterial:
	var color := swatch if kind == "CoachPaint" else Color.WHITE
	var key := kind + color.to_html()
	if not surfaces.has(key):
		var face := ShaderMaterial.new()
		face.shader = FINISH
		face.set_shader_parameter("swatch", color)
		face.set_shader_parameter("polish", {"BayEnamel":-1.0,"Metal":.91,"Paint":.55,"CoachPaint":.83,"Ceramic":.08}.get(kind, 0.0))
		face.set_shader_parameter("window_glass", kind == "Tint")
		face.set_shader_parameter("pine", kind == "Fir")
		surfaces[key] = face
	return surfaces[key]

static func enamel(model: Node3D, swatch := Color.WHITE) -> void:
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for index in part.mesh.get_surface_count():
			var source := part.mesh.surface_get_material(index) as StandardMaterial3D
			if source != null:
				part.set_surface_override_material(index, material(source.resource_name, swatch))

static func shade(parent: Node3D, at: Vector3, width: float, length: float) -> void:
	Art.plane(parent, at, Vector2(width, length), Art.surface_shader("north_contact", Shade))

# A single draw for the body and its contacts, all moving with the same parent.
static func footprint(at: Vector3, width: float, length: float) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(width, 1, length)), at)

static func footprints(parent: Node3D, poses: Array[Transform3D]) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	Batch.add_batch(parent, plane, poses, Art.surface_shader("north_contact", Shade),
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
