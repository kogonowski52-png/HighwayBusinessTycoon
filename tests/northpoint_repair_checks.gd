extends "res://tests/northpoint_repair.gd"
## Real arrivals, with an independent, accelerated geometry probe below.
const Pose = preload("res://scripts/art/counter_pose.gd")
const Rig = preload("res://scripts/art/repair_visit.gd")
const Car = preload("res://scripts/traffic/vehicle_manager.gd")
var sales := {}
var contacts: FileAccess
var worst := 0.0

func sale(v: HbtVisit) -> void:
	sales[v.number] = sales.get(v.number,0)+1
	print("invoice ",v.number," ",v.service," ",v.worker," ",v.invoice.decimal()," paid ",v.paid)

func wheels(car: Car, removed := -1) -> bool:
	for i in car.wheels.size():
		var matrix := car.wheel_instances.get_instance_transform(i)
		if i==removed:
			if not is_zero_approx(matrix.basis.determinant()):
				return false
		elif not matrix.is_equal_approx(car.wheel_pose(i)):
			return false
	return car.missing_wheel==removed

func restored(car: Car) -> bool:
	return wheels(car) and is_zero_approx(car.decoration.position.y) and is_equal_approx(car.ground_contact.position.y,car.contact_y)

func check_grips(rig: Rig, label: String) -> void:
	var max_error := 0.0
	for i in rig.grips.size():
		max_error = maxf(max_error,Pose.palm(rig.mechanic,i==0).distance_to(rig.grips[i]))
	worst = maxf(worst,max_error)
	var gap := rig.rim.distance_to(rig.socket) if not rig.garage and rig.tool.visible else 0.0
	contacts.store_csv_line(PackedStringArray([label,str(rig.number),str(rig.t),str(rig.bay),str(rig.height),str(rig.index),
		str(rig.axle),str(rig.rim),str(rig.socket),str(gap),str(max_error),str(rig.table.position),str(rig.off)]))
	expect(max_error<.092 and not rig.grips.is_empty(),"grip "+label+" "+str(max_error))
	if not rig.garage and rig.tool.visible:
		expect(gap<.001,"socket touches rim")

func fleet() -> void:
	# Presentation-only clock at the absolute floor, outside the live dispatch.
	var unit := Car.new()
	game.add_child(unit)
	var models: Array = VEHICLES.CUSTOMERS.duplicate()
	for model: String in models:
		unit.build(model,0,false,"north")
		unit.reset_drive()
		for site: String in ["tires","workshop"]:
			var v := HbtVisit.new()
			v.service = site
			v.bay = models.find(model)%2
			v.location = Routes.position_of(site,v.bay)
			v.yaw = Routes.stopping_yaw(site)
			v.duration = .65
			v.phase = Phase.WORKING
			unit.position = v.location
			unit.rotation.y = v.yaw
			var tech: Node3D = game.crew.person("mechanic",Rig.station(site,v.bay),false,false,site,v.bay)
			var view := Rig.new()
			game.add_child(view)
			view.setup(v,.65)
			# Start outside the view with the stale rotation of a pooled car.
			v.timer = .65
			unit.hide()
			unit.rotation.y = 0.0
			view.sample(v,unit,tech,false,false)
			expect(not view.visible and not view.table,"deferred props "+model)
			unit.rotation.y = v.yaw
			unit.show()
			var transitions := 0
			for i in 21:
				v.timer = .65*(1-i*.05)
				var off := view.off
				view.sample(v,unit,tech,false,false)
				if off!=view.off:
					transitions += 1
				if i in [7,11,15] and site=="tires" or i==15 and site=="workshop":
					check_grips(view,model+" "+site)
				if i==11:
					if site=="tires":
						var centre := unit.decoration.to_global(unit.wheels[view.index].position)
						expect(view.off and view.hub.visible and view.axle.is_equal_approx(centre) and
							view.hub.position.distance_to(centre)<unit.radius*.23,"coaxial hub "+model)
						expect(view.table.position.y==v.location.y and view.arms[0].visible,"floor jack")
						unit.spin(.32)
						expect(wheels(unit,view.index),"hidden through wheel update "+model)
					else:
						expect(view.table.visible and is_equal_approx(view.table.position.y+.061,v.location.y+view.height),"table "+model)
				if i==15 and site=="workshop":
					expect(view.passed.visible,"test passed")
			expect(transitions==(2 if site=="tires" else 0) and restored(unit),"single replacement and lowered "+model)
			view.clear()
			tech.queue_free()
			unit.suspension(.12,1,.05)
			expect(wheels(unit) and unit.steering>0,"rolling and steering restored")
		await process_frame
	unit.queue_free()
	print("Fleet ",models.size()," models, both services, .65 s. Maximum sampled grip gap ",worst)

