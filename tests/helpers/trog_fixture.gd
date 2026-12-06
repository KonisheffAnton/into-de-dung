extends RefCounted

## Настоящий зарегистрированный погибший нужен строгому codec среды.
## Даже в fixture позицию живого бойца меняет только доска.
static func remains(session: BattleCoreReactionsSession, cell: Vector2i, bones: bool) -> Dictionary:
	var occupant := session.board.occupant_at(cell)
	if occupant != null:
		var vacant := Vector2i(-1, -1)
		for y: int in session.board.height:
			for x: int in session.board.width:
				var candidate := Vector2i(x, y)
				if candidate != cell and not session.board.is_occupied(candidate) and session.board.get_terrain(candidate) == TerrainType.Type.FLOOR:
					vacant = candidate; break
			if vacant.x >= 0: break
		if vacant.x < 0 or not session.board.move_unit(occupant, vacant): return {}
	session.board.set_terrain(cell, TerrainType.Type.FLOOR)
	var source := UnitState.create(Faction.Type.ENEMY, cell, StatsBag.from_base_values(HeroHubBattleFactory.SICK_HOBGOBLIN.base_stats()), "Останки")
	source.rules_version = 9
	source.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
	source.armor = ArmorState.new(); source.armor.fractional = true
	source.armor.protection_v09 = BalanceV09Protection.make()
	source.bleeding = BleedingState.new(); source.bleeding.stacked = true
	source.control = ControlState.new()
	source.combat_perks = CombatPerksState.new()
	source.elemental = ElementalState.new()
	if source.enable_action_resources() != &"": return {}
	source.vitals.apply_damage(source.vitals.get_hp())
	if not session.board.add_unit(source): return {}
	var owner := ItemOwnerState.new(source)
	session.state._owners.append(owner)
	session.state._inventories.append(InventoryState.new(owner))
	session.state._equipment.append(EquipmentState.new(owner))
	session.units.append(source)
	# Колода хранит обычную атаку каждого зарегистрированного бойца, включая погибших.
	session.state.card_effects.ordinary_attacks.append({"unit_id": source.id, "attack_id": "demo_strike"})
	session.state.card_effects.ordinary_attacks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.unit_id) < int(b.unit_id))
	if occupant != null and not session.board.move_unit(occupant, cell): return {}
	var corpse := session.state.environment.record_death(source.id, cell, source.faction, "living", true, bones)
	var snapshot := ItemSimulationSnapshot.capture(session.state, [])
	if snapshot.code != ItemSnapshotResult.Code.OK:
		push_error("Trog remains fixture must be a complete serializable v09 state: " + snapshot.reason)
		return {}
	return corpse
