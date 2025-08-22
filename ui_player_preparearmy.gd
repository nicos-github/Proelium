extends Control

@onready var card_ui = preload("res://card_ui.tscn")

signal army_created(army: Array[Card])

func add_card(card: Card):
	var card_scn = card_ui.instantiate()
	card_scn.set_card(card)
	%CardContainer.add_child(card_scn)
	
	# Connect signals once
	if !card.update_selected.is_connected(card_selected):
		card.update_selected.connect(card_selected)


func remove_card(card: Card):
	for c in %CardContainer.get_children():
		if c == card:
			c.queue_free()

func set_cards(card_arr: Array[Card]):
	for c in %CardContainer.get_children():
		c.queue_free()
		
	for c in card_arr:
		add_card(c)

func get_deck() -> Array[Node]:
	return %CardContainer.get_children()

func card_selected(card: Card, selected: bool):
	print(card)
	print(selected)


func _on_btn_send_army_pressed() -> void:
	var count = 0
	# check if 5 cards
	for c in get_deck():
		if c.card.selected == true:
			count+=1
			
	if count != 5:
		return
	
	# emit signal with army
	var army: Array[Card]
	for c in get_deck():
		if c.card.selected == true:
			army.append(c.card)
	
	army_created.emit(army)
	
	# deselect all cards
	for c in get_deck():
		c.card.selected = false
