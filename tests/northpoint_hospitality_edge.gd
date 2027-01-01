extends "res://tests/northpoint_hospitality.gd"
## Separate lower-bound pose probe and real shared driveway exercise.
const Counter = preload("res://scripts/art/counter_visit.gd")
const Actor = preload("res://scripts/customers/customer_manager.gd")

func first_customer(_tier: int, _preview: bool) -> void:
	prepare_counters()
	for site: String in ["restaurant","motel"]:
		expect(store.unlock(site),"purchase "+site)
		var bounds: AABB = game.site_buttons.venue_bounds(site)
		expect(bounds.has_point(Counter.post(site,0)+Vector3.UP),"selection volume "+site)
		var guest: Actor = game.crew.person("customer",Vector3.ZERO,false,false,site)
		var host: Actor = game.crew.person(store.facilities[site].role,Vector3.ZERO,false,false,site)
		# Synthetic ticket, never inserted into Dispatch. Validate the absolute
		# time floor in Economy.duration even when normal training is slower.
		var v := HbtVisit.new()
		v.bay = 0
		v.service = site
		v.set_footpath(Routes.guest_path(site,0))
		v.phase = Phase.WORKING
		var view := Counter.new()
		view.seconds = .65
		v.timer = .41
		view.update(v,guest,host,.05,false,false)
		expect(not view.item,"no early gesture")
		v.walked = v.foot_length
		var previous := 0
		var exchanges := 0
		for i in 14:
			v.timer = .65-i*.05
			view.update(v,guest,host,.05,false,false)
			if view.stage==2 and previous!=2:
				exchanges += 1
			previous = view.stage
		expect(exchanges==1 and view.item!=null,"single handoff at .65 s")
		view.clear()
		guest.queue_free()
		host.queue_free()
		print("Pose-only floor ",site," 650 ms, exchanges ",exchanges)
	expect(store.unlock("wash"),"wash prerequisite")
	store.buy_levels("wash",1)
	expect(store.unlock("workshop"),"workshop open")
	var a := admit_car("motel","sprint",false)
	for i in 200:
		if not traffic.guards.has("entry_car"):
			break
		step(.05)
	var b := admit_car("workshop","loop",false)
	if not a or not b:
		return
	var consistent := true
	var owners := {}
	var departures := {}
	for i in 1200:
		step(.05)
		for v: HbtVisit in [a,b]:
			if v.phase==Phase.READY:
				traffic.start_manual(v.service)
			if "back" in v.spaces:
				consistent = consistent and traffic.guards.get("back")==v.number
				owners[v.number] = true
				if v.phase==Phase.DEPART:
					departures[v.number] = true
		consistent = consistent and traffic.consistent()
		if not traffic.live.has(a.number) and not traffic.live.has(b.number):
			break
	print("Driveway ",owners," exits ",departures," recovered ",traffic.recovered)
	expect(a.paid and b.paid and traffic.recovered==0,"served both")
	expect(owners.size()==2 and departures.size()==2 and consistent and not traffic.guards.has("back"),"shared sector")
	expect(store.per_service.motel.count==1 and store.per_service.workshop.count==1,"one receipt each")
