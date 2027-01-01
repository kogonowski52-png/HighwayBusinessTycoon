extends "res://tests/northpoint_services.gd"
## Isolated profile, real gates, reserves, lanes and invoices.
const Meter = preload("res://scripts/art/parking_meter.gd")
const Cycle = preload("res://scripts/art/wash_cycle.gd")
const Staff = preload("res://scripts/employees/staff_rules.gd")
const Catalog = preload("res://data/visual/vehicle_catalog.gd")
var sales := {}
var trace: FileAccess
var ticks := 0

func record_sale(v: HbtVisit) -> void:
	sales[v.number] = sales.get(v.number, 0) + 1
	print("sale ", v.number," ", v.service," ", v.bay," worker=", v.worker," value=", v.invoice.decimal())

func step(seconds: float) -> void:
	for i in roundi(seconds/.05):
		game.tick_game(.05)
		ticks += 1
		if not trace or not traffic:
			continue
		for v: HbtVisit in traffic.live.values():
			if v.service not in ["parking","wash"]:
				continue
			trace.store_csv_line(PackedStringArray([str(ticks), str(v.number), v.service, str(v.bay),
				v.client.model, Phase.keys()[v.phase], str(v.location.x), str(v.location.y), str(v.location.z),
				str(v.walked), str(v.progress()), str(v.paid), str(v.worker), str(traffic.guards.get("wash_drive", 0)),
				str(traffic.visit_at(v.service, v.bay) == v)]))

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="):
			var path := arg.trim_prefix("--capture-dir=")
			DirAccess.make_dir_recursive_absolute(path)
			trace = FileAccess.open(path.path_join("reservations.csv"), FileAccess.WRITE)
			trace.store_line("tick,visit,site,bay,car,phase,x,y,z,walked,progress,paid,operator,wash_drive,reserved")
	save_path = "/tmp/hbt-parking-%d.cfg" % OS.get_process_id()
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(540, 960)
	game = mount(AT)
	current_scene = game
	game.set_quality(1)
	setup_services()
	traffic.completed.connect(record_sale)
	store.credit("reputation", HbtAmount.from(14))
	store.touch()
	for id: String in ["parking","wash"]:
		var profile: HbtService = store.facilities[id]
		print(id," gate ", profile.prerequisite_level," ", profile.reputation_gate," ", profile.unlock_cost," capacity ", profile.capacity_levels)
		expect(store.construction_quote(id).ready and store.unlock(id), id+" open")
		expect(store.manager_for("automation", id).is_empty() and traffic.free_worker(id) == -1, id+" no manager")
		for director in store.BOOK.MANAGERS.values():
			if director.skill=="automation" and director.get("district","north")=="north":
				expect(director.site not in [id,""], id+" has no compatible automation card")
	step(.2)
	for id: String in ["parking","wash"]:
		await manual(id)
		expect(traffic.recovered == 0,"normal manual departure "+id)
	var shortest := "loop"
	var longest := "sundown"
	for key in Catalog.CUSTOMERS:
		expect(Catalog.VEHICLES[shortest].length <= Catalog.VEHICLES[key].length and
			Catalog.VEHICLES[longest].length >= Catalog.VEHICLES[key].length,"catalog length "+key)
	print("Fleet limits ", Catalog.VEHICLES[shortest].length," ", Catalog.VEHICLES[longest].length)
	test_levels("parking", {1:1, 14:1, 15:2, 43:2, 44:3})
	test_levels("wash", {1:1, 24:1, 25:2})
	full_parking()
	double_wash()
	for id: String in ["parking","wash"]:
		automatic(id, shortest)
		automatic(id, longest)
	expect(traffic.consistent() and traffic.recovered == 0,"reservations released and no watchdog")
	expect(store.registers.parking.compare(HbtAmount.new()) > 0 and store.registers.wash.compare(HbtAmount.new()) > 0,"two tills")
	var counts := store.snapshot().per_service as Dictionary
	store.checkpoint()
	var at := store.clock
	game.free()
	await process_frame
	game = mount(at)
	current_scene = game
	store = game.economy
	traffic = game.traffic.dispatch
	step(1)
	for id: String in ["parking","wash"]:
		expect(traffic.bays[id].is_empty() and counts[id] == store.snapshot().per_service[id],"reload "+id)
		expect(store.crew[id].size() == 1,"worker restored "+id)
	expect(game.venue_activity.meter.line.is_empty(),"no restored ticket animation")
	for cycle: Cycle in game.venue_activity.bays:
		check_clear(cycle)
	print("Trace ticks ", ticks," completed ", sales)
	natural_demand()
	if trace:
		trace.close()
	game.free()
	root.get_node("RouteAudio").shut_down()
	await process_frame
	clean_save(save_path)
	result("Northpoint parking / wash")

