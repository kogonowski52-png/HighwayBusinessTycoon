extends "res://tests/northpoint_hospitality.gd"
## Movie Maker. One gameplay tick for every recorded frame. Skip the highway
## lead-in only, before the vehicle reaches the filmed forecourt.
const FPS := 24

func touch_serve() -> void:
	var button: Button = game.hud.serve
	expect(button.is_visible_in_tree() and not button.disabled, "HUD Serve enabled")
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = button.get_global_rect().get_center()
		event.pressed = pressed
		root.push_input(event, true)

# The camera tracks the arrival and then eases in to inspect the hands.
# All transforms are continuous across payment, reversal and departure.
func follow(v: HbtVisit, diner: bool, bay: Vector3, time: float, left: float) -> void:
	var service := 0.0
	if v.phase==Phase.WORKING:
		service = clampf(1.0-v.timer/store.duration(v.service,v.worker),0,1)
	var close := smoothstep(.057,.438,service)*(1-smoothstep(.798,1,service))
	var walk := smoothstep(.0,.97,v.walked/v.foot_length) if v.foot_length > 0 else 0.0
	var face := Vector3(-16.38,2.1,-7.41) if diner else Vector3(-7.66,2.15,-15.55)
	var pair := Vector3(-17.79,1.176,-5.84) if diner else Vector3(-10.204,1.225,-14.53)
	var offset := Vector3(-4.6,8.75,25) if diner else Vector3(1.6,12.25,25)
	var car := v.location.lerp(bay, .37)+Vector3(0,.728,0)
	var height := Vector3(-3.1,32,25) if diner else Vector3(-1.54,44,7.6)
	var stop := smoothstep(.0,1.55,time)*(1-smoothstep(.0,1.3,left))
	var approach := maxf(walk,stop*(.331 if diner else .165))
	var point := car.lerp(face,approach).lerp(pair,close)
	var aim := height.lerp(offset,approach).lerp(Vector3(-2.44,8.86,25) if diner else Vector3(1.82,11.86,25),close)
	var width := lerpf(10.73,8.95 if diner else 11.6,approach)
	width = lerpf(width,3.98,close)
	game.aim_camera(point-Basis.looking_at(-aim).y*width*.217,aim,width)

func first_customer(_tier: int, _preview: bool) -> void:
	prepare_counters()
	var diner := "--restaurant" in OS.get_cmdline_user_args()
	var site := "restaurant" if diner else "motel"
	game.select_site(site)
	expect(store.unlock(site),"open "+site)
	if not diner:
		game.set_look(game.lighting.Look.EVENING)
	var v := admit_car(site,"sprint" if diner else "coast", false)
	if not v:
		return
	var bay := Routes.position_of(site, 0)
	for i in 560:
		if v.phase == Phase.APPROACH and v.location.distance_to(bay) < (9.6 if diner else 10.25):
			break
		step(.05)
	expect(v.phase == Phase.APPROACH,"arrival")
	var file := FileAccess.open(captures.path_join("frames.csv"), FileAccess.WRITE)
	file.store_line("frame,t,phase,x,y,z,yaw,walked,progress,paid,customers,action,gesture,width")
	var at_frame := -1
	var triggered := false
	var exit := -1
	var previous := -1
	var sold: int = store.per_service[site].count
	var left := 0.0
	var exchange := false
	for i in FPS * 32:
		var action := ""
		if v.phase == Phase.READY and at_frame < 0:
			at_frame = i
		if at_frame >= 0 and not triggered and i >= at_frame + (23 if diner else 24):
			action = "serve"
			touch_serve()
			triggered = true
		game.tick_game(1.0/FPS)
		if v.phase==Phase.DEPART:
			left += 1.0/FPS
		follow(v,diner,bay,maxf(0,(i-at_frame)/float(FPS)) if at_frame>=0 else 0.0,left)
		game.update_scene(0.0)
		var gesture := -1
		if game.crew.exchanges.has(v.number):
			gesture = game.crew.exchanges[v.number].stage
			exchange = exchange or gesture==2
		await RenderingServer.frame_post_draw
		if v.phase != previous:
			print(i," ", site," ", Phase.keys()[v.phase]," ", v.client.model," ", v.client.paint," ", v.location)
			previous = v.phase
		file.store_csv_line(PackedStringArray([str(i), str(i/float(FPS)), Phase.keys()[v.phase],
			str(v.location.x), str(v.location.y), str(v.location.z), str(v.yaw), str(v.walked),
			str(v.progress()), str(v.paid), str(store.per_service[site].count), action,str(gesture),str(game.camera.size)]))
		if v.phase == Phase.DEPART and v.location.distance_to(bay) >= (12.0 if diner else 14.3):
			exit = i
			break
		await process_frame
	file.close()
	print("Frames from approach ", exit + 1," HUD at ", at_frame," paid ", v.paid)
	expect(traffic.consistent() and traffic.recovered == 0 and exit > 0,"exit without recovery")
	expect(exchange and triggered and v.worker == -1 and v.paid and store.per_service[site].count == sold + 1,"one manual payment")
