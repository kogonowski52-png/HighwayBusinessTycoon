extends "res://tests/northpoint_shift.gd"
## Play through the original shift, then use two fingers and tap the buildings.
## No admissions, camera targets, traffic seeds or timing overrides.
var purchase := 0
var staff_seen := false
var guest_seen := false
var gap := 183.0
var initial_zoom := 0.0

func finger(index: int, point: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = down
	root.push_input(event,true)

func pinch(begin: bool, direction: int) -> void:
	var center := root.get_visible_rect().get_center()
	if begin:
		for i in 2:
			finger(i,center + Vector2((2*i-1)*gap,0),true)
		return
	gap += direction * 7
	for i in 2:
		var drag := InputEventScreenDrag.new()
		drag.index = i
		drag.position = center + Vector2((2*i-1)*gap,0)
		drag.relative = Vector2((2*i-1)*direction*7,0)
		root.push_input(drag,true)
	if gap <= 92 or gap >= 183:
		for i in 2:
			finger(i,center+Vector2((2*i-1)*gap,0),false)
		next = frame+21
		stage += 1

func choose(id: String) -> void:
	var location: Vector3 = game.station.market.position if id == "market" else game.station.pump.position
	var at: Vector2 = game.camera.unproject_position(location+Vector3.UP)
	finger(0,at,true)
	finger(0,at,false)
	action = id
	print(frame," tap ",id," ",at)
	next = frame+24
	stage += 1

func play_shift() -> void:
	if stage < 16:
		super.play_shift()
		if stage == 16:
			stage = 17
			purchase = frame
			next = frame + 4*FPS
		return
	match stage:
		17:
			initial_zoom = game.camera.size
			pinch(true,-1)
			stage += 1
		18: pinch(false,-1)
		19:
			print(frame," wide ",game.camera.size)
			if game.camera.size < initial_zoom*1.7:
				stage = -1
				return
			pinch(true,1)
			stage += 1
		20: pinch(false,1)
		21:
			if staff_seen and guest_seen:
				print(frame, " returned ",game.camera.size)
				if absf(game.camera.size-initial_zoom) > .3:
					stage = -1
					return
				stage += 1
				next = frame+21
		22: choose("market")
		23,25:
			var id := "market" if stage == 23 else "fuel"
			if game.selected != id or not game.operations.modal_open():
				print("Missed ",id)
				stage = -1
				return
			tap(game.operations.back,"back-"+id,22)
		24: choose("fuel")
		26:
			stage = 16
			next = frame+4

func record() -> void:
	super.record()
	if stage < 17:
		return
	if frame == purchase+17:
		snap("purchase")
	if frame == purchase+58:
		snap("settled")
	if stage == 19 and next-frame == 3:
		snap("panorama")
	if stage in [23,25] and next-frame == 7:
		snap("market" if stage == 23 else "fuel")
	if stage == 21:
		snap("return")
	if stage != 21 and not (stage == 17 and frame > purchase+23):
		return
	var shop: HbtVisit = game.traffic.dispatch.visit_at("market",0)
	if shop and shop.phase == HbtVisit.Phase.READY and game.crew.visitors.has(shop.number) and not guest_seen:
		guest_seen = true
		print(frame," shopper ",game.crew.visitors[shop.number].position)
		snap("shopper")
	var job: HbtVisit = game.traffic.dispatch.visit_at("fuel",0)
	if job and job.phase == HbtVisit.Phase.WORKING and job.worker >= 0 and job.progress() > .36 and not staff_seen:
		staff_seen = true
		print(frame," worker ",game.crew.performer(job).position)
		snap("worker")
