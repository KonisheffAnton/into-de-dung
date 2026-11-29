extends "res://tests/test_expedition_v09_outcome.gd"


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL EXPEDITION V09 RUNTIME: " + label)


func _store_roundtrip(hub: HeroHubState, label: String) -> void:
	var path: String = "user://v09-outcome-runtime-%d-%s.save" % [Time.get_ticks_usec(), label]
	var written: String = HeroHubStore.write_run(path, hub)
	check(written.is_empty(), "real report envelope writes: " + written)
	var loaded: Dictionary = HeroHubStore.read_run(path)
	var restored: HeroHubState = loaded.get("run")
	check(restored != null and restored.to_dict() == hub.to_dict(), "real report envelope reloads exactly: " + label)
	for suffix: String in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))


func _actual_outcome(defeat: bool, with_helper: bool = false) -> void:
	var hub: HeroHubState = _hub(993100 + int(defeat))
	check(hub != null, "runtime V9 expedition starts")
	if hub == null: return
	var before: Dictionary = hub.to_dict()
	var bundle: Dictionary = HeroHubBattleFactory.create(hub)
	check(not bundle.is_empty(), "runtime battle factory builds")
	if bundle.is_empty(): return
	var session: BattleCoreReactionsSession = bundle.session
	var started: bool = session.confirm_mage_deployment() and session.confirm_mage_mulligan([]).status == ActionReceipt.APPLIED and session.start_battle()
	check(started, "actual deployment and mulligan start combat")
	if not started:
		session.close(); return
	var host_id: int = hub.expedition.host_hero_id
	var host_unit: int = bundle.hero_units[host_id]
	var helper_id: int = _summon_helper(session) if with_helper else 0
	if with_helper and helper_id == 0:
		session.close(); return
	var deaths: Array[int] = []
	for unit: UnitState in session.units:
		if unit.id == helper_id: continue
		if unit.faction == Faction.Type.ENEMY or unit.id == host_unit or defeat: deaths.append(unit.id)
	for id: int in deaths:
		var unit: UnitState = session.board.get_unit_by_id(id)
		var killed: ActionReceipt = session._queue.submit(DeathCommand.new(id, DamageSource.new(&"test", 0, unit.cell)), session.context)
		check(killed.status == ActionReceipt.APPLIED, "actual death queue applies: " + String(killed.reason))
	session._check_outcome()
	if with_helper:
		check(session.board.get_unit_by_id(helper_id).is_alive() and session.phase == BattleTacticalSession.Phase.DEFEAT,
			"living helper and dead enemies cannot replace all dead permanent participants")
	var receipt: Dictionary = HeroHubBattleFactory.outcome(bundle)
	check(not receipt.is_empty() and receipt.get("host_has_died", false) and receipt.get("victory") == not defeat,
		"factory exports permanent host loss and terminal party outcome (defeat=%s phase=%d available=%s receipt=%s)" % [defeat, session.phase, session._available(), receipt])
	var result: ExpeditionTransitionResult = ExpeditionTransitions.apply(hub, "outcome", receipt)
	check(result.is_ok(), "actual factory receipt commits to V9 meta: " + result.reason)
	check(hub.to_dict() == before, "actual factory and outcome leave source profile untouched")
	if result.is_ok():
		var after: HeroHubState = result.profile
		check(not after.heroes.has(host_id) and after.mage_deck.host_hero_id == 0,
			"actual dead host is permanently removed before the next room")
		check(after.phase == ("hub" if defeat else "expedition"), "terminal outcome selects the correct meta phase")
		_store_roundtrip(after, "defeat" if defeat else "victory")
		var unchanged: Dictionary = after.to_dict()
		check(not ExpeditionTransitions.apply(after, "outcome", receipt).is_ok() and after.to_dict() == unchanged,
			"replayed actual receipt cannot award again")
	session.close()


func _summon_helper(session: BattleCoreReactionsSession) -> int:
	var clock: BattleAbilityState = session.state.abilities
	clock.serials.assign([8, 8]); clock.ended.assign([7, 8])
	clock.team = Faction.Type.PLAYER; clock.stage = "active"
	clock.maximum = 9; clock.mana = 9; clock.mage_allowed = true
	session.phase = BattleTacticalSession.Phase.PLAYER_TURN
	var deck: BattleDeckState = session.state.deck
	var card_id: int = deck.cards.size() + 1
	if deck.hand_ids.size() >= 6: deck.draw_ids.append(deck.hand_ids.pop_back())
	deck.cards.append({"id":card_id,"type_id":"card.summon","origin":"found"})
	deck.hand_ids.append(card_id)
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	check(captured.code == ItemSnapshotResult.Code.OK, "helper fixture remains a valid real V9 graph")
	if captured.code != ItemSnapshotResult.Code.OK: return 0
	for y: int in session.board.height:
		for x: int in session.board.width:
			var cell := Vector2i(x, y)
			var command := PlayMageCardCommand.new(card_id, 0, cell, session.context.get_revision())
			if command.validate(session.context) != &"": continue
			var receipt: ActionReceipt = session.play_mage_card(card_id, 0, cell)
			var helper: UnitState = session.board.occupant_at(cell)
			check(receipt.status == ActionReceipt.APPLIED and helper != null and session.state.is_summon(helper.id),
				"actual Summon card creates a temporary helper")
			return helper.id if receipt.status == ActionReceipt.APPLIED and helper != null else 0
	check(false, "a legal helper summon cell exists")
	return 0


func run() -> void:
	_actual_outcome(false)
	_actual_outcome(true)
	_actual_outcome(true, true)
	print("EXPEDITION V09 RUNTIME RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