func cancel_and_reuse() -> void:
	var v := admit_car("tires","sprint")
	traffic.start_manual("tires")
	until_work(v,.54)
	var car: Car = game.traffic.vehicles[v.number]
	var rig: Rig = game.crew.repairs[v.number]
	expect(rig.off and wheels(car,rig.index),"active removal")
	var amount := store.amount("cash")
	traffic.dispose(v)
	step(.1)
	expect(not rig.visible and not game.crew.repairs.has(v.number) and restored(car),"cancel cleanup")
	expect(amount.compare(store.amount("cash"))==0 and not sales.has(v.number),"cancel not paid")
	# The pool is keyed by model AND paint. Exercise the exact returned node.
	var again := HbtVisit.new()
	again.number = -42
	again.client = v.client.duplicate()
	again.location = v.location
	game.traffic.add_vehicle(again)
	expect(car==game.traffic.vehicles[again.number] and restored(car),"same instance from pool")
	game.traffic.remove_vehicle(again)

func check_job(site: String) -> void:
	var garage := site=="workshop"
	var profile: HbtService = store.facilities[site]
	var last := 17 if garage else 21
	expect(profile.task=="repair" and profile.role=="mechanic" and profile.unlock_cost==(1750 if garage else 2720),"gate")
	expect(store.level(site)==0 and store.capacity(site)==0 and not game.campus.roof_ads[site].visible,"closed")
	game.select_site(site)
	expect(store.unlock(site) and store.capacity(site)==1 and game.campus.roof_ads[site].visible,"level 1")
	frame_bay(site)
	var bounds: AABB = game.site_buttons.venue_bounds(site)
	expect(bounds.has_point(Routes.position_of(site,0)+Vector3.UP),"selection bounds")
	var v := admit_car(site,"sprint")
	var car: Car = game.traffic.vehicles[v.number]
	expect(restored(car) and (v.footpath.is_empty()==garage),"arrival")
	await settle()
	for i in 3:
		for pressed in [true,false]:
			var event := InputEventScreenTouch.new()
			event.position = game.hud.serve.get_global_rect().get_center()
			event.pressed = pressed
			root.push_input(event,true)
	step(.2)
	expect(v.phase==Phase.WORKING and v.worker==-1 and game.crew.manual.has(v.number),"manual HUD")
	if v.phase!=Phase.WORKING:
		return
	var rig: Rig = game.crew.repairs[v.number]
	until_work(v,.71 if garage else .35)
	check_grips(rig,site)
	expect(rig.height>0 and car.position==v.location and not game.effects.sparks.emitting,"visual lift only")
	if not garage:
		until_work(v,.53)
		expect(rig.off and wheels(car,rig.index),"one missing wheel")
	else:
		expect(rig.passed.visible and game.venue_activity.door_progress>.98,"open gate and tablet")
	var frozen := rig.seconds
	var previous := rig.t
	var count: int = store.per_service[site].count
	game.wall_override = store.clock
	game.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	var snapshot := HbtCampaign.new(HbtEconomy.new())
	snapshot.storage.path = save_path
	snapshot.restore(store.clock)
	expect(snapshot.current().per_service[site].count==count,"unpaid save")
	game.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
	game.toggle_view()
	game.aim_camera(Vector3.ZERO,OFFSET,46)
	step(.05)
	game.toggle_view()
	frame_bay(site)
	store.buy_levels(site,1)
	step(.05)
	expect(rig==game.crew.repairs[v.number] and rig.t>=previous and rig.seconds==frozen,"resume zoom upgrade")
	game.toggle_power()
	step(.1)
	expect(rig.quiet,"reduced movement")
	game.toggle_power()
	var cash := store.amount("cash")
	step(v.timer+.075)
	expect(v.paid and not rig.visible and not game.crew.repairs.has(v.number) and restored(car),"restored before backing out")
	expect(store.amount("cash").compare(cash.plus(v.invoice))==0,"wallet")
	for i in 160:
		if v.phase==Phase.DEPART:
			break
		step(.05)
	expect(v.reverse_first and restored(car) and not game.crew.visitors.has(v.number),"reverse after return")
	step(16)
	expect(sales.get(v.number)==1 and not traffic.live.has(v.number) and restored(car),"one sale and release")
	if not garage:
		cancel_and_reuse()
	for level in [last-1,last]:
		store.buy_levels(site,level-store.level(site))
		expect(store.level(site)==level and store.capacity(site)==(2 if level==last else 1),"capacity "+str(level))
	var a := admit_car(site,"loop")
	var b := admit_car(site,"pine")
	step(4)
	if not garage:
		expect(game.crew.visitors[a.number].position.distance_to(game.crew.visitors[b.number].position)>.7,"distinct waiting guests")
	traffic.start_manual(site)
	step(1.74 if garage else 3.09)
	traffic.start_manual(site)
	step(.23)
	expect(game.crew.repairs.has(a.number) and game.crew.repairs.has(b.number),"two jobs")
	var other: Rig = game.crew.repairs[b.number]
	expect(other.mechanic.position.distance_to(game.crew.repairs[a.number].mechanic.position)>1.1,"two mechanics")
	expect(store.hire(site) and a.worker==-1 and b.worker==-1,"hire during service")
	var split := false
	for i in 720:
		step(.05)
		if a.phase==Phase.DEPART and b.phase==Phase.WORKING and other.height>0:
			split = true
			if garage and traffic.visit_at(site,0)==null and game.venue_activity.door_progress==0:
				expect(other.visible,"side bay independent")
		if not traffic.live.has(a.number) and not traffic.live.has(b.number):
			break
	expect(split and sales.get(a.number)==1 and sales.get(b.number)==1 and not traffic.live.has(b.number),"independent release "+site)
	for j in 10:
		expect(store.train(site,0),"train")
	var register: HbtAmount = store.registers[site]
	var auto := admit_car(site,"sprint",false)
	step(30)
	expect(auto.worker==0 and sales.get(auto.number)==1 and register.plus(auto.invoice).compare(store.registers[site])==0,"staff till")
	print(site," level ",last," employee seconds ",store.duration(site,0)," split ",split)