func test_levels(id: String, thresholds: Dictionary) -> void:
	for target: int in thresholds:
		if target != store.level(id):
			store.buy_levels(id, target - store.level(id))
		step(.1)
		expect(store.level(id) == target and store.capacity(id) == thresholds[target], id+" level "+str(target))
		print(id," ", store.level(id)," bays=", store.capacity(id)," roof=", game.campus.roof_counts[id])
		if id=="parking":
			var meter: Meter = game.venue_activity.meter
			for i in 3:
				expect(meter.crosses[i].visible == (i >= thresholds[target]),"mark "+str(i))
				expect(meter.lenses[i].material_override.albedo_color.is_equal_approx(
					Meter.FREE if i < thresholds[target] else Meter.DARK),"lamp "+str(i))
		else:
			var side: Cycle = game.venue_activity.bays[1]
			expect(side.status.material_override.albedo_color.is_equal_approx(Meter.FREE if target == 25 else Meter.DARK),"side lamp")

func manual(id: String) -> void:
	game.select_site(id)
	frame_bay(id)
	var v := admit_car(id,"sprint" if id=="parking" else "coast")
	var cash := store.amount("cash")
	var register: HbtAmount = store.registers[id]
	var count: int = store.per_service[id].count
	await settle()
	for i in 6:
		for pressed in [true, false]:
			var event := InputEventScreenTouch.new()
			event.position = game.hud.serve.get_global_rect().get_center()
			event.pressed = pressed
			root.push_input(event, true)
	expect(v.phase == Phase.WORKING and v.worker == -1, id+" rapid touch")
	if v.phase != Phase.WORKING:
		return
	step(.25)
	game.select_site("fuel")
	game.wall_override = store.clock
	game.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	var snapshot := HbtCampaign.new(HbtEconomy.new())
	snapshot.storage.path = save_path
	snapshot.restore(store.clock)
	expect(snapshot.current().per_service[id].count == count,"no pending payment in save")
	expect(snapshot.current().amount("cash").compare(cash) == 0,"cash unchanged during service")
	game.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
	game.select_site(id)
	frame_bay(id)
	if id=="parking":
		var meter: Meter = game.venue_activity.meter
		for i in 110:
			step(.05)
			if meter.work_time(v) >= .44:
				break
		var guest: Node3D = game.crew.visitors[v.number]
		expect(guest.cycles=="meter" and guest.north_guest,"meter tap")
		var sk: Skeleton3D = guest.skeleton
		var hand := sk.to_global(sk.get_bone_global_pose(sk.find_bone("hand_l")).origin)
		var offset := hand - meter.screen.global_position
		print("Meter hand offset ", offset)
		expect(absf(offset.x) < .241 and absf(offset.y) < .184 and absf(offset.z) < .153,"hand reaches display")
	else:
		var cycle: Cycle = game.venue_activity.bays[0]
		expect(cycle.water.emitting and not cycle.lather.visible,"wet")
		update_until(v, .44)
		expect(cycle.lather.visible and cycle.drops.size() > 50 and cycle.jets.visible,"foam")
		update_until(v, .79)
		expect(cycle.jets.visible and not cycle.mist.emitting,"rinse")
		update_until(v, .92)
		expect(cycle.mist.emitting and not cycle.lather.visible and not cycle.water.emitting,"dry")
	for i in 150:
		step(.05)
		if v.paid:
			break
	if id=="parking":
		expect(game.venue_activity.meter.ticket.visible,"receipt at settlement")
		step(.2)
		expect(v.walked > 0 and v.walked < v.foot_length,"walk back")
	for i in 120:
		if v.phase == Phase.DEPART:
			break
		step(.05)
	expect(v.paid and v.reverse_first and traffic.visit_at(id, 0) == v,"reserved while backing out")
	if id=="parking":
		expect(game.venue_activity.meter.lenses[0].material_override.albedo_color.is_equal_approx(Meter.BUSY),"amber until release")
	step(12)
	expect(v.paid and sales.get(v.number) == 1 and store.per_service[id].count == count + 1, id+" one sale")
	expect(cash.plus(v.invoice).compare(store.amount("cash")) == 0 and register.compare(store.registers[id]) == 0, id+" wallet")
	expect(traffic.visit_at(id, 0) == null and traffic.consistent(),"released "+id)

func full_parking() -> void:
	game.select_site("parking")
	frame_bay("parking")
	var cars: Array[HbtVisit] = []
	for model in ["sprint","loop","pine"]:
		cars.append(admit_car("parking", model))
	step(2)
	expect(traffic.free_bay("parking") == -1 and traffic.bays.parking.size() == 3,"all three")
	for v in cars:
		for other in cars:
			if v != other:
				var a: Node3D = game.crew.visitors[v.number]
				var b: Node3D = game.crew.visitors[other.number]
				expect(a.position.distance_to(b.position) > .77,"separate visitors")
		expect(traffic.start_manual("parking"),"start "+str(v.bay))
		step(.3)
	step(20)
	for v in cars:
		expect(v.paid and sales.get(v.number) == 1,"one invoice "+str(v.bay))
	expect(traffic.bays.parking.is_empty() and game.venue_activity.meter.line.is_empty(),"parking clear")

