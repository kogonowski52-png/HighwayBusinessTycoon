extends "res://tests/premium_graphics_recording.gd"
## Replay the starter ticket from the real approach instead of opening on a parked car.
const Phase = HbtVisit.Phase
const Routes = preload("res://data/economy/routes.gd")

func run() -> void:
	root.content_scale_size = Vector2i(1080, 1920)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size = Vector2i(720, 1280)
	root.borderless = true
	root.position = Vector2i.ZERO
	path = "/tmp/hbt-first-customer-%d.cfg" % OS.get_process_id()
	var site := Station.instantiate()
	site.economy.storage.path = path
	site.seed_override = 68427
	site.wall_override = 1_789_000_000
	root.add_child(site)
	current_scene = site
	site.set_physics_process(false)
	site.economy.preferences.auto_day = false
	site.choose_weather("clear")
	site.set_quality(2)
	site.set_look(site.lighting.Look.DAY)
	site.frame_camera()
	var rig: Node = site.camera_rig
	var at_pump: Vector3 = rig.target
	var offset: Vector3 = rig.angle
	var width: float = rig.zoom
	var dispatch: HbtDispatch = site.traffic.dispatch
	dispatch.spawning = false
	var visit: HbtVisit = dispatch.visit_at("fuel", 0)
	dispatch.release_bay(visit)
	visit.bay = -1
	visit.location = Routes.entrance("car")
	dispatch.lanes.car.append(visit)
	dispatch.acquire(visit, ["entry_car"])
	dispatch.route(visit, Routes.entry("car", 0), Phase.ENTERING)
	var initial: String = site.economy.amount("cash").decimal()
	var sale := ""
	var linked := 0
	var worst_gap := 0.0
	var worst_penetration := 0
	var waiting := 0
	var paid := 0
	var served := 0
	var upgraded := false
	var manual := false
	# Movie Maker records 24 fps. Two physics samples per frame, no cuts.
	for frame in 520:
		if visit.phase == Phase.READY:
			waiting += 1
			if waiting == 27:
				print("Tankuj at ", frame, " cash ",initial," ",visit.location," ",visit.client.model)
				press(site.hud.serve)
				manual = visit.phase == Phase.WORKING and visit.worker == -1
		for tick in 2:
			site.tick_game(1.0 / 48)
		if waiting == 0:
			var focus := visit.location + Vector3(0, .35, -.42)
			var near := 1.0 - smoothstep(.8, 14.0, visit.location.x)
			site.aim_camera(focus.lerp(at_pump,near), Vector3(-8,18,26).lerp(offset,near),lerpf(16.0,width,near))
		if waiting == 1:
			site.aim_camera(at_pump, offset, width)
		if visit.phase == Phase.WORKING:
			served += 1
			var car: Node3D = site.traffic.vehicles[visit.number]
			var tip: MeshInstance3D = site.driver.prop.get_child(0)
			var port := car.to_global(Vector3(.35,.76,-1.469))
			if tip.is_visible_in_tree() and site.effects.hose[0].visible:
				linked += 1
			worst_gap = maxf(worst_gap, port.distance_to(tip.to_global(Vector3(.008,.041,.297))))
			for segment: MeshInstance3D in site.effects.hose:
				for t in [-.5, 0.0, .5]:
					var sample := segment.to_global(Vector3(0,t,0))
					var p := car.to_local(sample)
					var q: Vector3 = site.station.pump.to_local(sample)
					if (absf(p.x) < .68 and absf(p.z) < 1.53) or (absf(q.x) < .51 and absf(q.z) < .4):
						worst_penetration += 1
		if visit.paid:
			paid += 1
			if paid == 1:
				sale = site.economy.amount("cash").decimal()
				print("Paid ", frame, " cash ",site.economy.amount("cash").decimal())
			if paid == 31:
				press(site.hud.upgrade)
				upgraded = site.economy.level("fuel") == 2
				print("Upgrade ", frame, " cash ",site.economy.amount("cash").decimal())
		if paid >= 80 and dispatch.departed == 1:
			break
		await process_frame
	var passed: bool = rig.zoom > width and manual and linked == served and served > 0 and visit.paid and site.economy.customers == 1 and upgraded \
		and initial == "120" and sale == "155" and site.economy.amount("cash").decimal() == "0" \
		and site.station.canopy.scene_file_path.ends_with("canopy_rehab.glb") and dispatch.consistent() \
		and dispatch.departed == 1 and dispatch.recovered == 0 and worst_gap < .005 and worst_penetration == 0
	print("Arrival: ",passed,", served frames ",served,", max gap (m) ",worst_gap,
		", hose samples in body/pump ",worst_penetration,", departed ",dispatch.departed)
	root.get_node("RouteAudio").shut_down()
	site.free()
	finish(passed)
