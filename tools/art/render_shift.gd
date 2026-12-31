extends SceneTree
## Illustrations from the same rig and storefront as the first shift.
const Station = preload("res://scripts/buildings/building_manager.gd")
const Art = preload("res://scripts/art/visual_library.gd")
const Studio = preload("res://scripts/ui/expedition_preview.gd")

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	var view := Studio.viewport(Vector2i(456, 456))
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	root.add_child(view)
	var lens := Camera3D.new()
	view.add_child(lens)
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.keep_aspect = Camera3D.KEEP_WIDTH
	lens.current = true
	for item: String in ["attendant", "market"]:
		if item != "market" and "--market" in OS.get_cmdline_user_args():
			continue
		var props := Node3D.new()
		view.add_child(props)
		if item == "market":
			var building := Art.place(props, "architecture", "market")
			Station.dress_market(building)
			lens.size = 9.75
			var focus := Vector3(0, 1.86, .4)
			lens.position = focus + Vector3(6, 6, 18)
			lens.look_at(focus)
		else:
			var actor := preload("res://scripts/customers/customer_manager.gd").new()
			actor.role = "attendant"
			actor.north_attendant = true
			props.add_child(actor)
			actor.pose_at("service", .51)
			lens.size = 2.03
			var focus := Vector3(-.055, 1.68, 0)
			lens.position = focus + Vector3(1.7, .8, 6)
			lens.look_at(focus)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		var image := view.get_texture().get_image()
		var file := "res://assets/ui/northpoint/%s.png" % item
		if not image.get_used_rect().has_area() or image.save_png(file) != OK:
			quit(1)
			return
		props.free()
	quit()
