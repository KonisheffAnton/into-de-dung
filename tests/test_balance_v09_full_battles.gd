extends SceneTree

const PROFILE_SEED: int = 932741
const DECK_TYPES: Array[String] = ["card.burning", "card.burning", "card.fire", "card.fire", "card.heal", "card.heal", "card.shield", "card.shield", "card.wet", "card.wet"]
const MAX_OWN_TURNS: int = 20
const MAX_QUEUE_STEPS: int = 600

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 FULL BATTLES: " + label)


func _hero(hub: HeroHubState, class_id: StringName) -> HeroProgression:
	for candidate: HeroProgression in hub.heroes.values():
		if candidate.class_id == class_id: return candidate
	return null


func _advance(hub: HeroHubState, action: String, args: Dictionary = {}) -> HeroHubState:
	var result: ExpeditionTransitionResult = ExpeditionTransitions.apply(hub, action, args)
	check(result.is_ok(), "fixture " + action + ": " + result.reason)
	return result.profile if result.is_ok() else null


func _meta_receipt(hub: HeroHubState) -> Dictionary:
	var hp: Dictionary = {}
	var gear: Dictionary = {}
	for row: Dictionary in hub.expedition.checkpoint.inputs.heroes:
		var hero: HeroProgression = hub.heroes[row.id]
		hp[row.id] = int(hero.max_hp())
	for row: Dictionary in hub.expedition.checkpoint.inputs.items:
		gear[row.id] = hub.item_definition(row.definition).armor_max
	return {"run_id":hub.expedition.run_id,"node_id":hub.expedition.current_node().id,
		"serial":hub.expedition.battle_serial,"ruleset_id":hub.expedition.ruleset_id,
		"victory":true,"hp":hp,"gear":gear,"host_has_died":false}


func _prepare_profile(composition: Array[StringName]) -> HeroHubState:
	var hub: HeroHubState = HeroHubState.create_v09(PROFILE_SEED)
	if hub == null: return null
	var party: Array[int] = []
	for class_id: StringName in composition:
		var hero: HeroProgression = _hero(hub, class_id)
		if hero == null: return null
		party.append(hero.id)
	hub.party.assign(party)
	var mage: HeroProgression = _hero(hub, &"mage")
	if mage == null or not hub.select_mage_host(mage.id) or not hub.set_mage_base(DECK_TYPES): return null
	if HeroHubState.from_dict(hub.to_dict()) == null: return null
	hub = _advance(hub, "start", {"paid_reserve_ids":[]})
	if hub == null: return null
	check(hub.expedition.current_node().layer == 0, "fixture starts at the authored opening room")
	# Искусственный результат относится только к стартовой комнате; измеряемый бой идёт целиком.
	hub = _advance(hub, "outcome", _meta_receipt(hub))
	if hub == null: return null
	hub = _advance(hub, "reward", {"index":-1})
	if hub == null: return null
	for unused: int in 30:
		var pending: HeroProgression = null
		for id: int in hub.party:
			if (hub.heroes[id] as HeroProgression).available_points() > 0:
				pending = hub.heroes[id]
				break
		if pending == null: break
		var offer: Array[StringName] = pending.current_offer()
		if offer.is_empty(): return null
		hub = _advance(hub, "choose_improvement", {"hero":pending.id,
			"parameter":String(offer[0]),"expected_choices":pending.direct.choices.size()})
		if hub == null: return null
	for unused: int in 8:
		if hub.expedition.phase == "battle": break
		if hub.expedition.phase == "service":
			hub = _advance(hub, "continue")
		elif hub.expedition.phase == "route":
			var selected: int = 0
			for id: int in hub.expedition.available_nodes():
				var node: Dictionary = hub.expedition.plan.nodes[id - 1]
				if selected == 0 or node.kind in ["battle", "elite"]:
					selected = id
					if node.kind in ["battle", "elite"]: break
			if selected == 0: return null
			hub = _advance(hub, "choose", {"node":selected})
		else:
			return null
		if hub == null: return null
	if hub.expedition.phase != "battle" or hub.expedition.current_node().layer <= 0: return null
	check(hub.expedition.active_cards().size() == 10 and hub.expedition.current_node().layer > 0,
		"ordinary measured room keeps the exact ten-card base deck")
	return hub if HeroHubState.from_dict(hub.to_dict()) != null else null


