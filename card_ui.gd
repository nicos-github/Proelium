extends Control
class_name CardUi

var card: Card;

func set_card(binded_card: Card) -> void:
	card = binded_card

func _physics_process(delta: float) -> void:
	if is_instance_valid(card):
		%Selected.visible = card.selected
		%Name.text = card.card_name
		%Faction.text = str(card.faction)
		%Points.text = str(card.score)
		

func _on_card_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed():
			card.toggle_select()
