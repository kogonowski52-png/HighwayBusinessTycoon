extends "res://tests/run_checks.gd"
## Capture a synthetic beta.2 save once, then read a copy in either build.
const Atlas = preload("res://data/world/atlas.gd")
const Policy = preload("res://data/monetization/config.gd")
const AT := Policy.SEASON_EPOCH + 43200
var fixture_dir := ""
var profile := ""
var state_file := ""

func _initialize() -> void:
	for option in OS.get_cmdline_user_args():
		if option.begins_with("--fixture-dir="):
			fixture_dir = option.trim_prefix("--fixture-dir=")
	if not fixture_dir.is_absolute_path() or fixture_dir.begins_with("res://") or fixture_dir.begins_with("user://"):
		printerr("Provide an absolute --fixture-dir outside the project.")
		quit(2)
		return
	profile = fixture_dir.path_join("profile.cfg")
	state_file = fixture_dir.path_join("state.json")
	run.call_deferred()

func open_campaign(path: String) -> HbtCampaign:
	var world := HbtCampaign.new(HbtEconomy.new())
	world.storage.path = path
	world.restore(AT)
	return world

func snapshot(world: HbtCampaign) -> String:
	var states := {}
	for id in world.districts:
		states[id] = world.districts[id].snapshot()
	return JSON.stringify({"districts":states, "active":world.active, "freight":world.freight.snapshot(),
		"premium":world.premium.snapshot(), "boost":world.boost.snapshot(), "ledger":world.ledger.snapshot()})

func run() -> void:
	if "--baseline" in OS.get_cmdline_user_args():
		if DirAccess.dir_exists_absolute(fixture_dir) or ProjectSettings.get_setting("application/config/version") != "1.0.0-beta.2":
			quit(2)
			return
		if DirAccess.make_dir_recursive_absolute(fixture_dir) != OK:
			quit(2)
			return
		var base := open_campaign(profile)
		for id: String in Atlas.DESTINATIONS:
			if id != "north":
				expect(base.travel(id) == OK, "open " + id)
			var site := base.current()
			site.credit("cash", HbtAmount.from("100000000075000"))
			site.credit("reputation", HbtAmount.from(180))
			site.credit("diamond", HbtAmount.from(25))
			site.buy_levels("fuel", 24)
			for service: String in site.facilities:
				if service != "fuel" and site.unlock(service):
					site.buy_levels(service, 20)
			site.hire("fuel")
			site.train("fuel", 0)
		expect(base.freight.buy(base, "van") and base.freight.hire(base) and base.freight.assign(base, "1", "2"), "active fleet")
		base.current().preferences.quality = 1
		base.premium.remember("gift", AT)
		base.premium.progress(Policy.SEASONS[0].sku).xp = 70
		base.boost.extend_confirmed(AT)
		expect(base.checkpoint() == OK, "save beta.2")
		var file := FileAccess.open(state_file, FileAccess.WRITE)
		file.store_string(snapshot(open_campaign(profile)))
		file.close()
	if not FileAccess.file_exists(profile) or not FileAccess.file_exists(state_file):
		printerr("Missing the save and snapshot from the original build.")
		quit(2)
		return
	var path := "user://redesign-%d.cfg" % OS.get_process_id()
	var error := DirAccess.copy_absolute(profile, ProjectSettings.globalize_path(path))
	expect(error == OK, "copy the existing save")
	if error == OK:
		var expected := FileAccess.get_file_as_string(state_file)
		var world := open_campaign(path)
		expect(world.districts.size() == 12, "12 regions")
		expect(snapshot(world) == expected, "load unchanged")
		expect(world.checkpoint() == OK, "write")
		expect(snapshot(open_campaign(path)) == expected, "reload unchanged")
		clean_save(path)
	result("Beta.2 save compatibility")
