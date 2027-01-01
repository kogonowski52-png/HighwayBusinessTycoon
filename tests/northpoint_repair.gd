extends "res://tests/northpoint_services.gd"
## Same scenario on 17 and 18. Dispatch alone sets time, reservations and payment.
var moving := "--motion" in OS.get_cmdline_user_args()
var ledger: Array = []

func prepare() -> void:
	setup_services()
	store.credit("cash", HbtAmount.from(500000000))
	store.credit("reputation", HbtAmount.from(70))
	store.touch()
	for id: String in ["parking","wash"]:
		expect(store.unlock(id),id)
		store.buy_levels(id,2)

func frame_bay(id: String, close := false) -> void:
	var garage := id == "workshop"
	var offset := Vector3(-22,12.5,25) if garage else Vector3(-11,10,25)
	var width := 10.25 if garage else 9.84
	var point := Vector3(9.48,2.82,-15.35) if garage else Vector3(-31.78,2.27,-7.41)
	if id == "motel":
		offset = Vector3(1.6,12.25,25)
		point = Vector3(-7.66,2.15,-15.55)
		width = 11.6
	elif close:
		point = Vector3(9.62,1.32,-14.08) if garage else Vector3(-31.18,.88,-6.04)
		offset = Vector3(-23,10,25) if garage else Vector3(-16,8,25)
		width = 4.2 if garage else 3.84
	game.aim_camera(point - Basis.looking_at(-offset).y * width * .217,offset,width)

func shot(id: String, benchmark := false) -> void:
	if "--detail" in OS.get_cmdline_user_args() and id not in [
			"workshop-service","tires-service","workshop-full","tires-full","workshop-close","tires-close","workshop-player","tires-player","tires-hub-close","wide"]:
		return
	if not record_views and not benchmark:
		return
	await settle()
	if id.ends_with("-player"):
		var rig: Node = game.camera_rig
		game.aim_camera(rig.target, rig.angle, rig.zoom)
	elif id != "wide":
		frame_bay(game.selected, id.ends_with("-close"))
	# Flush the immediate camera change before sampling the viewport.
	game.update_scene(0.0)
	await process_frame
	await process_frame
	var active := []
	for v: HbtVisit in traffic.live.values():
		if v.service in ["workshop","tires","motel"]:
			active.append([v.service, v.bay, v.number, v.client.model, v.client.paint, v.phase, v.progress(), str(v.location), v.walked, v.paid,v.yaw,v.duration,v.timer])
	views[id] = {"camera":str(game.camera.transform),"size":str(root.size),"width":game.camera.size,
		"clock":store.clock,"quality":game.render_quality,"scale":root.scaling_3d_scale,"seed":game.seed_override,
		"weather":game.weather.weather,"light":game.lighting.current,"lang":store.language,
		"cash":store.amount("cash").decimal(),"levels":store.levels.duplicate(),"active":active}
	print(id," ", active)
	if record_views:
		RenderingServer.force_draw(false)
		expect(root.get_texture().get_image().save_png(captures.path_join(id+".png")) == OK, id)
	else:
		await sample_run(id)