func _slot(session: BattleCoreReactionsSession, unit_id: int) -> int:
	for index: int in session.units.size():
		if session.units[index].id == unit_id: return index
	return -1


func _unit_state(session: BattleCoreReactionsSession) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for unit: UnitState in session.units:
		var armor: int = 0
		var owner: ItemOwnerState = session.state.get_owner(unit.id)
		if owner != null and unit.armor != null:
			armor = int(ArmorRuntime.totals(ArmorRuntime.capture(owner)).current)
		rows.append({"team":int(unit.faction),"class":String(unit.archetype_id),"name":unit.debug_name,
			"alive":unit.is_alive(),"hp":unit.vitals.get_hp(),"armor":armor,
			"balance":unit.vitals.get_balance(),"cell":[unit.cell.x,unit.cell.y],
			"main":unit.action_resources.get_main_left(),"move":unit.move_points_left,
			"burn":unit.elemental.burning_stacks,"bleed":unit.bleeding.stacks,
			"wet":unit.elemental.wet_turns,"frozen":unit.elemental.frozen_turns,
			"poison":unit.elemental.poison_stacks,"rooted":unit.control.entangled_turns})
	return rows


func _record(session: BattleCoreReactionsSession, trace: Array[Dictionary], label: String,
		actor_id: int = 0, target_id: int = 0, receipt: ActionReceipt = null) -> void:
	var kinds: Array[String] = []
	if receipt != null:
		for event: Dictionary in receipt.get_events():
			kinds.append(String(event.get("kind", &"")))
			if actor_id == 0 and typeof(event.get("actor_unit_id")) == TYPE_INT and int(event.actor_unit_id) > 0: actor_id = int(event.actor_unit_id)
			if target_id == 0 and typeof(event.get("target_unit_id")) == TYPE_INT and int(event.target_unit_id) > 0: target_id = int(event.target_unit_id)
	trace.append({"action":label,"actor":_slot(session, actor_id),"target":_slot(session, target_id),
		"status":"" if receipt == null else String(receipt.status),"events":kinds,
		"event_values":[] if receipt == null else receipt.get_events(),
		"queue_steps":[] if receipt == null else receipt.get_steps(),
		"units":_unit_state(session),"hand":session.state.deck.hand_ids.duplicate(),
		"draw":session.state.deck.draw_ids.duplicate(),"draw_rng":session.state.deck.draw_rng.to_dict(),
		"rng":session.context.get_rng().to_dict()})


func _card_targets(session: BattleCoreReactionsSession, type_id: String) -> Array[int]:
	var result: Array[int] = []
	if type_id in ["card.fire", "card.burning", "card.wet"]:
		result.assign(session.living_ids(Faction.Type.ENEMY))
	else:
		result.assign(session.living_ids(Faction.Type.PLAYER))
	return result


func _play_cards(session: BattleCoreReactionsSession, trace: Array[Dictionary], metrics: Dictionary) -> bool:
	for unused: int in 2:
		var chosen_id: int = 0
		var chosen_target: int = 0
		var chosen_type: String = ""
		for wanted: String in ["card.fire", "card.burning", "card.shield", "card.wet", "card.heal"]:
			for card_id: int in session.state.deck.hand_ids:
				if session.state.deck.card(card_id).get("type_id") != wanted: continue
				for target_id: int in _card_targets(session, wanted):
					var command := PlayMageCardCommand.new(card_id, target_id, Vector2i(-1, -1), session.context.get_revision())
					if command.validate(session.context) == &"":
						chosen_id = card_id; chosen_target = target_id; chosen_type = wanted
						break
				if chosen_id != 0: break
			if chosen_id != 0: break
		if chosen_id == 0: break
		var receipt: ActionReceipt = session.play_mage_card(chosen_id, chosen_target, Vector2i(-1, -1))
		if receipt.status != ActionReceipt.APPLIED: return false
		metrics.queue_steps += maxi(1, receipt.get_steps().size())
		metrics.card_casts += 1
		_record(session, trace, chosen_type, 0, chosen_target, receipt)
		if session.phase != BattleTacticalSession.Phase.PLAYER_TURN: break
	return true


