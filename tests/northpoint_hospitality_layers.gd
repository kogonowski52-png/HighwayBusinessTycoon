extends "res://tests/northpoint_hospitality.gd"
## Isolate display costs only. Keep the same camera, visits, meshes,
## gameplay and renderer. These runs are deliberately outside the A/B pairs.
func sample_services(id: String) -> void:
	var facades: Array[Node3D] = []
	for model: Node in game.campus.get_children():
		if model.scene_file_path.get_file() in ["restaurant_north.glb","motel_north.glb"]:
			facades.append(model)
	expect(facades.size()==2,"two facades")
	var cast: Array[Node3D] = []
	for actor: Node3D in game.crew.get_children():
		if not actor.costume.is_empty():
			cast.append(actor)
	print("Layer probe ",id," facades ",facades.size()," cast ",cast.size())
	await super.sample_services(id+"-normal")
	for model in facades:
		model.hide()
	await super.sample_services(id+"-no-front")
	for model in facades:
		model.show()
	if not cast.is_empty():
		for actor in cast:
			actor.hide()
		await super.sample_services(id+"-no-cast")
		for actor in cast:
			actor.show()
