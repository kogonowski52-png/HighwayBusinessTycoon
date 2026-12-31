extends "res://tests/northpoint_window.gd"
## Deterministic profiling only. Natural gameplay is recorded by northpoint_shift.gd.
const JOINT := Vector3(-2.3,1.28,-1.1)
const OFFSET := Vector3(-3.2,15,28)
var stats := {}

func first_customer(_tier: int, _preview: bool) -> void:
	var menu: CanvasLayer = game.operations
	var store: HbtEconomy = game.economy
	await take("start")
	await sample("start")
	click(game.hud.serve)
	step(3)
	click(game.hud.upgrade)
	step(1)
	await settle()
	click(game.hud.pages.goals)
	await settle()
	await press("first")
	await press("upgrade")
	await close_panel()
	click(game.hud.pages.team)
	await settle()
	await press("hire")
	await close_panel()
	expect(store.crew.fuel.size() == 1, "hired from the actual offer")
	for i in 550:
		step(.05)
		var visit: HbtVisit = game.traffic.dispatch.visit_at("fuel",0)
		if visit and visit.worker >= 0 and visit.phase == HbtVisit.Phase.WORKING and visit.progress() >= .5:
			break
	var job: HbtVisit = game.traffic.dispatch.visit_at("fuel",0)
	expect(job != null and job.worker >= 0 and job.phase == HbtVisit.Phase.WORKING,"automatic service")
	if not job:
		return
	print("worker ",job.client.model," ",job.progress())
	game.aim_camera(Vector3(2.1,1.75,1.91) - Basis.looking_at(Vector3(13.8,-10.1,-25)).y * (411.0*.5*7.97/1080.0), Vector3(-13.8,10.1,25),7.97)
	await still("worker")
	await sample("worker")
	for i in 70:
		step(.5)
		if store.construction_quote("market").ready:
			break
		if not store.holding().empty():
			await settle()
			click(game.hud.income)
			await settle()
	expect(store.construction_quote("market").ready, "earned the market")
	game.aim_camera(JOINT,OFFSET,18.3)
	await still("closed")
	var before: Transform3D = game.camera.global_transform
	click(game.hud.pages.sites)
	await settle()
	await press("first_business")
	await close_panel()
	expect(store.level("market")==1,"shop opened")
	game.aim_camera(JOINT,OFFSET,18.3)
	await still("market")
	expect(before.is_equal_approx(game.camera.global_transform) and is_equal_approx(game.camera.size,18.3),"matched position and width")
	await sample("market")
	game.set_look(game.lighting.Look.NIGHT)
	await still("night")
	var file := FileAccess.open(captures.path_join("benchmark.json"),FileAccess.WRITE)
	file.store_line(JSON.stringify(stats, "  "))

func press(id: String) -> void:
	var target: Button = game.operations.tutorial_targets.get(id)
	expect(is_instance_valid(target) and not target.disabled, id)
	if not is_instance_valid(target):
		return
	game.operations.scroll.ensure_control_visible(target)
	await process_frame
	click(target)
	await settle()

func close_panel() -> void:
	if game.operations.modal_open():
		click(game.operations.back)
	await settle()

func settle() -> void:
	for i in 7:
		await process_frame

func still(id: String) -> void:
	await settle()
	await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png(captures.path_join(id+".png")) == OK, id)

func sample(id: String) -> void:
	var times: Array[float] = []
	var calls: Array[int] = []
	for i in 10:
		await RenderingServer.frame_post_draw
	var last := Time.get_ticks_usec()
	for i in 40:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		times.append((now-last)*.001)
		calls.append(root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
		last=now
	times.sort()
	calls.sort()
	stats[id] = {"p95_ms":times[37],"draws":calls[20],"mib":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0,
		"camera":str(game.camera.transform),"width":game.camera.size,"size":str(root.size),"scale":root.scaling_3d_scale}
	print(id," ",stats[id])