func _attack(session: BattleCoreReactionsSession, actor: UnitState, trace: Array[Dictionary], metrics: Dictionary) -> bool:
	if actor.action_resources.get_main_left() <= 0: return true
	for target_id: int in session.living_ids(Faction.Type.ENEMY):
		var target: UnitState = session.board.get_unit_by_id(target_id)
		var attack_id: StringName = session.actor_loadouts[actor.id].attack_id
		var command := AttackCommand.new(actor.id, target_id, actor.cell, target.cell, attack_id, session.context.get_revision())
		if command.validate(session.context) != &"": continue
		var receipt: ActionReceipt = session._submit(command)
		if receipt.status not in [ActionReceipt.APPLIED, ActionReceipt.INTERRUPTED]: return false
		metrics.queue_steps += maxi(1, receipt.get_steps().size())
		metrics.player_actions += 1
		_record(session, trace, "player_attack", actor.id, target_id, receipt)
		return true
	return true


func _closest(session: BattleCoreReactionsSession, cell: Vector2i) -> int:
	var distance: int = 1000
	for id: int in session.living_ids(Faction.Type.ENEMY):
		var target: UnitState = session.board.get_unit_by_id(id)
		distance = mini(distance, absi(target.cell.x - cell.x) + absi(target.cell.y - cell.y))
	return distance


func _move(session: BattleCoreReactionsSession, actor: UnitState, trace: Array[Dictionary], metrics: Dictionary) -> bool:
	if actor.move_points_left <= 0.0: return true
	var best: Vector2i = Vector2i(-1, -1)
	var best_distance: int = _closest(session, actor.cell)
	var candidates: Array[Vector2i] = []
	for cell: Vector2i in session.reachable_cells().keys(): candidates.append(cell)
	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.y < b.y or (a.y == b.y and a.x < b.x))
	for cell: Vector2i in candidates:
		if session.board.is_lethal(cell) or not session.state.environment.fire_at(cell).is_empty(): continue
		var distance: int = _closest(session, cell)
		if distance >= best_distance: continue
		var path: Array[Vector2i] = session.path_to(cell)
		if path.size() < 2: continue
		var command := MoveCommand.new(actor.id, path, session.context.get_revision())
		if command.validate(session.context) != &"": continue
		best = cell; best_distance = distance
	if best.x < 0: return true
	var receipt: ActionReceipt = session.move_to(best)
	if receipt.status not in [ActionReceipt.APPLIED, ActionReceipt.INTERRUPTED]: return false
	metrics.queue_steps += maxi(1, receipt.get_steps().size())
	metrics.player_actions += 1
	_record(session, trace, "player_move", actor.id, 0, receipt)
	return true


func _player_turn(session: BattleCoreReactionsSession, trace: Array[Dictionary], metrics: Dictionary) -> bool:
	metrics.player_turns += 1
	_record(session, trace, "player_turn")
	if not _play_cards(session, trace, metrics): return false
	for id: int in session.living_ids(Faction.Type.PLAYER):
		if session.phase != BattleTacticalSession.Phase.PLAYER_TURN: break
		var actor: UnitState = session.board.get_unit_by_id(id)
		if actor == null or not actor.is_alive() or not session.select_unit(id): continue
		if not _attack(session, actor, trace, metrics): return false
		if session.phase != BattleTacticalSession.Phase.PLAYER_TURN: break
		if not _move(session, actor, trace, metrics): return false
		if session.phase != BattleTacticalSession.Phase.PLAYER_TURN: break
		if not _attack(session, actor, trace, metrics): return false
	if session.phase == BattleTacticalSession.Phase.PLAYER_TURN:
		if not session.end_player_turn(): return false
		_record(session, trace, "end_player_turn")
	return true


