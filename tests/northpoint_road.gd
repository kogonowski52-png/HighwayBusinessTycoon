extends "res://tests/northpoint_window.gd"
## Separate audit, outside the timed benchmark. Run with --customer.
func first_customer(_tier: int, _preview: bool) -> void:
	await take("start")
	if "--cars" in OS.get_cmdline_user_args():
		await service_fleet()
		return
	await detail("droga-auto", Vector3(1.7, .5, 5.3), Vector3(-9, 17, 26), 16.0)
	game.frame_camera()
	click(game.hud.serve)
	step(.85)
	expect(game.effects.hose[0].visible, "connected hose")
	await take("fuel")
	for branch: Node in [game.station, game.effects, game.traffic]:
		report_materials(branch)
	# Keep the normal traffic, trees and route. Show the closest lane as well as the pump.
	await detail("droga", Vector3(1.7, .5, 5.3), Vector3(-9, 17, 26), 16.0)
	step(1.50)
	await detail("droga-2", Vector3(1.7, .5, 5.3), Vector3(-9, 17, 26), 16.0)

# Count active resource IDs in visible nodes, including objects outside the frustum.
# This describes material sharing, not the number of GPU calls.
func report_materials(branch: Node) -> void:
	var materials := {}
	var renderers := 0
	var surfaces := 0
	for part: GeometryInstance3D in branch.find_children("*", "GeometryInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		if part is MeshInstance3D and part.mesh:
			renderers += 1
			for i in part.mesh.get_surface_count():
				surfaces += 1
				var active: Material = part.get_active_material(i)
				if active:
					materials[active.get_instance_id()] = true
		elif part is MultiMeshInstance3D and part.multimesh and part.multimesh.mesh:
			renderers += 1
			for i in part.multimesh.mesh.get_surface_count():
				surfaces += 1
				var active: Material = part.material_override
				if not active:
					active = part.multimesh.mesh.surface_get_material(i)
				if active:
					materials[active.get_instance_id()] = true
	print(branch.get_script().resource_path, " visible meshes ", renderers, " surfaces ", surfaces, " materials ", materials.size())

# Synthetic admissions only in the fleet inspection. Never used by northpoint_start.
func service_fleet() -> void:
	var dispatch: HbtDispatch = game.traffic.dispatch
	dispatch.spawning = false
	click(game.hud.serve)
	step(3)
	click(game.hud.upgrade)
	step(5)
	# The shared harness advances .30 s, so the first natural arrival may already be queued.
	if dispatch.first_at("fuel", HbtVisit.Phase.READY):
		click(game.hud.serve)
		step(7)
	for id in ["pine", "coast", "trail", "regency", "meridian", "crest"]:
		var ticket := dispatch.try_admit("local", "fuel", id)
		if ticket == null:
			expect(false, "admit " + id)
			continue
		for i in 200:
			if ticket.phase == HbtVisit.Phase.READY:
				break
			step(.05)
		expect(ticket.phase == HbtVisit.Phase.READY, "arrival " + id)
		if ticket.phase != HbtVisit.Phase.READY:
			continue
		click(game.hud.serve)
		step(.85)
		# Allow the preceding payout to fade even at high rendering rates.
		await create_timer(1.25).timeout
		await take(id)
		var car: Node3D = game.traffic.vehicles[ticket.number]
		var tip: MeshInstance3D = game.driver.prop.get_child(0)
		var gap := tip.to_global(Vector3(.008,.041,.297)).distance_to(car.to_global(car.north_socket))
		print(id, " gap (m) ", gap)
		expect(ticket.phase == HbtVisit.Phase.WORKING and gap < .005, "nozzle " + id)
		step(7)
		expect(ticket.paid and dispatch.consistent(), "clear bay " + id)
