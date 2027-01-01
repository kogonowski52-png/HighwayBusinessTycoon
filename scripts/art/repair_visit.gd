extends Node3D
## A disposable visual rig for a single visit. All moving parts are sampled
## directly from the service clock, including after camera changes.
const Art = preload("res://scripts/art/visual_library.gd")
const Finish = preload("res://scripts/art/north_finish.gd")
const Pose = preload("res://scripts/art/counter_pose.gd")
const Actor = preload("res://scripts/customers/customer_manager.gd")
const Vehicle = preload("res://scripts/traffic/vehicle_manager.gd")
const Routes = preload("res://data/economy/routes.gd")
var seconds := 0.0
var garage := false
var bay := 0
var number := 0
var car: Vehicle
var mechanic: Actor
var start: Vector3
var height := 0.0
var t := 0.0
var quiet := false
var distant := false
var off := false
var index := -1
var axle: Vector3
var rim: Vector3
var socket: Vector3
var grips: Array[Vector3] = []
var frame: Node3D
var table: Node3D
var arms: Array[Node3D] = []
var tool: Node3D
var passed: Node3D
var hub: Node3D
var old: MeshInstance3D
var spare: MeshInstance3D

static func station(id: String, slot: int) -> Vector3:
	var at := Routes.position_of(id,slot)
	return at + (Vector3(-1.76,0,.91) if id=="workshop" else Vector3(-1.49,0,.81))

func part(key: String) -> Node3D:
	var node := Art.place(self,"architecture",key)
	Finish.enamel(node)
	# The hub and driver are under the fender. Keep the vehicle,
	# mechanic and jack casting shadows instead of redrawing the inserts.
	if key in ["impact", "wheel_hub", "jack_arm"]:
		for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func setup(v: HbtVisit, duration: float) -> void:
	seconds = duration
	garage = v.service=="workshop"
	bay = v.bay
	number = v.number
	hide()

func build() -> void:
	if garage:
		table = part("lift_table")
		frame = part("lift_frame")
		for i in 2:
			arms.append(part("scissor"))
		tool = part("tester")
		passed = Art.place(tool,"architecture","passed")
	else:
		table = part("shop_jack")
		arms.append(part("jack_arm"))
		tool = part("impact")
		hub = part("wheel_hub")
		old = MeshInstance3D.new()
		spare = MeshInstance3D.new()
		for wheel: MeshInstance3D in [old,spare]:
			wheel.mesh = car.wheel_instances.mesh
			wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(wheel)
		# Prefer the visible axle nearest the entrance on the mechanic's side.
		var best := -INF
		for i in car.wheels.size():
			var offset := car.global_basis * car.wheels[i].position
			var score := offset.dot(Vector3(-2,0,1))
			if score > best:
				best = score
				index = i

func clear() -> void:
	if is_instance_valid(car):
		car.service_pose(0.0)
	hide()
	queue_free()

func sample(v: HbtVisit, vehicle: Vehicle, worker: Actor, still: bool, far: bool) -> void:
	if not mechanic:
		mechanic = worker
		start = worker.position
		car = vehicle
	# Off-screen cars have no fresh transform. Defer the props and wheel
	# selection until the first frame in which Traffic has placed this car.
	if not table and vehicle.visible:
		build()
	quiet = still
	distant = far
	var remaining := (1.0-v.progress())*v.duration
	t = clampf(1.0-remaining/seconds,0,1)
	var approach := smoothstep(0.0,maxf(.001,v.duration-seconds+.095*seconds),v.duration-remaining)
	if quiet:
		t = .0 if remaining>seconds else .18 if t<.24 else .346 if t<.46 else .54 if t<.62 else .744 if t<.9 else 1.0
		approach = 1.0
	visible = vehicle.visible
	var lift := smoothstep(.105,.313,t)*(1-smoothstep(.808,.958,t)) if garage else smoothstep(.12,.245,t)*(1-smoothstep(.826,.939,t))
	height = lift*((.71 if bay==0 else .385) if garage else .177)
	off = not garage and t>=.411 and t<.674
	car.service_pose(height,index if off and visible else -1)
	if not visible:
		mechanic.position = station(v.service,v.bay)
		mechanic.cycles = "repair"
		return
	grips.clear()
	var at := v.location
	if garage:
		diagnose(at)
	else:
		change(at,lift)
	if approach < 1:
		mechanic.position = start.lerp(mechanic.position,approach)
		Pose.animate(mechanic,"walk",approach*TAU)
	mechanic.cycles = "repair"

func strut(arm: Node3D, a: Vector3, b: Vector3) -> void:
	arm.position = (a+b)*.5
	arm.basis = Basis.looking_at(b-a,Vector3.UP).scaled_local(Vector3(1,1,a.distance_to(b)))

func grasp(left: Vector3, right: Vector3) -> void:
	grips.assign([left,right])
	Pose.reach(mechanic,true,left)
	Pose.reach(mechanic,false,right)

