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


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_deck(deck):
	for suit in range(4):
		for value in range(13):
			deck.append(str(suit+1) + "_" + str(value+1))

func add_player_card(player_cards,deck):
	var new_card = card_scene.instantiate()
	add_child(new_card)
	new_card.name = deck[0]
	new_card.position = $"../Deck".deck_position
	deck.remove_at(0)
	player_cards.append(new_card)
	update_card_positions(player_cards)

func update_card_positions(player_cards):
	for i in (player_cards.size()):
		var new_position = Vector2(calculate_card_pos(i,player_cards.size()), hand_y)
		var card = player_cards[i]
		move_card_to_position(card,new_position)

func calculate_card_pos(card_index,size):
	var x_offset = card_distance*card_index-card_distance/2*size+center_screen_x
	return x_offset

func move_card_to_position(card,new_position):
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, 0.2)
