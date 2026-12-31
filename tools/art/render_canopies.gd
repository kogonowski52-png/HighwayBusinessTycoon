extends SceneTree
## One-shot renders of the actual upgrade modules for the directory and preview.
const Station = preload("res://scripts/buildings/building_manager.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Finish = preload("res://scripts/art/north_finish.gd")
const Studio = preload("res://scripts/ui/expedition_preview.gd")

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	var view := Studio.viewport(Vector2i(460, 310))
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	root.add_child(view)
	var lens := Camera3D.new()
	view.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.keep_aspect = Camera3D.KEEP_WIDTH
	lens.current = true
	for index in 6:
		var props := Node3D.new()
		view.add_child(props)
		var stage := mini(index, 4)
		var roof := Art.place(props, "architecture", Station.SHELTERS[stage])
		Finish.enamel(roof)
		if stage > 0:
			Station.mount_lights(roof, stage + 1)
		var offset := 2.75 if stage >= 3 else .4
		var pump := "pump_vintage" if index == 0 else "pump_north"
		Finish.enamel(Art.place(props, "architecture", pump, Vector3(offset, 0, .5 if stage < 3 else 0)))
		if index == 5:
			Finish.enamel(Art.place(props, "architecture", "pump_north", Vector3(-2.97, 0, 0)))
		var at := Vector3(0, 2.1 + .11 * stage, 0)
		lens.size = maxf(8.5, 6.1 + stage * 1.65)
		lens.position = at + Vector3(5, 5, 17)
		lens.look_at(at)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		var image := view.get_texture().get_image()
		var file := "res://assets/ui/business/wing_%d.png" % (index+1)
		if not image.get_used_rect().has_area() or image.save_png(file) != OK:
			quit(1)
			return
		props.free()
	quit()
