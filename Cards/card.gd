extends Resource
class_name Card

signal update_selected(card: Card, selected: bool)

enum FACTIONS {
	FOREST,
	MAGIC,
	NOBLE,
	SKY
}

@export var card_name: String = "Waldbürger"
@export var faction: FACTIONS = FACTIONS.FOREST
@export var score: int = 5

var selected: bool = false
var selectable: bool = true

func toggle_select():
	if !selectable:
		return
		
	selected = !selected
	update_selected.emit(self, selected)
