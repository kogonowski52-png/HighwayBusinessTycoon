extends Node3D

const Repair = preload("res://scripts/art/repair_visit.gd")
const Counter = preload("res://scripts/art/counter_visit.gd")
const Pose = preload("res://scripts/art/counter_pose.gd")
const Meter = preload("res://scripts/art/parking_meter.gd")
const Routes = preload("res://data/economy/routes.gd")
const RegionalRoutes = preload("res://data/world/regional_routes.gd")
const ViewVolume = preload("res://scripts/art/view_volume.gd")
const Actor = preload("res://scripts/customers/customer_manager.gd")
const Managers = preload("res://data/economy/managers.gd")
const MANAGER_SPOTS := {
	"ada": Vector3(-5.58, 0.28, -2.06), "iga": Vector3(-15.12, 0.29, -6.43),
	"maks": Vector3(8.34, 0.25, -13.92), "mira": Vector3(15.24, 0, 0.76),
	"leon": Vector3(-7.31, 0.30, -14.42), "vera": Vector3(-8.17, 0.30, -14.45),
}

var exchanges := {}
var repairs: Dictionary[int,Repair] = {}

func service_bay(site: String) -> bool:
	return meter != null and site in ["workshop","tires"]

func show_repairs(dispatch: HbtDispatch, vehicles: Dictionary, width: float) -> void:
	for number: int in repairs.keys():
		var v: HbtVisit = dispatch.live.get(number)
		var repair := repairs[number]
		if not v or v.phase!=HbtVisit.Phase.WORKING or v.bay!=repair.bay or not vehicles.has(number):
			repair.clear()
			repairs.erase(number)
			continue
		var tech: Actor = performer(v)
		if tech:
			repair.sample(v,vehicles[number],tech,dispatch.economy.low_power,width>26)

func finish_repair(v: HbtVisit) -> void:
	if repairs.has(v.number):
		repairs[v.number].clear()
		repairs.erase(v.number)


func counter(site: String) -> bool:
	return meter != null and site in ["restaurant","motel"]

func exchange(number: int) -> Counter:
	if not exchanges.has(number):
		exchanges[number] = Counter.new()
	return exchanges[number]

func begin(v: HbtVisit, store: HbtEconomy) -> void:
	if service_bay(v.service):
		var rig := Repair.new()
		meter.get_parent().add_child(rig)
		rig.setup(v,store.duration(v.service,v.worker))
		repairs[v.number] = rig
	elif counter(v.service):
		exchange(v.number).seconds = store.duration(v.service,v.worker)

func release_visit(v: HbtVisit) -> void:
	finish_repair(v)
	if exchanges.has(v.number):
		exchanges[v.number].clear()
		exchanges.erase(v.number)

var meter: Meter
var routes: Object = Routes
var staff: Dictionary = {}
var directors: Dictionary = {}
var manual: Dictionary = {}
var visitors: Dictionary = {}
var welcome_left := 0.0
var visual_area := ViewVolume.new()

func actor_count() -> int:
	return get_child_count()

func set_detail(actor: Actor) -> void:
	actor.set_detailed_animation(visual_area.sees(actor.position, 3.7))

func roster(economy: HbtEconomy) -> void:
	for id in economy.facilities:
		if not staff.has(id):
			staff[id] = []
		for index in range(staff[id].size(), economy.crew[id].size()):
			var profile: HbtService = economy.facilities[id]
			var local: bool = routes == Routes and id == "fuel"
			var actor := person(profile.role, standby(id, index), local, false, id,index)
			if meter and id in ["parking","wash"]:
				actor.scale = Vector3.ONE * .788
			staff[id].append(actor)
			if local:
				actor.rotation.y = -.36
				actor.skeleton.skeleton_updated.connect(get_parent().sync_guest_tool)
		for index in economy.crew[id].size():
			var details: Dictionary = economy.crew[id][index]
			staff[id][index].show_rank(details.rank, details.get("specialty", ""))
	for id in economy.equipped:
		if not directors.has(id):
			directors[id] = person(id, manager_post(id))
	for id in directors.keys():
		if id not in economy.equipped:
			directors[id].queue_free()
			directors.erase(id)