func check_clear(cycle: Cycle) -> void:
	expect(not cycle.mist.emitting and not cycle.water.emitting and not cycle.foam.emitting,"dry system")
	expect(not cycle.jets.visible and not cycle.lather.visible and not cycle.pearls.visible and cycle.drops.is_empty(),"clean bay")

func double_wash() -> void:
	game.select_site("wash")
	frame_bay("wash")
	var first := admit_car("wash","sprint")
	var second := admit_car("wash","pine")
	var a: Cycle = game.venue_activity.bays[0]
	var b: Cycle = game.venue_activity.bays[1]
	expect(first.bay == 0 and second.bay == 1,"independent stops")
	expect(a.to_global(a.stop).is_equal_approx(first.location) and b.to_global(b.stop).is_equal_approx(second.location),"heights")
	expect(a.foam != b.foam and a.water != b.water and a.mist != b.mist,"independent sources")
	traffic.start_manual("wash")
	step(.85)
	expect(a.foam.emitting and not b.foam.emitting,"one active")
	traffic.start_manual("wash")
	step(.72)
	expect(a.lather.visible and b.jets.visible and a.progress > b.progress,"overlap")
	game.toggle_power()
	step(.1)
	check_clear(a)
	check_clear(b)
	expect(a.working and b.working and a.status.material_override.albedo_color.is_equal_approx(Meter.ACTIVE),"still indicator")
	game.toggle_power()
	for i in 60:
		step(.05)
		if first.paid:
			break
	check_clear(a)
	expect(not second.paid and b.working and b.water.emitting,"second keeps running")
	expect(traffic.guards.get("wash_drive") == first.number,"shared exit guard")
	step(19)
	expect(sales.get(first.number) == 1 and sales.get(second.number) == 1 and traffic.bays.wash.is_empty(),"both paid")
	check_clear(a)
	check_clear(b)

func automatic(id: String, model: String) -> void:
	game.select_site(id)
	frame_bay(id)
	if store.crew[id].is_empty():
		expect(store.hire(id),"hire "+id)
	var register: HbtAmount = store.registers[id]
	var cash := store.amount("cash")
	var v := admit_car(id, model, false)
	for i in 560:
		step(.05)
		if v.phase == Phase.WORKING:
			break
	expect(v.worker == 0 and v.phase == Phase.WORKING and v.bay == 0,"automatic reuse "+id)
	if v.phase != Phase.WORKING:
		return
	if id=="wash":
		var cycle: Cycle = game.venue_activity.bays[0]
		step(Staff.preparation_seconds(store.crew.wash[0]) - .15)
		expect(cycle.progress == 0 and not cycle.water.emitting,"no spray in preparation")
		step(.25)
		expect(cycle.water.emitting,"worker washing")
		var clearance := true
		while v.phase == Phase.WORKING:
			for brush: Node3D in cycle.brushes:
				clearance = clearance and absf(brush.position.x) > .5 * v.client.width + .122
			step(.05)
		expect(clearance,"spindles clear "+model)
	step(15)
	expect(sales.get(v.number) == 1 and v.paid and not traffic.live.has(v.number),"worker paid "+model)
	expect(store.amount("cash").compare(cash) == 0 and store.registers[id].compare(register.plus(v.invoice)) == 0,"worker till "+id)

func natural_demand() -> void:
	# Continue the developed QA profile with the original demand generator.
	expect(store.hire("fuel"),"fuel hire")
	for id: String in ["parking","wash"]:
		while store.crew[id].size() < store.capacity(id):
			if not store.hire(id):
				break
	traffic.spawning = true
	var before := store.snapshot().per_service as Dictionary
	var maxima := {"parking":0,"wash":0}
	var consistent := true
	for i in 3600:
		step(.05)
		for id in maxima:
			maxima[id] = maxi(maxima[id], traffic.bays[id].size())
		consistent = consistent and traffic.consistent()
	print("Natural demand 180s admitted ", traffic.admitted," departed ", traffic.departed,
		" abandoned ", traffic.abandoned," recovered ", traffic.recovered," peak ", maxima)
	expect(consistent,"sector ownership under mixed traffic")
	for id: String in ["fuel","parking","wash"]:
		var delta: int = store.per_service[id].count - before[id].count
		print("Natural ", id," ", delta)
		expect(delta > 0, id+" mixed traffic")
