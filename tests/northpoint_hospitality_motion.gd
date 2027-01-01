extends "res://tests/northpoint_hospitality.gd"
## Separate timing pass with simulation enabled, not mixed into static pairs.
func first_customer(_tier: int, _preview: bool) -> void:
	prepare_counters()
	for site: String in ["restaurant","motel"]:
		game.select_site(site)
		frame_bay(site)
		expect(store.unlock(site),"purchase "+site)
		var v := admit_car(site,"sprint" if site=="restaurant" else "coast")
		expect(traffic.start_manual(site),"start")
		while v.timer>store.duration(site,-1)*.64:
			step(.05)
		var samples: Array[float] = []
		var calls: Array[int] = []
		var last := Time.get_ticks_usec()
		var start := v.progress()
		for i in 50:
			game.tick_game(1.0/24)
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			if i>=10:
				samples.append((now-last)*.001)
				calls.append(root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
			last = now
		stats[site] = {"samples_ms":samples.duplicate(),"samples_draws":calls.duplicate(),
			"start":start,"end":v.progress(),"camera":str(game.camera.transform),"size":str(root.size),
			"quality":game.render_quality,"scale":root.scaling_3d_scale,"seed":game.seed_override,
			"mib":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0}
		samples.sort()
		calls.sort()
		stats[site].p95_ms = samples[37]
		stats[site].draws = calls[20]
		print(site," moving p95 ",samples[37]," draws ",calls[20])
		expect(v.phase==Phase.WORKING and v.progress()>start,"active")
		step(23)
	var file := FileAccess.open(captures.path_join("motion.json"),FileAccess.WRITE)
	file.store_line(JSON.stringify(stats,"  "))
