extends "res://tests/test_tamed_troglodyte_visual.gd"

func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 800)
	root.add_child(viewport)
	var engine_speed := Engine.time_scale
	var skin := _visual(1, Faction.Type.ENEMY)
	skin.skin_clock.elapsed = 0.0
	skin._process(0.1)
	check(is_equal_approx(skin.skin_clock.elapsed, 0.11), "skin idle advances exactly 10 percent faster")
	var portrait := HubCardPortrait.new()
	viewport.add_child(portrait)
	portrait.configure_hero(&"fighter", &"red_bastion")
	portrait.set_process(false)
	portrait._process(0.1)
	check(is_equal_approx(portrait._elapsed, 0.11), "hub portrait shares the new base tempo")
	var glow := HostGlowSprite.new()
	glow._process(0.1)
	check(is_equal_approx(glow.elapsed, 0.11), "host glow shares the new base tempo")
	glow.free()
	for path: String in ["fire29", "acid_pool_01", "acid_film_05", "caltrops_03"]:
		var hazard := load("res://scenes/demo/visuals/hazards/" + path + ".tscn").instantiate() as BattleAnimatedAcidPool
		viewport.add_child(hazard)
		check(is_equal_approx(hazard._sprite.speed_scale, 1.1), path + " uses faster autonomous playback")
		hazard.set_active(false)
		hazard.set_active(true)
		check(is_equal_approx(hazard._sprite.speed_scale, 1.1), path + " refresh does not compound speed")
	var number := load("res://scenes/demo/visuals/result_number.tscn").instantiate() as BattlePresentationNumber
	viewport.add_child(number)
	number.start("+5", Color.WHITE)
	number._tween.pause()
	number._tween.custom_step(0.1)
	check(is_equal_approx(number._tween.get_total_elapsed_time(), 0.11), "independent feedback tween advances 10 percent faster")
	var board := BattleDemoBoard.new()
	board.size = Vector2(1280, 800)
	viewport.add_child(board)
	var session := BattleCoreReactionsSession.new()
	var before := ActionPresentationState.capture(session.state)
	board.show_presentation_state(before)
	var unit_id := session.units[0].id
	var from_cell := session.units[0].cell
	var to_cell := from_cell + Vector2i.RIGHT
	var frame := {"step": {"kind": &"move", "status": &"APPLIED"}, "events": [{"kind": &"moved", "target_unit_id": unit_id, "from_cell": from_cell, "to_cell": to_cell, "movement_kind": &"voluntary"}], "after": before}
	var frames: Array[Dictionary] = [frame]
	var player := BattlePresentationPlayer.new()
	viewport.add_child(player)
	player.play(board, before, frames, before)
	player._tween.pause()
	player._tween.custom_step(0.01)
	check(is_equal_approx(player._tween.get_total_elapsed_time(), 0.011), "action tween uses new base tempo")
	player.set_speed(3.0)
	player._tween.custom_step(0.01)
	check(is_equal_approx(player._tween.get_total_elapsed_time(), 0.044), "x3 composes with base tempo once")
	player.skip()
	check(not player.active and board._action_offsets.is_empty(), "skip clears the accelerated action")
	board.show_presentation_state(before)
	board._death_playback.start(board, unit_id)
	board._death_playback.speed = 3.0
	board._death_playback.advance(board, 0.01)
	check(is_equal_approx(float(board._death_playback.records[unit_id].elapsed), 0.033), "independent death clock composes x3 with base tempo once")
	check(ActionPresentationState.capture(session.state) == before and Engine.time_scale == engine_speed, "animation clocks leave simulation and engine time unchanged")
	session.close()
	viewport.queue_free()
	await process_frame
	print("ANIMATION TIMING RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