func update(economy: HbtEconomy, dispatch: HbtDispatch, delta: float) -> void:
	visual_area.update(get_viewport().get_camera_3d())
	var jobs := {}
	var assignments := {}
	for visit: HbtVisit in dispatch.live.values():
		if not visit.footpath.is_empty() and visit.phase != HbtVisit.Phase.DEPART:
			update_visitor(visit, delta)
		if visit.phase != HbtVisit.Phase.WORKING:
			continue
		var profile: HbtService = economy.facilities[visit.service]
		if visit.worker >= 0:
			jobs[identity(visit.service, visit.worker)] = visit
		elif visit.worker == economy.MANAGER_WORKER and directors.has(visit.director):
			assignments[visit.director] = visit
		elif (visit.service != "fuel" or visit.bay != 0) and not manual.has(visit.number):
			var role := profile.role if visit.director.is_empty() else visit.director
			var actor := person(role, work_post(visit.service, visit.bay), false, false, visit.service,visit.bay)
			if meter and visit.service in ["parking","wash"]:
				actor.scale = Vector3.ONE * .788
			if not counter(visit.service) and not service_bay(visit.service):
				orient(actor, visit)
				actor.play(profile.task)
			manual[visit.number] = actor
	for id in manual.keys():
		var ticket: HbtVisit = dispatch.live.get(id)
		if ticket == null or ticket.phase != HbtVisit.Phase.WORKING:
			manual[id].queue_free()
			manual.erase(id)
		elif not counter(ticket.service) and not service_bay(ticket.service):
			set_detail(manual[id])
	for number in visitors.keys():
		var ticket: HbtVisit = dispatch.live.get(number)
		if ticket == null or ticket.phase == HbtVisit.Phase.DEPART:
			visitors[number].queue_free()
			visitors.erase(number)
			if exchanges.has(number):
				exchanges[number].clear()
				exchanges.erase(number)
			if meter:
				meter.forget(number)
	for id in staff:
		for index in range(staff[id].size()):
			var job: HbtVisit = jobs.get(identity(id, index))
			var actor: Actor = staff[id][index]
			if service_bay(id):
				if not job:
					var rest := standby(id,index)
					actor.position = rest if economy.low_power else actor.position.move_toward(rest,delta*2.35)
					actor.rotation.y = .34 if actor.position==rest else atan2(rest.x-actor.position.x,rest.z-actor.position.z)
					Pose.animate(actor,"idle" if actor.position==rest else "walk",actor.position.distance_to(rest)*5)
				continue
			if counter(id):
				if not job:
					actor.position = standby(id,index)
					actor.rotation.y = .2
					Pose.animate(actor,"idle",0.0)
				continue
			if actor.north_attendant:
				attend(actor, job, index, delta, economy.low_power)
			else:
				walk_to_work(actor, job, standby(id, index), economy.facilities[id].task, delta)
	for id in directors:
		var job: HbtVisit = assignments.get(id)
		var task: String = "service" if job == null else economy.facilities[job.service].task
		walk_to_work(directors[id], job, manager_post(id), task, delta)

	if meter:
		var camera := get_viewport().get_camera_3d()
		for number: int in visitors:
			var visit: HbtVisit = dispatch.live[number]
			if counter(visit.service):
				var host: Actor = performer(visit) if visit.phase == HbtVisit.Phase.WORKING else null
				exchange(number).update(visit,visitors[number],host,delta,economy.low_power,camera != null and camera.size > 26)
				if host:
					# The hand targets replace the stock loop, but the actor
					# still performs the task specified by this facility.
					host.cycles = economy.facilities[visit.service].task

func greet() -> void:
	welcome_left = .68
	staff.fuel[0].play("service", 0.0)

func attend(actor: Actor, job: HbtVisit, index: int, delta: float, still: bool) -> void:
	set_detail(actor)
	if index == 0 and welcome_left > 0.0:
		welcome_left = maxf(0, welcome_left - delta) if not still else 0.0
		if welcome_left > 0.0:
			return
	var target := standby("fuel", index)
	if job:
		target = get_parent().filler_position(job) if job.bay == 0 else routes.worker_at("fuel", job.bay)
	# Pass in front of parked cars if the dispatcher switches bays.
	var way := target
	if absf(target.x - actor.position.x) > .42 and (actor.position.x < 0 or target.x < 0):
		way.z = 4.30
		if actor.position.z < 4.24:
			way.x = actor.position.x
	var offset := way - actor.position
	actor.position = target if still else actor.position.move_toward(way, delta * 3.24)
	var walking := actor.position.distance_to(target) > .04
	var yaw := atan2(offset.x, offset.z) if walking else -.36
	if job and not walking:
		yaw = -1.34 if job.bay == 0 else -2.22
	if walking and job and way == target:
		yaw = lerp_angle(yaw, -1.34 if job.bay == 0 else -2.22, 1.0 - smoothstep(.08, .73, offset.length()))
	actor.rotation.y = yaw if still else lerp_angle(actor.rotation.y, yaw, minf(delta * 14, 1.0))
	actor.play("walk" if walking else "fuel" if job else "idle")

func walk_to_work(actor: Actor, job: HbtVisit, post: Vector3, task: String, delta: float) -> void:
	set_detail(actor)
	var target: Vector3 = post if job == null else work_post(job.service, job.bay)
	var offset := target - actor.position
	var distance := offset.length()
	if distance > 0.045:
		actor.position = actor.position.move_toward(target, delta * 2.32)
		actor.rotation.y = lerp_angle(actor.rotation.y, atan2(offset.x, offset.z), minf(delta * 12.0, 1.0))
	if job != null and distance < 0.33:
		orient(actor, job)
		actor.play(task)
	else:
		actor.play("walk" if distance > 0.045 else "idle")