func _profile_summary(hub: HeroHubState) -> Dictionary:
	var party: Array[Dictionary] = []
	for id: int in hub.party:
		var hero: HeroProgression = hub.heroes[id]
		var gear: Array[Dictionary] = []
		for item: Dictionary in hub.items.values():
			if item.hero_id == id: gear.append({"definition":item.definition,"remaining":item.remaining})
		gear.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.definition < b.definition)
		party.append({"class":String(hero.class_id),"level":hero.level(),"values":hero.combat_values(),"gear":gear})
	return {"seed":PROFILE_SEED,"party":party,"deck":hub.mage_deck.base_types.duplicate(),
		"node":hub.expedition.current_node().id,"layer":hub.expedition.current_node().layer,
		"battle_seed":hub.expedition.current_node().battle_seed,"draw_seed":hub.expedition.checkpoint.draw_seed}


func _battle(hub: HeroHubState, policy: BattleV09BT.Policy) -> Dictionary:
	var copy: HeroHubState = HeroHubState.from_dict(hub.to_dict())
	if copy == null: return {}
	# Предыдущий граф уже закрыт; одинаковый allocator позволяет сравнить все события очереди.
	UnitId.reset_counter()
	var bundle: Dictionary = HeroHubBattleFactory.create(copy)
	if bundle.is_empty(): return {}
	var session: BattleCoreReactionsSession = bundle.session
	var alive_players: int = session.living_ids(Faction.Type.PLAYER).size()
	var alive_enemies: int = session.living_ids(Faction.Type.ENEMY).size()
	check(alive_players == 3 and alive_enemies == 3 and session.units.size() == 6,
		"measured room starts with exactly three permanent living units per team")
	if alive_players != 3 or alive_enemies != 3 or session.units.size() != 6:
		session.close(); return {}
	var started: bool = session.confirm_mage_deployment()
	if started: started = session.confirm_mage_mulligan([]).status == ActionReceipt.APPLIED
	if started: started = session.start_battle()
	check(started, "real deployment, explicit zero mulligan and battle start succeed")
	if not started:
		session.close(); return {}
	var initial_hand: Array[int] = session.state.deck.hand_ids.duplicate()
	var initial_draw: Array[int] = session.state.deck.draw_ids.duplicate()
	var metrics: Dictionary = {"player_turns":0,"queue_steps":0,"player_actions":0,"enemy_actions":0,"card_casts":0}
	var trace: Array[Dictionary] = []
	var legal: bool = true
	var terminal: bool = false
	_record(session, trace, "start")
	for unused: int in MAX_QUEUE_STEPS:
		if session.phase in [BattleTacticalSession.Phase.VICTORY, BattleTacticalSession.Phase.DEFEAT, BattleTacticalSession.Phase.MUTUAL_DESTRUCTION]:
			terminal = true
			break
		if session.phase == BattleTacticalSession.Phase.FAULTED or session.context.is_faulted() or metrics.queue_steps >= MAX_QUEUE_STEPS or metrics.player_turns >= MAX_OWN_TURNS:
			break
		if session.phase == BattleTacticalSession.Phase.PLAYER_TURN:
			if not _player_turn(session, trace, metrics):
				legal = false
				break
		elif session.phase == BattleTacticalSession.Phase.ENEMY_TURN:
			var receipt: ActionReceipt = session.step_enemy(policy)
			if receipt != null:
				if receipt.status not in [ActionReceipt.APPLIED, ActionReceipt.INTERRUPTED]:
					legal = false
					break
				metrics.queue_steps += maxi(1, receipt.get_steps().size())
				metrics.enemy_actions += 1
				_record(session, trace, "enemy_action", 0, 0, receipt)
			elif session.phase == BattleTacticalSession.Phase.PLAYER_TURN:
				_record(session, trace, "enemy_turn_end")
		else:
			legal = false
			break
	if session.phase in [BattleTacticalSession.Phase.VICTORY, BattleTacticalSession.Phase.DEFEAT, BattleTacticalSession.Phase.MUTUAL_DESTRUCTION]: terminal = true
	var after: Array[Dictionary] = _unit_state(session)
	var deaths: Array[int] = [0, 0]
	var hp_left: Array[float] = [0.0, 0.0]
	var armor_left: Array[int] = [0, 0]
	for row: Dictionary in after:
		var team: int = int(row.team)
		if not bool(row.alive): deaths[team] += 1
		hp_left[team] += float(row.hp)
		armor_left[team] += int(row.armor)
	metrics["deaths"] = deaths
	metrics["hp_left"] = hp_left
	metrics["armor_left"] = armor_left
	var outcome: Dictionary = HeroHubBattleFactory.outcome(bundle) if terminal else {}
	var result: Dictionary = {"policy":int(policy),"initial_hand":initial_hand,"initial_draw":initial_draw,
		"initial_units":trace[0].units,"terminal":terminal,"phase":int(session.phase),
		"legal":legal,"faulted":session.context.is_faulted(),"metrics":metrics,"final_units":after,
		"victory":bool(outcome.get("victory", false)),"trace":trace}
	session.close()
	return result


