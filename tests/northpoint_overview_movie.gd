extends "res://tests/northpoint_lakeside_movie.gd"
## Continue a clean shift without pausing, reframing or funding a second purchase.
func play_shift() -> void:
	match stage:
		19:
			print(frame," wide ",game.camera.size, " notification ",game.message_time)
			if game.camera.size < initial_zoom*1.7 or game.message_time > 0:
				stage = -1
				return
			tap(game.site_buttons.buttons.restaurant,"restaurant",53)
		20:
			if game.selected != "restaurant" or not game.operations.modal_open() \
					or not game.operations.tutorial_targets.upgrade_buy.disabled:
				stage = -1
				return
			tap(game.operations.back,"back-restaurant",22)
		21:
			stage = 22
		26:
			pinch(true,1)
			stage = 27
		27:
			pinch(false,1)
		28:
			print(frame," returned ",game.camera.size)
			stage = 16 if absf(game.camera.size-initial_zoom) < .3 else -1
			next = frame+21
		_:
			super.play_shift()

func record() -> void:
	super.record()
	if stage == 20 and next-frame == 19:
		snap("conditions")
	if stage == 28 and next-frame == 2:
		snap("close")
