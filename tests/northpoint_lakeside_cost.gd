extends "res://tests/northpoint_shift_profile.gd"
## Keep the scene resident and suppress only the draws of one group at a time.
func sample(id: String) -> void:
	if id != "market":
		return
	var facade: MeshInstance3D = game.station.market.find_child("Storefront", true, false)
	var planting: Node3D = game.landscape.grove
	await super.sample("market")
	facade.hide()
	await super.sample("without_facade")
	facade.show()
	planting.hide()
	await super.sample("without_grove")
	planting.show()
