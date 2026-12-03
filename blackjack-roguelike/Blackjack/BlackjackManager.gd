extends Node2D

@onready var typebar_ref = $"../view/TypeBarLock/TypeBar"
@onready var hit_ref = $"../view/ActionLock/Hit"
@onready var double_ref = $"../view/ActionLock/Double"
@onready var stand_ref = $"../view/ActionLock/Stand"

# Game state
var game_state = "player_turn"

# Blackjack variables
var hand_value = 0
var chips_count = 100
var chips_wagered = 0

func _ready() -> void:
	typebar_ref.visible = false
	hit_ref.visible = false
	double_ref.visible = false
	stand_ref.visible = false
	typebar_ref.text_submitted.connect(bet_submitted)
	hit_ref.pressed.connect(hit)
	double_ref.pressed.connect(double)
	stand_ref.pressed.connect(stand)
	bet()


# Hit action
func hit():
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
	if game_state != "player_turn":
		return

	game_state = "dealer_turn"
	print("Stand")


# Double action
func double():
	if game_state != "player_turn":
		return
	
	chips_wagered = chips_wagered * 2
	hit()

	if game_state == "player_turn":
		stand()

#player bet
func bet() -> void:
	typebar_ref.visible = true

#sets the chips_wagered to the input if it is valid
func bet_submitted(bet) -> void:
	if bet.is_valid_int():
		chips_wagered = bet
		typebar_ref.visible = false
		hit_ref.visible = true
		double_ref.visible = true
		stand_ref.visible = true
	else:
		bet()
	typebar_ref.clear()
