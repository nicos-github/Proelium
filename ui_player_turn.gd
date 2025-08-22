extends Control

@onready var card_ui = preload("res://card_ui.tscn")

signal troops_selected(troops: Array[Card], enemy_card: Card)

var enemy_card: Card

func add_card(card: Card):
	var card_scn = card_ui.instantiate()
	card_scn.set_card(card)
	%CardContainer.add_child(card_scn)
	
	# Connect signals once
	if !card.update_selected.is_connected(card_selected):
		card.update_selected.connect(card_selected)

func remove_card(card: Card):
	for c in get_deck():
		if c == card:
			c.queue_free()

func set_cards(card_arr: Array[Card]):
	for c in get_deck():
		if !(c.card in card_arr):
			c.queue_free()
		
	for c in card_arr:
		if !(c in get_deck_cards()):
			add_card(c)

func set_enemy_card(card: Card):
	# remove old cards
	for c in %EnemyCard.get_children():
		c.queue_free()
	
	enemy_card = card
	var card_scn = card_ui.instantiate()
	card_scn.set_card(card)
	card.selectable = false
	%EnemyCard.add_child(card_scn)

func get_deck() -> Array[Node]:
	return %CardContainer.get_children()

func get_deck_cards() -> Array[Card]:
	var cards: Array[Card]
	for c in get_deck():
		cards.push_back(c.card)
		
	return cards

func card_selected(card: Card, selected: bool):
	pass


func _on_btn_send_troops_pressed() -> void:
	var count = 0
	# check if more than 0 cards
	for c in get_deck():
		if c.card.selected == true:
			count+=1
			
	if count < 1:
		return
	
	# emit signal with troops 
	var troops: Array[Card]
	for c in get_deck():
		if c.card.selected == true:
			troops.append(c.card)
	
	troops_selected.emit(troops, enemy_card)
	
	# deselect all cards
	for c in get_deck():
		c.card.selected = false