func _report_path() -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--report="): return argument.trim_prefix("--report=")
	return ""


func run() -> void:
	var cases: Array[Dictionary] = []
	var total_cards: int = 0
	var compositions: Array[Array] = [[&"shieldbearer", &"fighter", &"mage"], [&"rogue", &"archer", &"mage"]]
	for composition_index: int in compositions.size():
		var composition: Array[StringName] = []
		composition.assign(compositions[composition_index])
		var hub: HeroHubState = _prepare_profile(composition)
		check(hub != null, "fixed composition reaches an ordinary V9 room: " + str(composition_index))
		if hub == null: continue
		var all_level_two: bool = true
		for id: int in hub.party:
			if (hub.heroes[id] as HeroProgression).level() != 2: all_level_two = false
		check(all_level_two, "synthetic opening victory makes measured participants level two")
		var source_before: Dictionary = hub.to_dict()
		var expected_hand: Array[int] = []
		var expected_draw: Array[int] = []
		for policy: BattleV09BT.Policy in [BattleV09BT.Policy.BALANCED, BattleV09BT.Policy.AGGRESSIVE, BattleV09BT.Policy.CONTROL]:
			var first: Dictionary = _battle(hub, policy)
			var repeated: Dictionary = _battle(hub, policy)
			var label: String = "%d/%d" % [composition_index, int(policy)]
			check(not first.is_empty() and not repeated.is_empty(), "both complete battle runs build: " + label)
			if first.is_empty() or repeated.is_empty(): continue
			check(first.terminal and first.legal and not first.faulted and first.metrics.player_turns <= MAX_OWN_TURNS
				and first.metrics.queue_steps <= MAX_QUEUE_STEPS, "complete battle is legal and terminal within safety limits: " + label)
			check(first.metrics.card_casts > 0, "measured battle includes real card casts: " + label)
			check(first.trace == repeated.trace and first.metrics == repeated.metrics and first.phase == repeated.phase
				and first.final_units == repeated.final_units and first.initial_hand == repeated.initial_hand
				and first.initial_draw == repeated.initial_draw, "identical source repeats the mechanical trace: " + label)
			if expected_hand.is_empty():
				expected_hand.assign(first.initial_hand); expected_draw.assign(first.initial_draw)
			check(first.initial_hand == expected_hand and first.initial_draw == expected_draw,
				"same composition has the exact initial hand and draw order for every policy: " + label)
			total_cards += int(first.metrics.card_casts)
			cases.append({"composition":composition_index,"profile":_profile_summary(hub),"result":first})
		check(hub.to_dict() == source_before, "all battle variants preserve the prepared profile: " + str(composition_index))
	check(cases.size() == 6 and total_cards > 0, "six policy/composition cases include real card casts")
	var report: Dictionary = {"schema":1,"cases":cases,"total_card_casts":total_cards,
		"target_player_turns":"3-5 is a measured target, not an assertion"}
	var path: String = _report_path()
	if not path.is_empty():
		var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		check(file != null, "optional JSON report opens")
		if file != null:
			file.store_string(JSON.stringify(report, "  "))
			file.close()
	print("BALANCE V09 FULL BATTLES RESULTS: %d passed, %d failed; cases %d, card casts %d" % [passed, failed, cases.size(), total_cards])
	quit(0 if failed == 0 else 1)
