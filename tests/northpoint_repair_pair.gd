extends "res://tests/northpoint_repair.gd"
## Separate paired fixture for the camera chosen at two-bay capacity.
func frame_bay(id: String, _close := false) -> void:
	var garage := id=="workshop"
	var point := Vector3(8.43,1.31,-14.53) if garage else Vector3(-31.66,1.89,-7.41)
	var offset := Vector3(-11,27,25) if garage else Vector3(-13,19,25)
	var width := 10.96 if garage else 10.16
	game.aim_camera(point-Basis.looking_at(-offset).y*width*.217,offset,width)

func first_customer(_tier: int, _preview: bool) -> void:
	prepare()
	for site: String in ["workshop","tires"]:
		game.select_site(site)
		store.unlock(site)
		store.buy_levels(site,16 if site=="workshop" else 20)
		frame_bay(site)
		var primary := admit_car(site,"sprint")
		var other := admit_car(site,"pine")
		step(4)
		traffic.start_manual(site)
		step(.70)
		traffic.start_manual(site)
		until_work(primary,.728)
		expect(primary.phase==Phase.WORKING and other.phase==Phase.WORKING,"overlap")
		await shot(site+"-double")
		game.frame_camera()
		await shot(site+"-double-player")
		step(26)
	var file := FileAccess.open(captures.path_join("views.json"),FileAccess.WRITE)
	file.store_line(JSON.stringify(views,"  "))
