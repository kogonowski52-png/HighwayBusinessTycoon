extends "res://tests/northpoint_shift_profile.gd"
## Use the same game path and original sampler on both revisions.
var pictures := "--views" in OS.get_cmdline_user_args()
var pins := {}
var wide_focus: Vector3
var wide_width := 0.0

func take(id: String) -> void:
	if not pictures:
		await super.take(id)
		return
	game.frame_camera()
	await still(id)

func still(id: String) -> void:
	if not pictures:
		await super.still(id)
		return
	await settle()
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	expect(image.save_png(captures.path_join(id+".png")) == OK, id)
	var shown := {}
	for key: String in game.site_buttons.buttons:
		var b: Button = game.site_buttons.buttons[key]
		if b.is_visible_in_tree():
			shown[key] = {"rect":str(b.get_global_rect()),"state":game.site_buttons.states[key],"label":b.tooltip_text}
	pins[id] = {"shown":shown,"size":str(image.get_size()),"width":game.camera.size,"transform":str(game.camera.transform),
		"weather":game.weather.weather,"quality":game.render_quality, "scale":root.scaling_3d_scale,"seed":game.seed_override}
	print(id," ",game.camera.size," ",shown.keys())

func sample(id: String) -> void:
	var isolate := "--cost" in OS.get_cmdline_user_args()
	if not pictures and not isolate:
		await super.sample(id)
	if id != "market":
		return
	print("North ",game.economy.facilities.keys(), " states ",game.site_buttons.states)
	game.frame_camera()
	await create_timer(3.2).timeout
	if pictures:
		await still("close")
	for i in 5:
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed = true
		wheel.position = root.get_visible_rect().get_center()
		root.push_input(wheel,true)
		await process_frame
		if i == 2 and pictures:
			await create_timer(.8).timeout
			await still("middle")
	await create_timer(.8).timeout
	wide_focus = game.camera_rig.focus
	wide_width = game.camera.size
	expect(absf(wide_width-38.435) < .01, "five wheel steps")
	await still("wide")
	if pictures and "--canvas" in OS.get_cmdline_user_args():
		await canvas_counts()
	if not pictures:
		await super.sample("wide")
		if isolate:
			game.site_buttons.hide()
			await super.sample("no_pins")
			game.site_buttons.show()
			game.landscape.woods.hide()
			await super.sample("no_woods")
			game.landscape.woods.show()
	game.aim_camera(JOINT,OFFSET,18.3)

func first_customer(tier: int, preview: bool) -> void:
	await super.first_customer(tier,preview)
	if not pictures:
		return
	game.aim_camera(wide_focus,OFFSET,wide_width)
	await still("dark")
	game.set_look(game.lighting.Look.DAY)
	game.choose_weather("rain")
	step(.6)
	await still("rain")
	game.choose_weather("clear")
	game.set_language("en")
	root.size = Vector2i(root.size.x,root.size.x*20/9)
	await settle()
	game.aim_camera(wide_focus,OFFSET,wide_width)
	await still("tall")
	game.toggle_power()
	game.aim_camera(wide_focus,OFFSET,wide_width)
	await still("reduced")
	expect(game.render_quality == 0 and not game.motion_enabled(),"reduced motion")
	var file := FileAccess.open(captures.path_join("views.json"), FileAccess.WRITE)
	file.store_line(JSON.stringify(pins,"  "))

# Canvas batches are separate from the 3D counter collected by the profile.
func canvas_counts() -> void:
	for show_pins in [true,false,true]:
		game.site_buttons.visible = show_pins
		var calls: Array[int] = []
		for i in 5:
			await process_frame
			RenderingServer.force_draw(false)
			calls.append(root.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		print("Canvas ",show_pins," ",calls," ",game.camera.size," ",game.camera.position)
