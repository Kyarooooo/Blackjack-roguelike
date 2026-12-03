extends Node2D

const CARD_SCENE_PATH = "res://Cards/card.tscn"
const hand_y = 800
const card_distance = 160

var card_scene = preload(CARD_SCENE_PATH)
var center_screen_x


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	center_screen_x = get_viewport().size.x / 2
	var cards_drawn = 0
	var player_cards = []
	var deck = []
	add_deck(deck)
	deck.shuffle()
	add_player_card(player_cards,deck)
	add_player_card(player_cards,deck)
	print(deck)
	print(player_cards)

#adds the deck list
func add_deck(deck) -> void:
	for suit in range(4):
		for value in range(13):
			deck.append(str(suit+1) + "_" + str(value+1))

#adds a card to player cards
func add_player_card(player_cards,deck) -> void:
	var new_card = card_scene.instantiate()
	add_child(new_card)
	new_card.name = deck[0]
	new_card.position = $"../Deck".deck_position
	deck.remove_at(0)
	player_cards.append(new_card)
	update_card_positions(player_cards)

#updates the position of cards
func update_card_positions(player_cards) -> void:
	for i in (player_cards.size()):
		var new_position = Vector2(calculate_card_pos(i,player_cards.size()), hand_y)
		var card = player_cards[i]
		move_card_to_position(card,new_position)

#calculates the position
func calculate_card_pos(card_index,size):
	var x_offset = card_distance*card_index-card_distance/2*size+center_screen_x
	return x_offset

#moves it to the position
func move_card_to_position(card,new_position) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, 0.2)
	