func work_post(id: String, bay: int) -> Vector3:
	# Keep the operator clear of the two moving rollers and the shared lane.
	if service_bay(id):
		return Repair.station(id,bay)
	if routes == Routes and id == "wash":
		return routes.position_of(id, bay) + (Vector3(-2.01, -.265, 1.83) if bay == 0 else Vector3(1.23, 0, 1.12))
	if routes == Routes and id == "parking":
		return routes.position_of(id, bay) + Vector3(-.84 if bay == 0 else .84, 0, 1.915)
	return routes.worker_at(id, bay)

func update_visitor(visit: HbtVisit, delta: float) -> void:
	var parking := meter != null and visit.service == "parking"
	if not visitors.has(visit.number):
		var role := "driver" if visit.client.kind == "truck" else "customer"
		visitors[visit.number] = person(role, visit.footpath[0], false, parking, visit.service)
	if counter(visit.service):
		return
	var guest: Actor = visitors[visit.number]
	var delivery: bool = routes is RegionalRoutes and routes.district == "valley" and visit.service == "market" and visit.client.model in ["parcel", "post"]
	if delivery and not is_instance_valid(guest.prop):
		guest.attach_prop("Crate")
	var next := meter.destination(visit, guest, delta) if parking else visit.foot_position(visit.walked)
	if meter and visit.service=="tires":
		# Walk clear of the rear axle, then fan out at the shared kerb.
		var path := visit.footpath
		var turn := path[0].distance_to(path[1])
		var ramp := smoothstep(.08,turn,visit.walked)
		next.z += .94*ramp*(1.0-smoothstep(-30.58,-29.03,next.x))
		if visit.bay==1:
			next += Vector3(.42,0,1.08)*smoothstep(visit.foot_length-2.0,visit.foot_length,visit.walked)
	var shift := next - guest.position
	guest.position = next
	set_detail(guest)
	if delivery:
		guest.prop.visible = visit.walked > .90 and visit.phase != HbtVisit.Phase.EXIT_WAIT
	if visit.phase != HbtVisit.Phase.EXIT_WAIT and visit.walked < 0.91:
		guest.rotation.y = visit.yaw + PI * 0.5
		guest.pose_at("exit_car", visit.walked / 0.91 * 0.51)
		return
	if shift.length_squared() > 0.000005:
		guest.rotation.y = lerp_angle(guest.rotation.y, atan2(shift.x, shift.z), minf(delta * 12.0, 1.0))
		guest.play("carry" if delivery and guest.prop.visible else "walk")
	elif meter and visit.service=="tires":
		guest.rotation.y = -1.27
		guest.play("idle")
	elif parking:
		meter.face_screen(guest, visit, delta)
	else:
		guest.play("service" if visit.phase == HbtVisit.Phase.WORKING else "idle")

func performer(visit: HbtVisit) -> Node3D:
	if visit.worker >= 0:
		return staff[visit.service][visit.worker]
	return directors.get(visit.director, manual.get(visit.number))

func person(role: String, at: Vector3, local := false, parking := false, site := "", slot := 0) -> Actor:
	var figure := Actor.new()
	figure.role = role
	if service_bay(site) and role=="mechanic":
		figure.costume = ("garage" if site=="workshop" else "redline")+"_tech"+str(1+slot%2)
		figure.scale = Vector3.ONE*.766
	elif service_bay(site) and role=="customer":
		figure.north_guest = true
		figure.scale = Vector3.ONE*.746
	elif counter(site):
		figure.costume = ("juniper" if site == "restaurant" else "motel") + ("_guest" if role == "customer" else "_host")
		figure.scale = Vector3.ONE * .766
	figure.north_attendant = local
	figure.north_guest = parking or figure.north_guest
	if parking:
		figure.scale = Vector3.ONE * .785
	figure.position = at
	add_child(figure)
	return figure

func identity(id: String, index: int) -> String:
	return "%s:%d" % [id, index]

func standby(id: String, index: int) -> Vector3:
	if service_bay(id):
		return Repair.station(id,index%2)+Vector3(-.14,0,-.605)
	if counter(id):
		return Counter.stand(id,index)
	if routes == Routes and id == "fuel":
		return Vector3(4.09, 0, 3.91) if index == 0 else Vector3(-2.2, 0, 4.26)
	if routes == Routes and id == "wash":
		return work_post(id, mini(index, 1)) + Vector3(-.9 if index == 0 else .7, 0, .335)
	return routes.worker_at(id, index) + Vector3(0.63, 0, -0.76)

func manager_post(id: String) -> Vector3:
	if routes == Routes and MANAGER_SPOTS.has(id):
		return MANAGER_SPOTS[id]
	var site: String = Managers.ROSTER[id].site
	if routes is RegionalRoutes:
		if not routes.layout.plots.has(site):
			site = "fuel"
	elif routes != Routes and site not in routes.FRONTS:
		site = "fuel"
	return routes.worker_at(site, 0) + Vector3(-0.74, 0.0, -0.50)

func orient(actor: Actor, job: HbtVisit) -> void:
	var relative := job.location - actor.position
	actor.rotation.y = 0.18 if job.service == "market" else atan2(relative.x, relative.z)
