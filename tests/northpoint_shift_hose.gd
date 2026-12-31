extends "res://tests/station_smoke.gd"
## Separate geometry fixture. No synthetic traffic is used in the movies.
func run() -> void:
	save_path = "/tmp/hbt-clearance-%d.cfg" % OS.get_process_id()
	game = mount(WALL)
	current_scene = game
	var dispatch: HbtDispatch = game.traffic.dispatch
	dispatch.spawning = false
	step(.1)
	game.serve_customer()
	step(3)
	game.invest()
	step(5)
	game.claim_milestone("first")
	game.claim_milestone("upgrade")
	game.hire_worker()
	step(10)
	check_models(game.crew.staff.fuel[0], dispatch)
	check_second_bay(dispatch)
	game.free()
	clean_save(save_path)
	root.get_node("RouteAudio").shut_down()
	result("Northpoint attendant hose")

func check_models(actor: Node3D, dispatch: HbtDispatch) -> void:
	for model in ["sprint", "trail", "regency", "meridian", "crest", "pine", "coast"]:
		var job := dispatch.try_admit("local","fuel", model)
		expect(job != null, model + " admitted")
		if not job:
			continue
		var samples := 0
		var inside := 0
		var gap := 0.0
		var moved := 0.0
		var clients: int = game.economy.customers
		for i in 420:
			var start := actor.position
			step(.05)
			moved = maxf(moved, actor.position.distance_to(start))
			if job.paid:
				break
			if job.phase != Phase.WORKING or not actor.prop.visible:
				continue
			actor.pose_at("fuel", job.progress() * 3.0)
			game.sync_guest_tool()
			var car: Node3D = game.traffic.vehicles[job.number]
			var tip: Node3D = actor.prop.get_child(0)
			gap = maxf(gap, car.to_global(car.north_socket).distance_to(tip.to_global(Vector3(.008,.041,.297))))
			samples += 1
			for piece: Node3D in game.effects.hose:
				for t in [-.5, 0.0, .5]:
					var point := piece.to_global(Vector3(0,t,0))
					var p := car.to_local(point)
					var q: Vector3 = game.station.pump.to_local(point)
					if absf(q.x) < .51 and absf(q.z) < .45:
						inside += 1
					if absf(p.x) < car.record.width*.5 and absf(p.z) < car.record.length*.5 and p.y > .21 and p.y < .95:
						inside += 1
		print(model," attached=",samples," max gap=",gap," inside=",inside," step=",moved)
		expect(samples > 15 and gap < .005, "nozzle on cap " + model)
		expect(inside == 0 and moved < .17, "hose clear and no jump " + model)
		expect(job.paid and game.economy.customers == clients+1 and dispatch.consistent(), "one payment " + model)
		step(6)

func check_second_bay(dispatch: HbtDispatch) -> void:
	var store: HbtEconomy = game.economy
	store.credit("cash", HbtAmount.from("1000000000"))
	expect(store.buy_levels("fuel", 13) == 13 and store.capacity("fuel") == 2, "second bay unlocked")
	expect(store.hire("fuel") and store.crew.fuel.size() == 2, "two employees")
	var wallet := store.amount("cash")
	var till := store.holding()
	var clients := store.customers
	var a := dispatch.try_admit("local", "fuel", "trail")
	for i in 200:
		if not dispatch.guards.has("entry_car"):
			break
		step(.05)
	var b := dispatch.try_admit("local", "fuel", "pine")
	if not a or not b:
		expect(false, "both clients admitted")
		return
	var seen := {}
	for i in 600:
		step(.05)
		for ticket: HbtVisit in [a,b]:
			if ticket.phase == Phase.WORKING and ticket.worker >= 0:
				var performer: Node3D = game.crew.performer(ticket)
				if performer.prop.visible:
					seen[ticket.bay] = ticket.worker
		if a.paid and b.paid:
			break
	expect(seen.has(0) and seen.has(1), "attendant at each occupied pump")
	expect(a.paid and b.paid and dispatch.consistent() and store.customers == clients+2, "two sales")
	expect(store.holding().compare(till.plus(a.invoice).plus(b.invoice)) == 0 and store.amount("cash").compare(wallet) == 0, "two receipts in till")