func first_customer(_tier: int, _preview: bool) -> void:
	prepare()
	# Clear the starting fuel customer before timing the two motor shops.
	expect(traffic.start_manual("fuel"),"serve initial driver")
	step(12)
	contacts = FileAccess.open(captures.path_join("contacts.csv"),FileAccess.WRITE)
	contacts.store_line("profile,visit,progress,bay,height,wheel,axle,rim,socket,socket_gap,hand_gap,support,removed")
	traffic.completed.connect(sale)
	await check_job("workshop")
	await check_job("tires")
	print("Dispatch consistent ",traffic.consistent()," recoveries ",traffic.recovered," abandoned ",traffic.abandoned)
	expect(traffic.consistent() and traffic.recovered==0 and traffic.abandoned==0,"no gridlock")
	await fleet()
	contacts.close()
	store.buy_levels("fuel",4)
	store.hire("fuel")
	var pending := admit_car("tires","coast",false)
	for i in 580:
		step(.05)
		if game.crew.repairs.has(pending.number) and game.crew.repairs[pending.number].off:
			break
	var current: Rig = game.crew.repairs[pending.number]
	expect(current.off,"switch at removal")
	var served: int = store.per_service.tires.count
	store.checkpoint()
	for district: String in ["desert","north"]:
		await game.travel_to(district)
		for j in 220:
			await process_frame
			if current_scene!=game and current_scene and current_scene.mounted and current_scene.economy.district==district:
				game = current_scene
				game.set_physics_process(false)
				break
		expect(game.economy.district==district and not is_instance_valid(current),"region cleanup "+district)
	expect(game.crew.repairs.is_empty() and game.economy.per_service.tires.count==served,"no replay after return")