func diagnose(at: Vector3) -> void:
	var y := maxf(.012,height-.061)
	frame.visible = height>.063
	frame.position = at
	table.visible = height > .052
	table.position = at+Vector3.UP*y
	for i in 2:
		var s := -1 if i==0 else 1
		arms[i].visible = height>.142 and not distant
		strut(arms[i],at+Vector3(.058*s,.061,.874*s),at+Vector3(.058*s,y,-.874*s))
	var scan := smoothstep(.271,.52,t)*(1.0-smoothstep(.843,.981,t))
	var beat := 0.0 if quiet else sin(t*TAU*3+bay)
	mechanic.position = at+Vector3(-1.192-.847*scan,0,1.04+.103*scan+.129*bay)
	mechanic.rotation.y = lerpf(1.48,.133,scan)+.12*bay
	tool.visible = not distant and scan>.04
	passed.visible = t>.678
	if distant:
		Pose.animate(mechanic,"repair",1.3)
		return
	Pose.animate(mechanic,"idle",beat,5-6*scan,-14*scan,scan*(2+3*beat))
	var grip := mechanic.to_global(Vector3(.077,1.188+.033*scan+.011*beat,.33))
	tool.position = grip
	tool.rotation = Vector3(-.22,mechanic.rotation.y-.32,.037*beat)
	if tool.visible:
		grasp(tool.to_global(Vector3(.165,-.028,0)),tool.to_global(Vector3(-.18,-.013+.069*beat,.016)))
	else:
		Pose.reach(mechanic,false,at+Vector3(-.748,.78+.49*height,1.08+beat*.104),smoothstep(.067,.181,t)*(1-smoothstep(.789,.96,t)))

func crouch(depth: float) -> void:
	var rig := mechanic.skeleton
	var pelvis := rig.find_bone("pelvis")
	var foot := rig.find_bone("foot_l")
	for side: String in ["_l","_r"]:
		for joint: String in ["leg","knee","foot"]:
			var i := rig.find_bone(joint+side)
			var a := (-1.174 if joint=="leg" else 2.37 if joint=="knee" else -1.196)*depth
			rig.set_bone_pose_rotation(i,rig.get_bone_rest(i).basis.get_rotation_quaternion()*Quaternion(Vector3.RIGHT,a))
	# Lower the pelvis by exactly the shortening of the flexed legs.
	var drop := rig.get_bone_global_pose(foot).origin.y-rig.get_bone_global_rest(foot).origin.y
	rig.set_bone_pose_position(pelvis,rig.get_bone_pose_position(pelvis)-Vector3.UP*drop)

func change(at: Vector3, lift: float) -> void:
	var wheel := car.decoration.global_transform*car.wheel_pose(index)
	axle = wheel.origin
	var r := car.radius
	var outward := wheel.basis.x.normalized()*signf(car.wheels[index].position.x)
	rim = axle+outward*(car.wheel_instances.mesh.get_aabb().end.x*r)
	var insert := smoothstep(.063,.151,t)*(1-smoothstep(.929,.994,t))
	table.position = Vector3(axle.x-.76+.638*insert,at.y,axle.z-.577)
	var pivot := table.position+Vector3(-.202,.113,0)
	strut(arms[0],pivot,pivot+Vector3(.405,.089+height,0))
	arms[0].visible = not distant
	hub.visible = off
	hub.position = axle+outward*(.19*r)
	hub.scale = Vector3.ONE*r
	old.visible = t>=.411 and not distant
	spare.visible = t<.674 and not distant
	var put := smoothstep(.411,.528,t)
	var take := smoothstep(.554,.674,t)
	old.transform = wheel
	spare.transform = wheel
	# Both wheels move out along the axle before descending onto the apron.
	old.position += outward*(.507*smoothstep(0,.58,put))+Vector3(0,-height,.792)*smoothstep(.36,1,put)
	spare.position += outward*(.489*smoothstep(0,.58,1-take))+Vector3(0,-height,-1.108)*smoothstep(.36,1,1-take)
	var squat := smoothstep(.019,.132,t)*(1.0-smoothstep(.892,.991,t))
	var twist := 0.0 if quiet else sin(t*TAU*8+bay)
	var follow := old.position.lerp(spare.position,smoothstep(.494,.59,t))
	var handling := smoothstep(.383,.422,t)*(1-smoothstep(.664,.717,t))
	var away := .724 + .192*handling-(r-.3)*.51
	mechanic.position = Vector3(axle.x-away,at.y,axle.z-.104+.044*bay)
	mechanic.position.z += (follow.z-axle.z)*handling*.86
	mechanic.rotation.y = 1.34+.055*bay-.28*(follow.z-axle.z)*handling
	tool.visible = not distant and t>=.207 and t<.841 and (t<.406 or t>=.687)
	if distant:
		Pose.animate(mechanic,"idle",0,16)
		crouch(1)
		return
	Pose.animate(mechanic,"idle",twist,21*squat,-29+5*twist,-12*squat)
	crouch(squat)
	if tool.visible:
		var press := smoothstep(.209,.291,t)*(1-smoothstep(.373,.407,t))+smoothstep(.687,.73,t)*(1-smoothstep(.797,.84,t))
		socket = rim+outward*(1-press)*.138
		tool.position = socket
		tool.rotation.x = twist*.075
		grasp(tool.to_global(Vector3(-.241,-.012,-.072)),tool.to_global(Vector3(-.331,-.072,.035)))
	elif handling>.01:
		var edge := Vector3(0,-.027,.61*r)
		var grip := follow+outward*r*.428+Vector3.UP*(.108+.046*(1-lift))
		grasp(grip-edge,grip+edge)
	else:
		Pose.reach(mechanic,true,table.position+Vector3(-.582,.437,.264),squat)
