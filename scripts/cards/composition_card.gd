class_name CompositionCard
extends BattleCard

enum Action { RECRUIT, UPGRADE, REVIVE }

var action: Action
var hero_class: HeroConfig


func display_title() -> String:
	return tr(title_key) % tr(HeroConfig.name_key(hero_class.id))
