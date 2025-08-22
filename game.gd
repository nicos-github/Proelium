extends Node3D


@export var all_cards: Array[Card]
var card_deck: Array[Card]

var player_hand: Array[Card]
var enemy_hand: Array[Card]

var player_army: Array[Card]
var enemy_army: Array[Card]

enum GAME_STATE {
	RESET,
	ENEMY_PREPARE_ARMY,
	ENEMY_PREPARE_ARMY_END,
	PLAYER_PREPARE_ARMY,
	PLAYER_PREPARE_ARMY_END,
	ENEMY_TURN,
	ENEMY_TURN_END,
	PLAYER_TURN,
	PLAYER_TURN_END,
	NEGOTIATE,
	VICTORY,
	DEFEAT
}

var game_state: GAME_STATE = GAME_STATE.RESET

func _ready() -> void:
	
	# global signals
	%UiPlayerPrepareArmy.army_created.connect(state_player_prepare_army_end)
	%UiPlayerTurn.troops_selected.connect(state_player_turn_end)
	
	state_reset();
	
func print_player_cards():
	print("Player cards\n========")
	print(player_hand.size())
	for card in player_hand:
		print('\t' + card.card_name + '\t' + str(card.faction) + '\t' + str(card.score))
		
func print_enemy_cards():
	print("Enemy cards\n========")
	print(enemy_hand.size())
	for card in enemy_hand:
		print('\t' + card.card_name + '\t' + str(card.faction) + '\t' + str(card.score))
		
func state_reset():
	# reset the ui
	%UiPlayerPrepareArmy.visible = false
	%UiPlayerTurn.visible = false
	
	# reset all cards
	card_deck.clear()
	
	# make all cards selectable
	for card in all_cards:
		card.selectable = true
	
	# create the card deck
	card_deck = all_cards.duplicate(true)
	randomize()
	card_deck.shuffle()
	
	player_hand = card_deck.slice(0, 10) # 0-10
	enemy_hand = card_deck.slice(10, 20) # 10-20
	card_deck = card_deck.slice(20) # take the rest in the reserve troop deck
	
	print_player_cards()
	print_enemy_cards()

	state_enemy_prepare_army();

func draw_card(is_player: bool):
	# if no cards are available, nothing happens
	if card_deck.size() < 1:
		print("Draw card: No cards available anymore")
		return
	
	if is_player:
		player_hand.append(card_deck.pop_front())
	else:
		enemy_hand.append(card_deck.pop_front())

func next_turn(is_player: bool):
	
	# check for both armies empty, if yes start negotiating
	if player_army.size() < 1 && enemy_army.size() < 1:
		
		print("\n===NEGOTITATION===\n")
		
		state_negotation()
		return
	
	# if the player was, now its the enemies turn
	if is_player:
			
		print("\n===ENEMY TURN===\n")
		
		state_enemy_turn()
	else:
		
		
		print("\n===PLAYER TURN===\n")
		
		state_player_turn()
		
# calculate the move in general, player and enemy are refered to as turn_... and waiting_...
func calculate_move(turn_cards: Array[Card], turn_hand: Array[Card], turn_army: Array[Card], waiting_card: Card, waiting_hand: Array[Card], waiting_army: Array[Card], is_player: bool):
	# check for turnover
	if turn_cards.size() == 1:
		# check if same score
		if turn_cards[0].score == waiting_card.score:
			print("The score is equal, the enemy troop gets turned over")
			# deceise player card
			turn_hand.erase(turn_cards[0])
			# remove enemy troop from enemy army
			waiting_army.erase(waiting_card)
			# add enemy troop to player army
			turn_army.push_back(waiting_card)
			# draw a card
			draw_card(is_player)
			# next turn
			next_turn(is_player)
			return
			
	# calculate turn players score
	var turn_score = 0 
	for turn_card in turn_cards:
		turn_score += turn_card.score
		
	# calculate same faction
	var turn_faction: Card.FACTIONS = waiting_card.faction
	var turn_same_faction: bool = true
	for turn_card in turn_cards:
		if turn_card.faction != turn_faction:
			turn_same_faction = false
			break
	
	# calculate the higher score
	# if equal, the attacker still wins
	if turn_score >= waiting_card.score:
		if is_player:
			print("the player won against the enemy")
		else:
			print("the enemy won against the player")
		
		# deceise player cards
		for turn_card in turn_cards:
			turn_hand.erase(turn_card)
		
		# deceise enemy troop
		waiting_army.erase(waiting_card)
		
		# draw a card
		draw_card(is_player)
		
		# check for faction bonus when playing multiple cards
		if turn_same_faction && turn_cards.size() > 1:
			# draw two cards
			print("draw two cards because both troops are of the same faction")
			draw_card(is_player)
		else:
			print("the current party draws one card")
			
		next_turn(is_player)
	
	else:
		#player lost
		print("the curreny party lost")
		# deceise player troop
		# game is over!
		if is_player:
			state_defeat()
		else:
			state_victory()


func calculate_player_move(player_cards: Array[Card], enemy_card: Card):
	calculate_move(player_cards, player_hand, player_army, enemy_card, enemy_hand, enemy_army, true)


func calculate_enemy_move(enemy_selected_army: Array[Card], player_card: Card):
	calculate_move(enemy_selected_army, enemy_hand, enemy_army, player_card, player_hand, player_army, false)

