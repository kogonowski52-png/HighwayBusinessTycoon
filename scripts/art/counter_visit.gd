extends RefCounted
## Transient presentation, one instance per Dispatch number. No callbacks
## into the economy, no animation timers, no saves or deferred transactions.
const Campus = preload("res://scripts/buildings/roadside_campus.gd")
const Pose = preload("res://scripts/art/counter_pose.gd")
const Finish = preload("res://scripts/art/north_finish.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Actor = preload("res://scripts/customers/customer_manager.gd")
const Phase = HbtVisit.Phase
var seconds := 0.0
var item: Node3D
var luggage: Node3D
var stage := 0
var progress := 0.0
var floor_at := Vector3.ZERO
var quiet := false
var distant := false
var diner := false
var returning := false

static func post(site: String, bay: int) -> Vector3:
	if site == "restaurant":
		return Campus.KITCHEN_AT + Vector3(-2.39+2.49*bay,.262,2.733)
	return Campus.MOTEL_AT + Vector3(-2.85+1.828*bay,.262,1.744)

static func stand(site: String, index: int) -> Vector3:
	return post(site,index) + (Vector3(-.442,0,-.413) if site=="restaurant" else Vector3(-.322,0,-.773))

func destination(v: HbtVisit) -> Vector3:
	# Spread the presentation on the pavement only. The original footpath
	# still owns progress, total distance, service start and car release.
	var door := v.footpath[0]
	var t := v.walked / v.foot_length
	if diner:
		var corner := Vector3(-19.89,.12,-5.326+v.bay*.194)
		var turn := .28 if v.bay == 0 else .42
		if t < turn:
			return door.lerp(corner,t/turn)
		var u := (t-turn)/(1.0-turn)
		return corner.bezier_interpolate(Vector3(-19.175,.28,-5.164),floor_at+Vector3(-.76,0,.61),floor_at,u)
	var next := v.foot_position(v.walked)
	var lane := smoothstep(.19,.89,t)
	next.x += (floor_at.x-v.footpath[-1].x)*lane
	next.z += (floor_at.z-v.footpath[-1].z)*lane
	next.y = lerpf(next.y,floor_at.y,smoothstep(.72,.884,t))
	return next

func prop(guest: Actor, name: String) -> Node3D:
	var node := Art.place(guest,"architecture",name)
	node.top_level = true
	Finish.enamel(node)
	return node

func update(v: HbtVisit, guest: Actor, host: Actor, delta: float, still: bool, far: bool) -> void:
	diner = v.service=="restaurant"
	distant = far
	quiet = still or distant
	returning = v.phase == Phase.EXIT_WAIT
	var worker_at := post(v.service,v.bay)
	floor_at = worker_at + (Vector3(1.24,0,.048) if diner else Vector3(.977,0,.641))
	var working := v.phase == Phase.WORKING
	var ready := is_equal_approx(v.walked,v.foot_length)
	progress = clampf(1.0-v.timer/seconds,0,1) if ready and working and seconds > 0 else 0.0
	stage = 0 if progress < .207 else 1 if progress < .55 else 2 if progress < .69 else 3
	var t := ([.0,.32,.615,.83][stage] as float) if quiet else progress
	var previous := guest.position
	guest.position = destination(v)
	var shift := guest.position - previous
	var facing := -1.27 if diner else -1.32
	var walking := not ready or returning
	if walking and shift.length_squared() > .000001:
		facing = atan2(shift.x,shift.z)
	guest.rotation.y = facing if quiet else lerp_angle(guest.rotation.y,facing,1-exp(-delta*14))
	var lean := smoothstep(.34,.568,t)*(1-smoothstep(.69,.85,t))
	var nod := sin(smoothstep(.66,.93,t)*TAU)*7 if not quiet else 0.0
	var clip := "walk" if walking and not quiet else "idle"
	var phase := v.walked*TAU/1.49 if walking else t*TAU*2
	if v.walked < .86 and not quiet:
		clip = "exit_car"
		phase = TAU*v.walked/.86
	Pose.animate(guest,clip,0 if quiet else phase,(5 if diner else 10)*lean,0 if walking else 17 if diner else 3,-11*lean+nod)
	if not diner:
		roll_case(guest)
	if not working or not host:
		if item:
			item.hide()
		return
	var approach := smoothstep(.162,.427,t)
	var origin := stand(v.service,v.bay)
	host.position = origin.lerp(worker_at,approach*(1.0-smoothstep(.841,1,t)))
	host.rotation.y = 1.175 if diner else .222
	var stride := not quiet and ((t>.162 and t<.427) or t>.841)
	Pose.animate(host,"walk" if stride else "idle",0 if quiet else TAU*(approach+t),lean*(6 if diner else 10),-21 if diner else 17,-13*lean)
	if t < .207 and not quiet:
		var wave := sin(PI*smoothstep(.002,.205,t))
		Pose.reach(host,false,host.to_global(Vector3(-.56,1.568+.08*sin(t*52),.216)),wave)
	if not item and stage > 0:
		item = prop(guest,"meal" if diner else "key_fob")
	if item:
		item.visible = stage > 0 and not distant
		if item.visible:
			var show := 1.0 if quiet else smoothstep(.207,.271,t)*(1-smoothstep(.92,.995,t))
			item.scale = Vector3.ONE*maxf(.001,show)
			if diner:
				tray(host,guest,t,show)
			else:
				key(host,guest,t,show)

func roll_case(guest: Actor) -> void:
	if not luggage:
		luggage = prop(guest,"suitcase")
	luggage.visible = not distant
	if distant:
		return
	var at := guest.to_global(Vector3(.546,0,-.077))
	at.y = guest.position.y
	luggage.global_position = at
	luggage.rotation.y = guest.rotation.y + .432
	Pose.reach(guest,true,at+Vector3.UP*.867)
	# The telescoping handle stays in the grip as the wrist rises on a step.
	var palm := Pose.palm(guest,true)
	luggage.global_position = Vector3(palm.x,at.y,palm.z)
	luggage.scale.y = maxf(.79,(palm.y-at.y)/.867)

func tray(host: Actor, guest: Actor, t: float, show: float) -> void:
	# Horizontal tray. Support changes sides during a shared grip, rather
	# than inheriting the waving or pitching of either wrist.
	var give := smoothstep(.431,.585,t)
	var take := smoothstep(.687,.845,t)
	var middle := host.position.lerp(guest.position,.5) + Vector3(0,.872,.066)
	var carry := host.position + Vector3(.438,.835,.082)
	var hold := guest.position + Vector3(-.433,.816,.114)
	var centre := carry.lerp(middle,give).lerp(hold,take)
	item.global_position = centre
	item.rotation = Vector3.ZERO
	for side in [-1,1]:
		var grip := centre + Vector3(0,-.046,side*.174)
		Pose.reach(host,side<0,grip-Vector3(.326,0,0),show*(1-smoothstep(.67,.785,t)))
		Pose.reach(guest,side>0,grip+Vector3(.327,0,0),show*smoothstep(.374,.581,t))

func key(host: Actor, guest: Actor, t: float, show: float) -> void:
	var give := smoothstep(.38,.57,t)
	var take := smoothstep(.693,.852,t)
	var middle := host.position + Vector3(.502,1.083,.334)
	var fetch := host.position + Vector3(.31,.906,.296)
	var keep := guest.position + Vector3(-.322,1.054,-.031)
	var target := fetch.lerp(middle,give).lerp(keep,take)
	Pose.reach(host,true,target-Vector3(.05,0,.054),show*(1-smoothstep(.68,.788,t)))
	Pose.reach(guest,false,target+Vector3(.052,-.026,.061),show*smoothstep(.383,.59,t))
	var left := Pose.palm(host,true)+Vector3(.05,0,.054)
	var right := Pose.palm(guest,false)-Vector3(.052,-.026,.061)
	item.global_position = left.lerp(right,smoothstep(.615,.68,t))
	item.rotation.z = 0 if quiet else sin(t*31)*.116*(1-give+take)

func clear() -> void:
	for node: Node3D in [item,luggage]:
		if is_instance_valid(node):
			node.queue_free()
