extends RefCounted
class_name ClassV09State

## Храним только откаты новых активок: старые уже владеют своим состоянием.
static func make(class_id: StringName, random_id: StringName) -> Dictionary:
	if ClassV09Catalog.fixed(class_id) == &"" or not ClassV09Catalog.random_pool(class_id).has(random_id): return {}
	var ready_turns: Dictionary = {}
	for ability_id: StringName in ClassV09Catalog.managed_cooldowns(class_id, random_id):
		ready_turns[String(ability_id)] = 0
	return {"random_active": String(random_id), "ready_turns": ready_turns}


static func valid(value: Variant) -> bool:
	if typeof(value) != TYPE_DICTIONARY: return false
	var dto: Dictionary = value
	if dto.size() != 2 or not dto.has("random_active") or not dto.has("ready_turns"): return false
	if typeof(dto["random_active"]) != TYPE_STRING or typeof(dto["ready_turns"]) != TYPE_DICTIONARY: return false
	var random_id := StringName(dto["random_active"])
	var class_id := ClassV09Catalog.class_of(random_id)
	if class_id == &"" or not ClassV09Catalog.random_pool(class_id).has(random_id): return false
	var expected := ClassV09Catalog.managed_cooldowns(class_id, random_id)
	var ready_turns: Dictionary = dto["ready_turns"]
	if ready_turns.size() != expected.size(): return false
	for key: Variant in ready_turns:
		if typeof(key) != TYPE_STRING or not expected.has(StringName(key)): return false
		var ready: Variant = ready_turns[key]
		if typeof(ready) != TYPE_INT or ready < 0 or ready >= ActionContext.MAX_ID: return false
	return true


static func valid_for(class_id: StringName, value: Variant) -> bool:
	return valid(value) and ClassV09Catalog.random_pool(class_id).has(StringName(value["random_active"]))


static func owns(value: Variant, ability_id: StringName) -> bool:
	if not valid(value): return false
	var class_id := ClassV09Catalog.class_of(StringName(value["random_active"]))
	return ability_id == ClassV09Catalog.fixed(class_id) or ability_id == StringName(value["random_active"])


static func paid(value: Variant, ability_id: StringName, serial: int) -> Dictionary:
	if not valid(value) or not owns(value, ability_id) or serial <= 0 or serial >= ActionContext.MAX_ID: return {}
	var cooldown := ClassV09Catalog.cooldown(ability_id)
	if cooldown < 0 or (cooldown > 0 and ClassV09Catalog.is_legacy_runtime(ability_id)): return {}
	var after: Dictionary = value.duplicate(true)
	if cooldown == 0: return after
	if serial > ActionContext.MAX_ID - cooldown - 2: return {}
	var key := String(ability_id)
	if not after["ready_turns"].has(key) or after["ready_turns"][key] > serial: return {}
	after["ready_turns"][key] = serial + cooldown + 1
	return after
