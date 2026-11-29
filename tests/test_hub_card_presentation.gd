extends SceneTree

const ROSTER_CARD: PackedScene = preload("res://scenes/demo/hub/sections/roster_hero_card.tscn")

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL HUB CARD PRESENTATION: " + label)

func _run() -> void:
	_check_stats()
	await _check_portrait()
	await _check_render_hero_presentation()
	print("HUB CARD PRESENTATION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _check_stats() -> void:
	var profile := HeroHubState.new()
	var fighter := _hero(1, &"fighter", [10, 10, 10, 10, 10])
	check(is_equal_approx(HubCardStats.attack_base(profile, fighter), 3.0 * CharacterAttributeRules.power_multiplier(10.0)), "no weapon has no weapon contribution")
	check(is_equal_approx(HubCardStats.attack_base(profile, fighter, true), 7.0 * CharacterAttributeRules.power_multiplier(10.0)), "candidate advertises starting weapon without creating profile items")
	check(profile.items.is_empty(), "candidate damage preview does not grant equipment")
	profile.items[1] = {"id": 1, "definition": "weapon:fighter", "hero_id": 1, "remaining": 0}
	check(is_equal_approx(HubCardStats.attack_base(profile, fighter), 7.0 * CharacterAttributeRules.power_multiplier(10.0)), "equipped weapon adds its exact damage")
	var mage := _hero(2, &"mage", [12, 10, 10, 10, 10])
	profile.items[2] = {"id": 2, "definition": "weapon:mage", "hero_id": 2, "remaining": 0}
	check(is_equal_approx(HubCardStats.attack_base(profile, mage), 7.0 * CharacterAttributeRules.power_multiplier(12.0)), "mage staff uses the class fire fallback")
	var equipped_snapshot := profile.to_dict()
	HubCardStats.attack_base(profile, fighter)
	check(profile.to_dict() == equipped_snapshot, "calculation does not mutate profile")
	check(HubCardStats.attack_base(null, fighter) == 0.0 and HubCardStats.attack_base(profile, null) == 0.0, "null inputs safely produce zero")
	check(HubCardStats.number_text(8.0) == "8" and HubCardStats.number_text(8.26) == "8.3", "number formatting uses integers or one decimal")

func _check_portrait() -> void:
	var ancestor := Control.new()
	root.add_child(ancestor)
	var portrait := HubCardPortrait.new()
	ancestor.add_child(portrait)
	var skin := CharacterSkinCatalog.definition(&"fighter", &"red_bastion")
	check(skin != null, "selected skin resolves")
	if skin == null:
		ancestor.queue_free()
		return
	portrait.motion_enabled = false
	portrait.configure_hero(&"fighter", &"red_bastion")
	check(portrait.texture == skin.still and not portrait.is_processing(), "static portrait uses selected still")
	portrait.motion_enabled = true
	check(portrait.is_processing() and portrait.texture == skin.still, "valid idle enables local animation from still")
	var elapsed := skin.clip_duration(&"idle") * 0.4
	portrait._process(elapsed / AnimationTiming.SPEED)
	var phase_texture := portrait.texture
	var phase := portrait._elapsed
	check(phase_texture == _texture_at(skin, elapsed), "idle frame sampling follows authored frame durations")
	portrait.configure_hero(&"fighter", &"red_bastion")
	check(portrait._elapsed == phase and portrait.texture == phase_texture, "repeated configuration preserves idle phase")
	ancestor.hide()
	check(not portrait.is_processing(), "hidden ancestor pauses portrait processing")
	var hidden_phase := portrait._elapsed
	await process_frame
	check(portrait._elapsed == hidden_phase, "hidden ancestor pauses the idle phase across a rendered frame")
	ancestor.show()
	check(portrait.is_processing(), "visible ancestor resumes portrait processing")
	portrait.motion_enabled = false
	check(not portrait.is_processing() and portrait.texture == skin.still, "disabling motion restores static still")
	var static_phase := portrait._elapsed
	await process_frame
	check(portrait._elapsed == static_phase, "static portrait keeps its idle phase frozen")
	portrait.clear_hero()
	check(portrait.texture == null and not portrait.is_processing(), "clearing portrait stops and removes image")
	ancestor.queue_free()
	await process_frame

func _check_render_hero_presentation() -> void:
	var card := ROSTER_CARD.instantiate() as HubSkeletonCard
	check(card != null, "roster card scene instantiates")
	if card == null:
		return
	card.size = Vector2(160.0, 190.0)
	root.add_child(card)
	await process_frame
	var attack := card.get_node("Attack") as Label
	var health := card.get_node("Health") as Label
	var portrait := card.get_node("Portrait") as HubCardPortrait
	var profile := HeroHubState.new()
	var fighter := _hero(101, &"fighter", [12, 10, 14, 10, 10])
	fighter.hp_current = 12.5
	var mage := _hero(102, &"mage", [8, 10, 10, 10, 10])
	mage.hp_current = 7.0
	var rogue := _hero(103, &"rogue", [15, 10, 10, 10, 10])
	rogue.hp_current = 19.26
	profile.items[1] = {"id": 1, "definition": "weapon:fighter", "hero_id": fighter.id, "remaining": 0}
	profile.items[2] = {"id": 2, "definition": "weapon:mage", "hero_id": mage.id, "remaining": 0}
	profile.items[3] = {"id": 3, "definition": "weapon:rogue", "hero_id": rogue.id, "remaining": 0}
	var profile_snapshot := profile.to_dict()
	var attack_position := attack.position
	var attack_size := attack.size
	var health_position := health.position
	var health_size := health.size
	var attack_visible := attack.visible
	var health_visible := health.visible
	var portrait_visible := portrait.visible
	var portrait_rect := portrait.get_rect()
	var card_normal := card.get_theme_stylebox("normal")
	var cases: Array[Dictionary] = [
		{"hero": fighter, "attack": "7.3", "hp": "12.5", "hp_tip": "Здоровье: 12.5 / 32"},
		{"hero": mage, "attack": "6.7", "hp": "7", "hp_tip": "Здоровье: 7 / 28"},
		{"hero": rogue, "attack": "6.6", "hp": "19.3", "hp_tip": "Здоровье: 19.3 / 28"},
	]
	for entry: Dictionary in cases:
		var hero := entry["hero"] as HeroProgression
		card.render_card(str(hero.id), hero.name, "", "", null)
		card.render_hero_presentation(profile, hero, &"")
		check(attack.text == entry["attack"], "%s weapon and power are reflected in attack text" % String(hero.class_id))
		check(health.text == entry["hp"] and health.tooltip_text == entry["hp_tip"], "%s current HP appears with max only in the tooltip" % String(hero.class_id))
		check(attack.position == attack_position and attack.size == attack_size and health.position == health_position and health.size == health_size,
			"rendering hero data leaves authored stat geometry unchanged")
		check(attack.visible == attack_visible and health.visible == health_visible and portrait.visible == portrait_visible and portrait.get_rect() == portrait_rect,
			"rendering hero data leaves authored visibility and portrait geometry unchanged")
		check(card.get_theme_stylebox("normal") == card_normal, "rendering hero data leaves authored card style unchanged")
	check(attack.position.x < health.position.x, "attack is authored to the left of current HP")
	check(attack.visible == attack_visible, "attack visibility is preserved")
	check(attack.tooltip_text == "Базовый урон до защиты цели", "attack tooltip describes base damage before target defense")
	check(portrait.texture != null and portrait.is_processing(), "hero presentation configures the card portrait")
	check(profile.to_dict() == profile_snapshot, "rendering card statistics leaves profile equipment unchanged")

	attack.hide()
	var hidden_attack_rect := attack.get_rect()
	card.render_hero_presentation(profile, fighter, &"")
	check(not attack.visible and attack.get_rect() == hidden_attack_rect and attack.text == "7.3",
		"hidden authored field receives data without becoming visible or moving")
	var nested := Control.new()
	card.add_child(nested)
	card.remove_child(health)
	nested.add_child(health)
	health.text = "stale"
	card.render_hero_presentation(profile, mage, &"")
	check(health.text == "7" and health.get_parent() == nested, "reparented descendant metadata is updated without restoring its original hierarchy")
	card.remove_child(attack)
	root.add_child(attack)
	var outside_attack_text := attack.text
	card.render_hero_presentation(profile, rogue, &"")
	check(attack.text == outside_attack_text and attack.get_parent() == root, "reparented metadata outside the card is not captured or restored")
	root.remove_child(attack)
	attack.free()
	card.render_hero_presentation(profile, fighter, &"")
	check(card.find_child("Attack", true, false) == null, "deleted authored field is not recreated")

	card.render_card("", "Пусто", "", "", null)
	check(health.text.is_empty() and health.tooltip_text.is_empty(), "null card render clears stale health text and tooltip")
	check(portrait.texture == null and not portrait.is_processing(), "null card render clears the portrait and stops motion")
	card.queue_free()
	await process_frame

func _texture_at(skin: CharacterSkinDefinition, elapsed: float) -> Texture2D:
	var frames := skin.animations
	var remaining := elapsed * frames.get_animation_speed(&"idle")
	for index: int in frames.get_frame_count(&"idle"):
		remaining -= frames.get_frame_duration(&"idle", index)
		if remaining < 0.0:
			return frames.get_frame_texture(&"idle", index)
	return frames.get_frame_texture(&"idle", frames.get_frame_count(&"idle") - 1)

func _hero(hero_id: int, class_id: StringName, attributes: Array[int]) -> HeroProgression:
	var hero := HeroProgression.new()
	hero.id = hero_id
	hero.class_id = class_id
	hero.name = "Тест"
	hero.base_attributes = attributes.duplicate()
	hero.allocated = [0, 0, 0, 0, 0]
	hero.hp_current = 20.0
	return hero
