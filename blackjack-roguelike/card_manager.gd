extends Node2D

const CARD_SCENE_PATH = "res://card.tscn"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var cards_drawn = 0
	var player_cards = []
	var deck = []
	var card_scene = preload(CARD_SCENE_PATH)
	add_deck(deck)
	deck.shuffle()
	add_player_card(player_cards,deck,card_scene)
	print(deck)
	print(player_cards)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_deck(deck):
	for suit in range(4):
		for value in range(13):
			deck.append(str(suit+1) + str(value+1))

func add_player_card(player_cards,deck,card_scene):
	var new_card = card_scene.instantiate()
	player_cards.append(deck[0])
	deck.remove_at(0)
	$".".add_child(new_card)
	new_card.name = "Card"
	update_card_positions()

func update_card_positions():
	var new_position = Vector2(calculate_card_pos(), 0)
	
func calculate_card_pos():
	var x_offset = 0
	return x_offset
