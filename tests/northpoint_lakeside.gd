extends "res://tests/northpoint_shift_profile.gd"
## Reuse the purchase and the exact comparison camera. No benchmark from this run.

func take(id: String) -> void:
	game.frame_camera()
	await still(id)

func still(id: String) -> void:
	await settle()
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	print(id, " ", image.get_size(), " ", game.camera.size, " ",game.camera.position)
	expect(image.save_png(captures.path_join(id+".png")) == OK, id)

func sample(id: String) -> void:
	stats[id] = {"size":str(root.size), "tier":game.render_quality, "msaa":root.msaa_3d,
		"scale":root.scaling_3d_scale, "seed":game.seed_override, "camera":str(game.camera.transform),
		"width":game.camera.size}

func close_panel() -> void:
	await super.close_panel()
	if game.economy.level("market") == 0:
		return
	await still("purchase")
	expect(is_instance_valid(game.hud.notice), "purchase confirmation")
	await create_timer(3.2).timeout
	await still("settled")
	expect(not is_instance_valid(game.hud.notice), "confirmation has faded")
	var start: float = game.camera.size
	for i in 5:
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed = true
		wheel.position = root.get_visible_rect().get_center()
		root.push_input(wheel, true)
		await process_frame
	await create_timer(.8).timeout
	expect(game.camera.size > start*1.5, "manual zoom")
	await still("wide")

func first_customer(tier: int, preview: bool) -> void:
	expect(game.render_quality == tier and is_equal_approx(root.scaling_3d_scale, .88 if tier == 1 else 1.0), "render scale")
	expect(root.msaa_3d == (Viewport.MSAA_DISABLED if tier == 1 else Viewport.MSAA_2X), "MSAA")
	expect(not game.station.market_open and not game.station.market.find_child("Storefront",true,false), "shutters")
	await super.first_customer(tier,preview)
	var front: MeshInstance3D = game.station.market.find_child("Storefront",true,false)
	var display_found := false
	for i in front.mesh.get_surface_count():
		var mat := front.get_active_material(i) as ShaderMaterial
		if front.mesh.surface_get_material(i).resource_name == "Tint" and mat:
			display_found = mat.shader.resource_path.ends_with("/north_display.gdshader")
		print("GLB ",front.mesh.surface_get_material(i).resource_name, " -> ", mat.shader.resource_path if mat else "standard")
	if "--baseline" not in OS.get_cmdline_user_args():
		expect(display_found,"shop display has its own lit shader")
	game.set_look(game.lighting.Look.DAY)
	game.aim_camera(Vector3(-6.13,1.55,-2.16),Vector3(-2,8,28),9.35)
	await still("detail")
	game.aim_camera(JOINT,OFFSET,18.3)
	game.choose_weather("rain")
	step(.6)
	await still("rain")
	expect(game.weather.weather == "rain" and game.weather.effect.emitting,"rain enabled")
	game.choose_weather("clear")
	game.set_language("en")
	game.toggle_power()
	root.size = Vector2i(root.size.x,root.size.x*20/9)
	await settle()
	game.frame_camera()
	await still("tall")
	expect(not game.motion_enabled() and game.lighting.reduced and game.render_quality == 0,"reduced motion")
	game.economy.checkpoint()
	game.free()
	game = mount(AT)
	current_scene = game
	await settle()
	expect(game.station.market_open and game.station.market.find_child("Storefront",true,false) != null,"restored market")
	await still("resume")
	expect(game.economy.language == "en" and game.economy.low_power, "preferences persisted")
