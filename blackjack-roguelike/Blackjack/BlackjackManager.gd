extends Node2D

@onready var typebar_button = $"../view/TypeBarLock/TypeBar"
@onready var hit_button = $"../view/ActionLock/Hit"
@onready var double_button = $"../view/ActionLock/Double"
@onready var stand_button = $"../view/ActionLock/Stand"

@onready var card_manager = $"../Card manager"
@onready var dealer_manager = $"../Dealer card manager"

# Game state
var game_state = "betting"

# Blackjack variables
var hand_value = 0
var dealer_value = 0
var chips_count = 100
var chips_wagered = 0


## Initializes the game interface, connects button signals
## to their corresponding functions and starts the betting phase.
func _ready() -> void:
	typebar_button.visible = false
	hit_button.visible = false
	double_button.visible = false
	stand_button.visible = false

	typebar_button.text_submitted.connect(bet_submitted)
	hit_button.pressed.connect(hit)
	double_button.pressed.connect(double)
	stand_button.pressed.connect(stand)

	bet()


# Round start + deal
## Starts a new round by dealing two cards to both the player
## and the dealer, updating their hand values and displaying
## the available player action buttons.
func start_round() -> void:
	game_state = "player_turn"

	# Deal two cards to each hand
	for i in range(2):
		card_manager.add_player_card(
			card_manager.player_cards,
			card_manager.deck
		)

		await get_tree().create_timer(0.25).timeout

		dealer_manager.add_dealer_card(
			dealer_manager.dealer_cards,
			card_manager.deck
		)

		await get_tree().create_timer(0.25).timeout

	update_hand_values()

	hit_button.visible = true
	double_button.visible = true
	stand_button.visible = true

	print("Player hand: ", hand_value)
	print("Dealer hand: ", dealer_value)


# Player actions

# Hit action
## Draws an additional card for the player.
## Checks whether the player is allowed to draw and updates
## the hand value. If the player exceeds 21, the round ends.
func hit() -> void:
	if game_state != "player_turn":
		return

	if card_manager.deck.is_empty():
		return

	card_manager.add_player_card(
		card_manager.player_cards,
		card_manager.deck
	)

	await get_tree().create_timer(0.25).timeout

	update_hand_values()

	print("Player hand: ", hand_value)

	if hand_value > 21:
		check_winner()


# Stand action
## Ends the player's turn and hides the action buttons.
## Changes the game state to the dealer's turn and starts
## the dealer's automatic gameplay.
func stand() -> void:
	if game_state != "player_turn":
		return

	hide_action_buttons()

	game_state = "dealer_turn"
	print("Player stands")

	await dealer_play()


# Double action
## Doubles the player's current wager if enough chips are available.
## Draws exactly one additional card and automatically ends
## the player's turn if they have not exceeded 21.
func double() -> void:
	if game_state != "player_turn":
		return

	# Check whether player can afford to double
	if chips_count < chips_wagered:
		print("Not enough chips to double!")
		return

	chips_count -= chips_wagered
	chips_wagered *= 2
	print("Double")
	print("Wager: ", chips_wagered)

	# Draw exactly one card
	await hit()

	# Automatically stand if player hasn't busted
	if game_state == "player_turn":
		stand()



# Dealer
## Controls the dealer's turn.
## The dealer automatically draws cards until their hand value
## reaches at least 17. After the dealer finishes, the winner
## of the round is determined.
func dealer_play() -> void:
	if game_state != "dealer_turn":
		return

	print("Dealer's turn")

	# Dealer draws until reaching 17 or higher
	update_hand_values()

	while dealer_value < 17:

		if game_state != "dealer_turn":
			return

		if card_manager.deck.is_empty():
			break

		print("Dealer hits")

		dealer_manager.add_dealer_card(
			dealer_manager.dealer_cards,
			card_manager.deck
		)

		await get_tree().create_timer(0.25).timeout

		update_hand_values()

		print("Dealer hand: ", dealer_value)

	print("Dealer stands at: ", dealer_value)

	check_winner()



# Hand values
## Calculates the total value of a hand based on the cards provided.
## Number cards use their face value, face cards are worth 10,
## and aces are initially worth 11.
## If the hand exceeds 21, aces are reduced to a value of 1.
##
## @param cards: An array containing the cards in the hand.
## @return: The calculated total value of the hand.
func calculate_hand_value(cards: Array) -> int:
	var total = 0
	var aces = 0

	for card in cards:
		var card_parts = card.name.split("_")
		var card_number = int(card_parts[1])

		if card_number == 1:
			# Ace
			total += 11
			aces += 1

		elif card_number >= 11:
			# Jack, Queen or King
			total += 10

		else:
			total += card_number

	# Aces can be either 11 or 1 depending on the players hand value
	while total > 21 and aces > 0:
		total -= 10
		aces -= 1

	return total


## Updates both the player's and dealer's hand values
## by calculating the total value of their current cards.
func update_hand_values() -> void:
	hand_value = calculate_hand_value(card_manager.player_cards)
	dealer_value = calculate_hand_value(dealer_manager.dealer_cards)



# Win/lose
## Determines the winner of the current round by comparing
## the player's and dealer's hand values.
## Updates the player's chip balance depending on the result
## and resets the wager after the round has finished.
func check_winner() -> void:
	update_hand_values()

	game_state = "round_over"

	print("Player: ", hand_value)
	print("Dealer: ", dealer_value)

	if dealer_value > 21:
		print("Dealer busted! Player wins!")
		chips_wagered = chips_wagered * 2
		chips_count = chips_count + chips_wagered

	elif hand_value > 21:
		print("Player busted! Dealer wins!")

	elif hand_value > dealer_value:
		print("Player wins!")
		chips_wagered = chips_wagered * 2
		chips_count = chips_count + chips_wagered

	elif dealer_value > hand_value:
		print("Dealer wins!")

	else:
		print("Draw")
		chips_count = chips_count + chips_wagered
	chips_wagered = 0
	#Temporarily disabled untill we make rounds work (DO NOT REMOVE)
	#card_manager.player_cards = []
	#dealer_manager.dealer_cards = []
	#card_manager.update_card_positions(card_manager.player_cards)
	#dealer_manager.update_card_positions(dealer_manager.dealer_cards)
	#bet()
	#start_round()



# Betting
## Makes the betting input field visible so the player
## can enter their wager before a new round begins.
func bet() -> void:
	typebar_button.visible = true


## Validates the player's wager and starts a new round
## if the entered amount is a valid positive integer
## that does not exceed the player's available chips.
##
## @param wager_text: The wager entered by the player as text.
func bet_submitted(wager_text) -> void:
	if not wager_text.is_valid_int():
		bet()
		typebar_button.clear()
		return

	var wager = int(wager_text)

	if wager <= 0 or wager > chips_count:
		print("Invalid bet!")
		typebar_button.clear()
		bet()
		return

	chips_wagered = wager
	chips_count -= chips_wagered

	typebar_button.visible = false
	typebar_button.clear()

	start_round()


# Hide buttons for UI purposes
## Hides all player action buttons (Hit, Double and Stand).
## Used when the player's turn has ended and the dealer's
## turn begins.
func hide_action_buttons() -> void:
	hit_button.visible = false
	double_button.visible = false
	stand_button.visible = false
