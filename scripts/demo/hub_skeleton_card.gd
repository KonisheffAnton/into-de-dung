extends Button
class_name HubSkeletonCard

signal selected(key: String)

var selection_key: String = ""

func _ready() -> void:
	pressed.connect(_on_pressed)

func render_card(key: String, title: String, subtitle: String = "", detail: String = "", portrait: Texture2D = null) -> void:
	selection_key = key
	disabled = key.is_empty()
	# Узлы принадлежат сцене: обновляем данные, не возвращаем удалённые поля и их разметку.
	for child: Node in find_children("*", "", true, false):
		match String(child.get_meta(&"hub_field", "")):
			"title":
				if child is Label: (child as Label).text = title
			"subtitle":
				if child is Label: (child as Label).text = subtitle
			"detail":
				if child is Label: (child as Label).text = detail
			"portrait":
				if child is HubCardPortrait:
					if portrait == null: (child as HubCardPortrait).clear_hero()
				elif child is TextureRect: (child as TextureRect).texture = portrait
			"attack", "health":
				if child is Label:
					(child as Label).text = ""
					(child as Label).tooltip_text = ""

func render_hero_presentation(profile: HeroHubState, hero: HeroProgression, skin_id: StringName, starting_gear: bool = false) -> void:
	if profile == null or hero == null:
		for child: Node in find_children("*", "", true, false):
			if child is HubCardPortrait:
				(child as HubCardPortrait).clear_hero()
			elif child is Label and String(child.get_meta(&"hub_field", "")) in ["attack", "health"]:
				(child as Label).text = ""
				(child as Label).tooltip_text = ""
		return
	var attack := HubCardStats.attack_base(profile, hero, starting_gear)
	var skin := CharacterSkinCatalog.resolve_id(hero.class_id, skin_id)
	for child: Node in find_children("*", "", true, false):
		match String(child.get_meta(&"hub_field", "")):
			"attack":
				if child is Label:
					(child as Label).text = HubCardStats.number_text(attack)
					(child as Label).tooltip_text = "Базовый урон до защиты цели"
			"health":
				if child is Label:
					(child as Label).text = HubCardStats.number_text(hero.hp_current)
					(child as Label).tooltip_text = "Здоровье: %s / %s" % [HubCardStats.number_text(hero.hp_current), HubCardStats.number_text(hero.max_hp())]
			"portrait":
				if child is HubCardPortrait:
					(child as HubCardPortrait).configure_hero(hero.class_id, skin)

static func hero_texture(class_id: StringName, skin_id: StringName = &"") -> Texture2D:
	if CharacterSkinCatalog.ids(class_id).size() > 0:
		# Некорректный ID разрешается каталогом в штатный облик того же класса.
		var selected := CharacterSkinCatalog.resolve_id(class_id, skin_id)
		var skin := CharacterSkinCatalog.definition(class_id, selected)
		if skin != null and skin.still != null: return skin.still
	if class_id == &"mage": return load("res://assets/placeholder_battle/mage_card.svg") as Texture2D
	var path := "res://assets/ui/hub/%s_portrait.tres" % String(class_id)
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

func _on_pressed() -> void:
	if not disabled and not selection_key.is_empty(): selected.emit(selection_key)
