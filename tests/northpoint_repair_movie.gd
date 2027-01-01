extends "res://tests/northpoint_repair.gd"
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
func follow(v: HbtVisit, garage: bool, bay: Vector3, time: float, left: float) -> void:
	var service := 0.0
	if v.phase==Phase.WORKING:
		service = clampf(1.0-v.timer/store.duration(v.service,v.worker),0,1)
	var close := smoothstep(.042,.366 if garage else .273,service)*(1-smoothstep(.796,.994,service))
	var face := Vector3(9.48,2.82,-15.35) if garage else Vector3(-31.78,2.27,-7.41)
	var pair := Vector3(9.62,1.32,-14.08) if garage else Vector3(-31.18,.88,-6.04)
	var offset := Vector3(-22,12.5,25) if garage else Vector3(-11,10,25)
	var car := v.location.lerp(bay, .3)+Vector3(0,.82,0)
	var height := Vector3(-11,42,18) if garage else Vector3(-3,24,25)
	var approach := smoothstep(.0,1.02,time)*(1-smoothstep(.0,1.25,left))
	var point := car.lerp(face,approach).lerp(pair,close)
	var aim := height.lerp(offset,approach).lerp(Vector3(-23,10,25) if garage else Vector3(-16,8,25),close)
	var width := lerpf(11.8,10.25 if garage else 9.84,approach)
	width = lerpf(width,4.52 if garage else 4.07,close)
	game.aim_camera(point-Basis.looking_at(-aim).y*width*.217,aim,width)

func first_customer(_tier: int, _preview: bool) -> void:
	prepare()
	var garage := "--workshop" in OS.get_cmdline_user_args()
	var site := "workshop" if garage else "tires"
	if not garage:
		store.unlock("workshop")
		store.buy_levels("workshop",2)
	game.select_site(site)
	expect(store.unlock(site),"open "+site)
	var v := admit_car(site,"coast" if garage else "sprint", false)
	if not v:
		return
	var bay := Routes.position_of(site, 0)
	for i in 560:
		if v.phase == Phase.APPROACH and v.location.distance_to(bay) < (9.6 if garage else 10.25):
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
		if at_frame >= 0 and not triggered and i >= at_frame + (32 if garage else 33):
			action = "serve"
			touch_serve()
			triggered = true
		game.tick_game(1.0/FPS)
		if v.phase==Phase.DEPART:
			left += 1.0/FPS
		follow(v,garage,bay,maxf(0,(i-at_frame)/float(FPS)) if at_frame>=0 else 0.0,left)
		game.update_scene(0.0)
		var gesture := -1
		if game.crew.repairs.has(v.number):
			var rig: Node = game.crew.repairs[v.number]
			gesture = 2 if (rig.passed.visible if garage else rig.off) else 1 if rig.height>0 else 0
			exchange = exchange or gesture==2
		await RenderingServer.frame_post_draw
		if v.phase != previous:
			print(i," ", site," ", Phase.keys()[v.phase]," ", v.client.model," ", v.client.paint," ", v.location)
			previous = v.phase
		file.store_csv_line(PackedStringArray([str(i), str(i/float(FPS)), Phase.keys()[v.phase],
			str(v.location.x), str(v.location.y), str(v.location.z), str(v.yaw), str(v.walked),
			str(v.progress()), str(v.paid), str(store.per_service[site].count), action,str(gesture),str(game.camera.size)]))
		if v.phase == Phase.DEPART and v.location.distance_to(bay) >= (12.0 if garage else 14.3):
			exit = i
			break
		await process_frame
	file.close()
	print("Frames from approach ", exit + 1," HUD at ", at_frame," paid ", v.paid)
	expect(traffic.consistent() and traffic.recovered == 0 and exit > 0,"exit without recovery")
	expect(exchange and triggered and v.worker == -1 and v.paid and store.per_service[site].count == sold + 1,"one manual payment")
