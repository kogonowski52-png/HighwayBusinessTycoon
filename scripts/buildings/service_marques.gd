extends RefCounted
## Physical storefront medallions. The small illuminated strip follows active work only.
const Kit = preload("res://scripts/buildings/model_kit.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Atlas = preload("res://data/world/atlas.gd")
const PORCELAIN := Color("fff3d5")
const INK := Color("163154")
const MINT := Color("3bffd2")
var strips := {}
var on := StandardMaterial3D.new()

func _init() -> void:
	on.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	on.albedo_color = MINT

func build(owner: Node3D, district: String, id: String, at: Vector3) -> void:
	var mark := Node3D.new()
	owner.add_child(mark)
	mark.position = at
	var accent := Color(Atlas.DESTINATIONS[district].color).lerp(Color("007697"), .43)
	match id:
		"restaurant", "drive_through", "cafe":
			Kit.cylinder(mark, Vector3.UP * .68, .47, .64, 1.37, Color("ed5e1a"), 18)
			Kit.cylinder(mark, Vector3.UP * 1.39, .74, .7, .18, PORCELAIN, 18)
			Kit.cylinder(mark, Vector3.UP * .48, .55, .58, .23, PORCELAIN, 18)
		"workshop", "truck_service", "parts", "restoration", "tuning", "rent", "scooters":
			var wheel := Kit.cylinder(mark, Vector3.UP * .7, .76, .76, .38, INK, 20)
			wheel.rotation.x = PI/2
			Kit.cylinder(mark, Vector3.UP * .7, .5, .5, .4, PORCELAIN, 16).rotation.x = PI/2
			Kit.cylinder(mark, Vector3.UP * .7, .28, .28, .44, accent, 6).rotation.x = PI/2
		"wash", "truck_wash", "detail", "showers", "restrooms":
			for i in 3:
				var bubble := SphereMesh.new()
				bubble.radius = .49 - i * .092
				bubble.height = bubble.radius * 2
				bubble.radial_segments = 12
				bubble.rings = 6
				Kit.mesh(mark, bubble, Vector3(-.57+i*.68, .56+sin(i*2)*.34, 0), Color("57cdff"))
		"logging", "haulage":
			for i in 3:
				var center := Vector3((i-1)*.52, .47 if i != 1 else .94, 0)
				Kit.cylinder(mark, center, .36, .36, 1.24, Color("884327")).rotation.x = PI/2
				Kit.cylinder(mark, center, .27, .27, 1.27, Color("ffc779")).rotation.x = PI/2
		"motel", "resort", "parking", "vip_park", "truck_park", "charge":
			Kit.box(mark, Vector3.UP * .6, Vector3(1.58,1.15,.42), accent)
			var label := "EV" if id == "charge" else "H" if id in ["motel","resort"] else "P"
			Art.sign(mark, Vector3(0,.63,.24), label, .74, PORCELAIN)
		"mall", "market", "dealership":
			for i in 5:
				Kit.box(mark, Vector3((i-2)*.52,.46,0), Vector3(.51,.42,1.21),
					accent if i%2 else PORCELAIN).rotation.x = .27
		_:
			for i in 2:
				var center := Vector3(i - .48,.52,0)
				Kit.box(mark, center, Vector3(.91,.97,.94), accent if i else Color("f68825"))
				Kit.box(mark, center, Vector3(.18,1,.96), PORCELAIN)
	var strip := Kit.box(mark, Vector3(0,.075,.59), Vector3(2.17,.146,.16), INK)
	strips[id] = strip

func sync(dispatch: HbtDispatch) -> void:
	for id: String in strips:
		var strip: MeshInstance3D = strips[id]
		var active := dispatch.first_at(id, HbtVisit.Phase.WORKING) != null
		if active != (strip.material_override == on):
			strip.material_override = on if active else Kit.material(INK)
