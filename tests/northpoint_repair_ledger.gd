extends "res://tests/northpoint_services.gd"
## Run this exact file against both project roots. It only listens to existing
## signals and uses normal admissions, purchases, training and service clocks.
var stream: FileAccess
var events := {}
var tick := 0

func note(v: HbtVisit, event: String) -> void:
	if v.service not in ["workshop", "tires"]:
		return
	var history: Array = events.get(v.number, [])
	history.append(event)
	events[v.number] = history
	stream.store_csv_line(PackedStringArray([str(tick), str(store.clock), event, str(v.number),
		v.service, str(store.level(v.service)), str(v.bay), v.client.model, str(v.worker),
		str(v.duration), str(v.paid), v.invoice.decimal(), store.amount("cash").decimal(),
		store.registers[v.service].decimal(), str(store.per_service[v.service].count)]))

func step(seconds: float) -> void:
	for i in roundi(seconds / .05):
		tick += 1
		game.tick_game(.05)

func first_customer(_tier: int, _preview: bool) -> void:
	setup_services()
	expect(traffic.start_manual("fuel"), "starting customer")
	step(12)
	store.credit("cash", HbtAmount.from(500000000))
	store.credit("reputation", HbtAmount.from(70))
	store.touch()
	stream = FileAccess.open(captures.path_join("events.csv"), FileAccess.WRITE)
	stream.store_line("tick_50ms,clock,event,visit,site,level,bay,model,worker,duration,paid,invoice,wallet,till,served")
	traffic.started.connect(note.bind("start"))
	traffic.completed.connect(note.bind("paid"))
	traffic.removed.connect(note.bind("exit"))
	for id: String in ["parking", "wash"]:
		expect(store.unlock(id), id)
		store.buy_levels(id, 2)
	for id: String in ["workshop", "tires"]:
		expect(store.unlock(id), "open "+id)
		game.select_site(id)
		admit_car(id, "coast")
		expect(traffic.start_manual(id), "manual")
		step(28)
		store.buy_levels(id, 16 if id == "workshop" else 20)
		admit_car(id, "sprint")
		admit_car(id, "pine")
		step(4)
		expect(traffic.start_manual(id), "first")
		step(1.75 if id == "workshop" else 3.1)
		expect(traffic.start_manual(id), "second")
		expect(store.hire(id), "hire during work")
		step(28)
		# Both facilities reach the data-defined time floor by level 32.
		store.buy_levels(id, 32 - store.level(id))
		expect(store.level(id) == 32 and store.hire(id), "second employee")
		for worker in 2:
			for n in 10:
				expect(store.train(id, worker), "train")
		for car: String in ["loop", "coast"]:
			admit_car(id, car, false)
			step(10)
		step(22)
		expect(store.per_service[id].count == 5, "five customers "+id)
		print(id, " completed ", store.per_service[id].count, " staff seconds ", store.duration(id, 0))
	stream.close()
	expect(events.size() == 10, "ten tickets")
	for key in events:
		expect(events[key] == ["start","paid","exit"], "exactly once "+str(key))
	expect(traffic.consistent() and traffic.abandoned == 0 and traffic.recovered == 0, "no stalls")
	print("Recoveries ", traffic.recovered, " abandoned ", traffic.abandoned)