# pick the army as the enemy
func state_enemy_prepare_army():
	# pick the enemies army
	enemy_hand.shuffle()
	enemy_army = enemy_hand.slice(0, 5)
	
	# delete army cards from hand
	for c in enemy_army:
		enemy_hand.erase(c)
		
	state_enemy_prepare_army_end()

func state_enemy_prepare_army_end():
	# almost empty state
	state_player_prepare_army()

# let player prepare his army
func state_player_prepare_army():
	game_state = GAME_STATE.PLAYER_PREPARE_ARMY
	%UiPlayerPrepareArmy.visible = true
	%UiPlayerPrepareArmy.set_cards(player_hand)

func state_player_prepare_army_end(army: Array[Card]):
	game_state = GAME_STATE.PLAYER_PREPARE_ARMY_END
	%UiPlayerPrepareArmy.visible = false
	print("Army was send out")
	
	# prepare army
	player_army = army
	
	# remove army cards from players hand
	for card in army:
		player_hand.erase(card)
	
	print(">Who begins is decided randomly<")
	if randf() > 0.5:
		next_turn(true)
	else:
		next_turn(false)

func state_enemy_turn():
	game_state = GAME_STATE.ENEMY_TURN
	print("Its the enemies turn.")
	
	print("The enemy hand has "+ str(enemy_hand.size()) + " cards left")
	
	# chose the player card randomly
	if player_army.size() < 1:
		next_turn(false) # if the player army is finished, we skip the turn
		return
	var player_card: Card = player_army.front()
	var target_score = player_card.score
	
	print("The enemy neeeds to score " + str(target_score))
	
	# shuffle own hand and calculate two cards, that defeat the target score
	# this function determines how smart the ai is
	# for now he picks two cards that defeat the target if possible, but now always most optimal
	# also he dosent look for faction bonusses, thats completely by chance
	
	# first check if enemy even has a chance, calculate total power
	var enemy_power = 0
	for c in enemy_hand:
		enemy_power += c.score
	
	# if all cards combined are too weak, the player wins
	if enemy_power < target_score:
		state_victory()
		return
	
	# make it a bit more random
	enemy_hand.shuffle()
	
	# if only a single card, use the best card we can get
	var selected_cards: Array[Card]
	var card1: Card = Card.new()
	var found: bool = false
	card1.score = 999 # set to a high score so we can minimize it
	for c in enemy_hand:
		if c.score >= target_score:
			if c.score < card1.score:
				card1 = c
				found = true
				print("the enemy found a single card to match the score")
	
	if found == true:
		selected_cards.push_back(card1)
	
	if found == false:
		# calculate two cards that match the target power, if 2 is not enough, choose a third
		var card2: Card = Card.new()
		card1.score = 0 # reset the high scores
		card2.score = 0
		
		print("the enemy hasnt found a single strong card so he tries 2 or 3")
		
		for c1 in enemy_hand:
			for c2 in enemy_hand:
				if c1 != c2:
					var combined_score12 = (c1.score + c2.score)
					if combined_score12 > (card1.score + card2.score):
						card1 = c1
						card2 = c2
		
		selected_cards.push_back(card1)
		selected_cards.push_back(card2)
		
		var card3: Card = Card.new()
		# check if a solution was found with two, if not add a third card randomly
		if (card1.score + card2.score) < target_score:
			for c3 in enemy_hand:
				if c3 != card1 && c3 != card2:
					card3 = c3
					break;
					
			selected_cards.push_back(card3)
	
	# print selected cards
	print("The enemy has selected the following cards to attack")
	for c in selected_cards:
		print("=CARD=")
		print(c.card_name)
		print(c.faction)
		print(c.score)
		
	
	calculate_enemy_move(selected_cards, player_card)

func state_player_turn():
	game_state = GAME_STATE.PLAYER_TURN
	
	# chose the enemy card randomly
	if enemy_army.size() < 1:
		next_turn(true) # if the enemy army is finished, we skip our turn
		return
	var enemy_card = enemy_army.front()
	%UiPlayerTurn.set_enemy_card(enemy_card)
	%UiPlayerTurn.set_cards(player_hand)
	
	%UiPlayerTurn.visible = true
	
	print("its the players turn")

func state_player_turn_end(troops: Array[Card], enemy_card: Card):
	game_state = GAME_STATE.PLAYER_TURN_END
	%UiPlayerTurn.visible = false
	print("the player chose his troops")
	calculate_player_move(troops, enemy_card)
	
func state_negotation():
	game_state = GAME_STATE.NEGOTIATE
	
	print("Negotiation phase. lets see who has more troops left")
	# enemy strength
	var enemy_strength = 0
	for card in enemy_hand:
		enemy_strength += card.score
	# player strength
	var player_strength = 0
	for card in player_hand:
		player_strength += card.score
		
	if player_strength == enemy_strength:
		print("no winner, equal strength means a rematch!")
		state_reset()
		
	if player_strength > enemy_strength:
		print("The player is stronger!")
		state_victory()
	else:
		print("The enemy is stronger!")
		state_defeat()
	
func state_victory():
	game_state = GAME_STATE.VICTORY
	
	print("YOU ACHIEVED VICTORY")
	state_reset()
	
func state_defeat():
	game_state = GAME_STATE.DEFEAT
	
	print("YOU GOT DEFEATED")
	state_reset()
	
	
