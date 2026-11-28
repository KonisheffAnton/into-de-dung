class_name MageDeckProfile
extends RefCounted

static func initial(version: int = 1) -> Dictionary:
	if version not in [MageCardCatalog.VERSION, MageCardCatalog.VERSION_V09]: return {}
	return {"schema":2 if version == MageCardCatalog.VERSION else 3,
		"catalog_id":MageCardCatalog.catalog_id_for_version(version),"catalog_version":version,
		"base_types":MageCardCatalog.default_base_types(),"crafted_types":[],"forge_discovered_types":[],
		"host_hero_id":0,"host_glow":{"color":"amber","form":"flame","flicker":"soft"}}

static func valid(data: Variant) -> bool:
	if not ItemSimulationSnapshot._shape(data,{"schema":TYPE_INT,"catalog_id":TYPE_STRING,"catalog_version":TYPE_INT,"base_types":TYPE_ARRAY,"crafted_types":TYPE_ARRAY,"forge_discovered_types":TYPE_ARRAY,"host_hero_id":TYPE_INT,"host_glow":TYPE_DICTIONARY}): return false
	var version: int = data.catalog_version
	if version not in [MageCardCatalog.VERSION, MageCardCatalog.VERSION_V09]: return false
	if data.schema != (2 if version == MageCardCatalog.VERSION else 3) or not MageCardCatalog.valid_catalog(data.catalog_id, version) or not MageCardCatalog.valid_base(data.base_types, version): return false
	if data.host_hero_id < 0 or data.host_hero_id >= 1000000000: return false
	if not ItemSimulationSnapshot._shape(data.host_glow,{"color":TYPE_STRING,"form":TYPE_STRING,"flicker":TYPE_STRING}): return false
	if data.host_glow.color not in ["amber","blue","violet","white"] or data.host_glow.form not in ["glow","flame"] or data.host_glow.flicker not in ["still","soft"]: return false
	var sorted: Array = data.base_types.duplicate(); sorted.sort()
	if sorted != data.base_types: return false
	for key: String in ["crafted_types","forge_discovered_types"]:
		var previous := ""
		for value: Variant in data[key]:
			if typeof(value) != TYPE_STRING or value <= previous or MageCardCatalog.get_card(value, version) == null: return false
			previous = value
	return true


static func migrate_v09(value: Variant) -> Dictionary:
	if not valid(value): return {}
	var profile: Dictionary = value.duplicate(true)
	var removed_types: Array[String] = []
	var base_replacements: Array[String] = []
	if profile.catalog_version == MageCardCatalog.VERSION_V09:
		return {"profile":profile,"removed_types":removed_types,"base_replacements":base_replacements}
	var base: Array[String] = []
	for type_id: String in profile.base_types:
		if type_id == "card.return_to_life":
			if removed_types.is_empty(): removed_types.append(type_id)
		else: base.append(type_id)
	for key: String in ["crafted_types", "forge_discovered_types"]:
		var retained: Array[String] = []
		for type_id: String in profile[key]:
			if type_id == "card.return_to_life":
				if removed_types.is_empty(): removed_types.append(type_id)
			else: retained.append(type_id)
		profile[key] = retained
	# Удалённые копии восполняются стабильным базовым набором без новых правил выдачи.
	for type_id: String in MageCardCatalog.default_base_types():
		if base.size() == 10: break
		if base.count(type_id) >= 2: continue
		base.append(type_id)
		base_replacements.append(type_id)
	if base.size() < 10:
		for type_id: String in MageCardCatalog.ids_for_version(MageCardCatalog.VERSION_V09):
			if base.size() == 10: break
			if base.count(type_id) >= 2: continue
			base.append(type_id)
			base_replacements.append(type_id)
	base.sort()
	profile["base_types"] = base
	profile["schema"] = 3
	profile["catalog_id"] = MageCardCatalog.CATALOG_V09_ID
	profile["catalog_version"] = MageCardCatalog.VERSION_V09
	if not valid(profile): return {}
	return {"profile":profile,"removed_types":removed_types,"base_replacements":base_replacements}
