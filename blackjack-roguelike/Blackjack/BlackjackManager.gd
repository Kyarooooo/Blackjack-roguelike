
extends Node2D

# Game state
var game_state = "player_turn"

# Blackjack variables
var hand_value = 0
var chips_count = 100
var chips_wagered = 0

func _ready() -> void:
	get_node("TypeBar").visible = false
	get_node("TypeBar").text_submitted.connect(bet_submitted)
	bet()
	get_node("Hit").pressed.connect(hit)
	get_node("Double").pressed.connect(double)
	get_node("Stand").pressed.connect(stand)


# Hit action
func hit():
	
	get_node("Hit").visible = true
	if game_state != "player_turn":
		return
	$"../Card manager".add_player_card(
		$"../Card manager".player_cards,
		$"../Card manager".deck
	)
	# Check hand value (placeholder)
	if hand_value >= 22:
		game_state = "defeat"
		print("Busted")
	return


# Stand action
func stand():
	get_node("Stand").visible = true
	if game_state != "player_turn":
		return

	game_state = "dealer_turn"
	print("Stand")


# Double action
func double():
	get_node("Double").visible = true
	if game_state != "player_turn":
		return
	
	chips_wagered = chips_wagered * 2
	hit()

	if game_state == "player_turn":
		stand()

#player bet
func bet() -> void:
	get_node("TypeBar").visible = true

#sets the chips_wagered to the input if it is valid
func bet_submitted(bet) -> void:
	if bet.is_valid_int():
		chips_wagered = bet
		get_node("TypeBar").visible = false
	else:
		bet()
	get_node("TypeBar").clear()
