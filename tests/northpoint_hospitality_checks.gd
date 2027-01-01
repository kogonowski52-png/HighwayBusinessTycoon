extends "res://tests/northpoint_hospitality.gd"
## Real Dispatch and economy. The recording profile only supplies money and demand.
const Pose = preload("res://scripts/art/counter_pose.gd")
const Counter = preload("res://scripts/art/counter_visit.gd")
const Actor = preload("res://scripts/customers/customer_manager.gd")
var sales := {}
var hands := {}
var counts := {}
var visits := {}
var ledger: FileAccess

func record_sale(v: HbtVisit) -> void:
	sales[v.number] = sales.get(v.number,0)+1
	print("sale ",v.number," ",v.service," ",v.bay," worker=",v.worker," value=",v.invoice.decimal())

func step(seconds: float) -> void:
	for i in roundi(seconds/.05):
		game.tick_game(.05)
		if traffic == null:
			continue
		var seen := {}
		for v: HbtVisit in traffic.live.values():
			if v.service not in ["restaurant","motel"] or not game.crew.exchanges.has(v.number):
				continue
			var scene: Counter = game.crew.exchanges[v.number]
			var guest: Actor = game.crew.visitors[v.number]
			if v.phase==Phase.WORKING and scene.stage==2 and scene.item and scene.item.visible:
				var host: Actor = game.crew.performer(v)
				if not hands.has(v.number):
					var span := 0.0
					if v.service == "restaurant":
						for side in [-1,1]:
							var offset := Vector3(0,-.046,side*.174)
							span = maxf(span,Pose.palm(host,side<0).distance_to(scene.item.global_position + offset - Vector3(.326,0,0)))
							span = maxf(span,Pose.palm(guest,side>0).distance_to(scene.item.global_position + offset + Vector3(.327,0,0)))
						expect(scene.item.global_basis.y.normalized().is_equal_approx(Vector3.UP),"tray upright")
					else:
						print("grips ", Pose.palm(host,true)-scene.item.global_position," ",Pose.palm(guest,false)-scene.item.global_position)
						span = maxf(Pose.palm(host,true).distance_to(scene.item.global_position),
							Pose.palm(guest,false).distance_to(scene.item.global_position))
						expect(Pose.palm(guest,true).distance_to(scene.luggage.to_global(Vector3.UP*.867))<.09,"handle")
					print("Hand offset ",v.service," ",v.bay," ",span," #",v.number," work=",scene.seconds)
					hands[v.number] = span
					expect(span<.19 and is_equal_approx(v.walked,v.foot_length),"contact after walk")
			if v.phase==Phase.WORKING and scene.stage>0:
				if not visits.has(v.number):
					visits[v.number] = scene.item.get_instance_id()
				if visits[v.number] != scene.item.get_instance_id() or v.walked < v.foot_length:
					expect(false,"one item, only at post")
			if v.phase==Phase.WORKING and scene.progress>.48:
				for other: Vector3 in seen.values():
					if guest.position.distance_to(other)<1.32:
						expect(false,"guest clearance")
				seen[v.number] = guest.position
			if ledger:
				ledger.store_csv_line(PackedStringArray([str(store.clock),str(v.number),v.service,str(v.bay),
					Phase.keys()[v.phase],str(v.walked),str(v.paid),str(v.worker),str(scene.stage),
					str(guest.position),str(traffic.guards.get("back",0))]))

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir="):
			var path := arg.trim_prefix("--capture-dir=")
			DirAccess.make_dir_recursive_absolute(path)
			ledger = FileAccess.open(path.path_join("reservations.csv"),FileAccess.WRITE)
			ledger.store_line("clock,visit,site,bay,phase,walked,paid,operator,stage,guest,back_sector")
	save_path = "/tmp/hbt-desk-%d.cfg" % OS.get_process_id()
	root.content_scale_size = Vector2i(1080,1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(540,960)
	game = mount(AT)
	current_scene = game
	game.set_quality(1)
	prepare_counters()
	traffic.completed.connect(record_sale)
	for site: String in ["restaurant","motel"]:
		var profile: HbtService = store.facilities[site]
		print(site," gate ",profile.prerequisite_level," ",profile.reputation_gate," ",profile.unlock_cost," capacity ",profile.capacity_levels)
		expect(store.level(site)==0 and store.capacity(site)==0 and game.campus.markers[site].visible,"closed")
		expect(store.manager_for("automation",site).is_empty() and traffic.free_worker(site)==-1,"no manager")
		expect(store.construction_quote(site).ready and store.unlock(site),"purchase "+site)
		game.select_site(site)
		frame_bay(site)
		step(.2)
		expect(store.capacity(site)==1 and not game.campus.markers[site].visible,"open")
		var solo := admit_car(site,"sprint")
		var count: int = store.per_service[site].count
		var register: HbtAmount = store.registers[site]
		await settle()
		for i in 4:
			for pressed in [true,false]:
				var event := InputEventScreenTouch.new()
				event.position = game.hud.serve.get_global_rect().get_center()
				event.pressed = pressed
				root.push_input(event,true)
		step(.25)
		expect(solo.phase==Phase.WORKING and solo.worker==-1 and game.crew.manual.has(solo.number),"touch")
		var scene: Counter = game.crew.exchanges[solo.number]
		expect(scene.progress==0 and not scene.item,"not yet at counter")
		while solo.phase==Phase.WORKING and scene.progress<.46:
			step(.05)
		var item := scene.item
		var seconds := scene.seconds
		store.buy_levels(site,1)
		game.wall_override = store.clock
		game.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
		var snapshot := HbtCampaign.new(HbtEconomy.new())
		snapshot.storage.path = save_path
		snapshot.restore(store.clock)
		expect(snapshot.current().per_service[site].count==count,"no pending transaction in save")
		game.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
		game.toggle_view()
		step(.15)
		game.toggle_view()
		frame_bay(site)
		game.toggle_power()
		step(.15)
		expect(not game.motion_enabled() and scene.quiet,"reduced motion")
		game.toggle_power()
		step(.12)
		expect(item==scene.item and seconds==scene.seconds,"same offer after pause, zoom, upgrade and power")
		var cash := store.amount("cash")
		step(solo.timer+.25)
		expect(solo.phase==Phase.EXIT_WAIT and solo.walked>0 and not item.visible,"walking back")
		expect(cash.plus(solo.invoice).compare(store.amount("cash"))==0 and store.registers[site].compare(register)==0,"manual wallet")
		step(14)
		check_exit(solo)
		for level: int in ([18,19] if site=="restaurant" else [19,20,49,50]):
			store.buy_levels(site,level-store.level(site))
			step(.1)
			var bays := (1 if level<19 else 2) if site=="restaurant" else (1 if level<20 else 2 if level<50 else 3)
			print(site," level=",store.level(site)," capacity=",store.capacity(site))
			expect(store.level(site)==level and store.capacity(site)==bays,"level "+str(level))
		var group: Array[HbtVisit] = []
		for i in store.capacity(site):
			group.append(admit_car(site,["loop","sprint","pine"][i]))
		step(3.6 if site=="restaurant" else 5.32)
		for v in group:
			expect(traffic.start_manual(site),"full "+site)
		step(store.duration(site,-1)*.52)
		expect(store.hire(site),"hire during service")
		step(.26)
		for v in group:
			expect(v.worker==-1 and game.crew.manual.has(v.number),"manual kept")
		expect(game.crew.staff[site].size()==1,"one employee")
		step(25)
		for v in group:
			check_exit(v)
		for j in 10:
			expect(store.train(site,0),"train")
		cash = store.amount("cash")
		register = store.registers[site]
		var automatic := admit_car(site,"sprint",false)
		step(28)
		expect(automatic.worker==0 and cash.compare(store.amount("cash"))==0,"automated")
		expect(register.plus(automatic.invoice).compare(store.registers[site])==0,"till")
		check_exit(automatic)
		var cancelled := admit_car(site,"loop",false)
		for j in 650:
			step(.05)
			if game.crew.exchanges.has(cancelled.number) and game.crew.exchanges[cancelled.number].stage==1:
				break
		expect(game.crew.exchanges.has(cancelled.number),"cancel active")
		traffic.dispose(cancelled)
		step(.2)
		expect(not game.crew.exchanges.has(cancelled.number) and not sales.has(cancelled.number),"cancelled without charge")
		counts[site] = store.per_service[site].count
	expect(traffic.consistent() and traffic.recovered==0,"no stalled cars")
	var pending := admit_car("motel","sprint",false)
	for j in 650:
		step(.05)
		if game.crew.exchanges.has(pending.number) and game.crew.exchanges[pending.number].stage==1:
			break
	var fob: Node3D = game.crew.exchanges[pending.number].item
	store.checkpoint()
	var at := store.clock
	game.free()
	traffic = null
	await process_frame
	expect(not is_instance_valid(fob),"region released")
	game = mount(at)
	current_scene = game
	store = game.economy
	traffic = game.traffic.dispatch
	step(.25)
	for site: String in counts:
		expect(store.crew[site].size()==1 and store.per_service[site].count==counts[site] and traffic.bays[site].is_empty(),"reload")
	expect(game.crew.exchanges.is_empty(),"no restored scene")
	hands.clear()
	visits.clear()
	natural_demand()
	if ledger:
		ledger.close()
	game.free()
	root.get_node("RouteAudio").shut_down()
	await process_frame
	clean_save(save_path)
	result("Northpoint hospitality")

func check_exit(v: HbtVisit) -> void:
	expect(v.paid and sales.get(v.number)==1,"one payment "+str(v.number))
	expect(hands.has(v.number),"observed exchange "+str(v.number))
	expect(not game.crew.visitors.has(v.number) and not game.crew.exchanges.has(v.number) and not traffic.live.has(v.number),"released")

func natural_demand() -> void:
	for site: String in ["fuel","market","parking"]:
		store.hire(site)
	traffic.spawning = true
	var before := store.snapshot().per_service as Dictionary
	var consistent := true
	for i in 3600:
		step(.05)
		consistent = consistent and traffic.consistent()
	print("Natural demand 180s admitted ",traffic.admitted," departed ",traffic.departed,
		" abandoned ",traffic.abandoned," recovered ",traffic.recovered)
	expect(consistent,"sector ownership under mixed traffic")
	for id: String in ["restaurant","motel"]:
		var delta: int = store.per_service[id].count - before[id].count
		print("Natural ",id," ",delta)
		expect(delta>0,id+" mixed traffic")
