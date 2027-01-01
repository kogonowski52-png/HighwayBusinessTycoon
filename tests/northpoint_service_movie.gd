extends "res://tests/northpoint_services.gd"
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

func first_customer(_tier: int, _preview: bool) -> void:
	setup_services()
	var park := "--parking" in OS.get_cmdline_user_args()
	var site := "parking" if park else "wash"
	store.credit("reputation", HbtAmount.from(14))
	store.touch()
	game.select_site(site)
	expect(store.unlock(site),"open "+site)
	frame_bay(site)
	var v := admit_car(site,"sprint" if park else "coast", false)
	if not v:
		return
	var bay := Routes.position_of(site, 0)
	for i in 560:
		if v.phase == Phase.APPROACH and v.location.distance_to(bay) < (9.6 if park else 12.5):
			break
		step(.05)
	expect(v.phase == Phase.APPROACH,"arrival")
	var file := FileAccess.open(captures.path_join("frames.csv"), FileAccess.WRITE)
	file.store_line("frame,t,phase,x,y,z,yaw,walked,progress,paid,customers,action")
	var at_frame := -1
	var triggered := false
	var exit := -1
	var previous := -1
	var sold: int = store.per_service[site].count
	for i in FPS * 23:
		var action := ""
		if v.phase == Phase.READY and at_frame < 0:
			at_frame = i
		if at_frame >= 0 and not triggered and i >= at_frame + (39 if park else 16):
			action = "serve"
			touch_serve()
			triggered = true
		game.tick_game(1.0/FPS)
		frame_bay(site)
		await RenderingServer.frame_post_draw
		if v.phase != previous:
			print(i," ", site," ", Phase.keys()[v.phase]," ", v.client.model," ", v.client.paint," ", v.location)
			previous = v.phase
		file.store_csv_line(PackedStringArray([str(i), str(i/float(FPS)), Phase.keys()[v.phase],
			str(v.location.x), str(v.location.y), str(v.location.z), str(v.yaw), str(v.walked),
			str(v.progress()), str(v.paid), str(store.per_service[site].count), action]))
		if v.phase == Phase.DEPART and v.location.distance_to(bay) >= (8.75 if park else 13.6):
			exit = i
			break
		await process_frame
	file.close()
	print("Frames from approach ", exit + 1," HUD at ", at_frame," paid ", v.paid)
	expect(traffic.consistent() and traffic.recovered == 0 and exit > 0,"exit without recovery")
	expect(triggered and v.worker == -1 and v.paid and store.per_service[site].count == sold + 1,"one manual payment")