func sample_run(id: String) -> void:
	if "--wide-only" in OS.get_cmdline_user_args() and id != "wide":
		return
	if not moving:
		await sample_services(id)
		return
	var samples: Array[float] = []
	var calls: Array[int] = []
	var last := Time.get_ticks_usec()
	for i in 50:
		game.tick_game(1.0/24)
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		if i >= 10:
			samples.append((now-last)*.001)
			calls.append(root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		last = now
	stats[id] = {"samples_ms":samples.duplicate(),"samples_draws":calls.duplicate(),
		"mib":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0}
	samples.sort()
	calls.sort()
	stats[id].p95_ms = samples[37]
	stats[id].draws = calls[20]
	print(id," moving p95 ",samples[37]," draws ",calls[20])

func until_work(v: HbtVisit, fraction: float) -> void:
	while v.phase == Phase.WORKING and v.timer > store.duration(v.service,-1) * (1.0-fraction):
		step(.05)

func record(v: HbtVisit) -> void:
	ledger.append([v.number,v.service,v.bay,v.client.model,v.phase,v.paid,v.duration,store.clock,
		v.invoice.decimal(),store.amount("cash").decimal()])

func first_customer(_tier: int, _preview: bool) -> void:
	prepare()
	for site: String in ["workshop","tires"]:
		game.select_site(site)
		frame_bay(site)
		await shot(site+"-locked")
		expect(store.unlock(site),"purchase "+site)
		if record_views:
			var v := admit_car(site,"coast" if site == "workshop" else "sprint",false)
			for i in 520:
				step(.05)
				if v.phase == Phase.APPROACH and v.location.distance_to(Routes.position_of(site,0)) < 3.5:
					break
			await shot(site+"-arrival")
			for i in 200:
				step(.05)
				if v.phase == Phase.READY:
					break
			step(.3)
			await shot(site+"-ready")
			expect(traffic.start_manual(site),"manual "+site)
			record(v)
			until_work(v,.19)
			await shot(site+"-start")
			until_work(v,.708 if site=="workshop" else .346)
			await shot(site+"-service")
			await shot(site+"-close")
			game.frame_camera()
			await shot(site+"-player")
			game.set_look(game.lighting.Look.EVENING)
			await shot(site+"-evening")
			game.set_look(game.lighting.Look.NIGHT)
			await shot(site+"-night")
			game.set_look(game.lighting.Look.DAY)
			game.choose_weather("rain")
			await shot(site+"-rain")
			game.choose_weather("clear")
			if site=="tires":
				until_work(v,.538)
				await shot(site+"-hub-close")
				until_work(v,.77)
				await shot(site+"-tighten")
			until_work(v,.945)
			await shot(site+"-lower")
			for i in 200:
				step(.05)
				if v.phase==Phase.DEPART:
					break
			step(.23)
			record(v)
			await shot(site+"-reverse")
			step(13)
			expect(v.paid and traffic.visit_at(site,0)==null,site+" cleared")
		if site=="workshop":
			store.buy_levels(site,2)
	expect(store.unlock("motel"),"motel")
	for site: String in ["workshop","tires","motel"]:
		game.select_site(site)
		var level: int = store.facilities[site].capacity_levels.back()
		store.buy_levels(site,level-store.level(site))
		expect(store.level(site)==level,site+" capacity")
		frame_bay(site)
		var cars: Array[HbtVisit] = []
		for index in store.capacity(site):
			cars.append(admit_car(site,["sprint","pine","loop"][index]))
		step(4.0)
		for v in cars:
			expect(traffic.start_manual(site),"manual "+site)
			record(v)
			step(.5)
		until_work(cars[0],.42 if moving else .56)
		await shot(site+"-full",true)
		if site!="motel":
			for i in 180:
				step(.05)
				if cars[0].paid:
					break
			for v in cars:
				record(v)
			await shot(site+"-split")
			step(18)
			expect(traffic.consistent() and cars[1].paid,"cleared pair")
	game.aim_camera(Vector3(-10,0,-6.5),Vector3(-2,33,32),53)
	await shot("wide",true)
	if record_views:
		game.set_language("en")
		root.size = Vector2i(540,1200)
		game.toggle_power()
		for site: String in ["workshop","tires"]:
			game.select_site(site)
			var reduced := admit_car(site,"sprint")
			traffic.start_manual(site)
			until_work(reduced,.71 if site=="workshop" else .54)
			await shot(site+"-reduced")
			step(16)
		expect(not game.motion_enabled(),"reduced")
	for key in ["views","benchmark","ledger"]:
		var file := FileAccess.open(captures.path_join(key+".json"),FileAccess.WRITE)
		file.store_line(JSON.stringify(ledger if key=="ledger" else views if key=="views" else stats,"  "))
