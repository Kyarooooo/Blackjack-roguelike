extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var cards_drawn = 0
	var player_cards = []
	var deck = []
	add_deck(deck)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_deck(deck):
	for suit in range(4):
		for value in range(13):
			deck.append(str(suit+1) + str(value+1))

func add_player_card():
	pass
