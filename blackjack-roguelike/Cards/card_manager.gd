extends Node2D

const CARD_SCENE_PATH = "res://card.tscn"
const CARD_DISTANCE = 160

@onready var deck_position = Vector2(get_viewport().size.x/2,get_viewport().size.y/2)
var card_scene = preload(CARD_SCENE_PATH)
var center_screen_x
var hand_y
var player_cards = []
var deck = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_y = get_viewport().size.y - 300*get_viewport().size.y/1080
	center_screen_x = get_viewport().size.x / 2
	var cards_drawn = 0
	add_deck(deck)
	deck.shuffle()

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
	new_card.position = deck_position
	new_card.get_node("Card image").texture = add_card_texture(new_card)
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
func calculate_card_pos(index,size):
	var x_offset = center_screen_x+CARD_DISTANCE*index-(size-1)*CARD_DISTANCE/2
	return x_offset

#moves it to the position
func move_card_to_position(card,new_position) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, 0.2)
	
func add_card_texture(card):
	var card_info = card.name.split("_")
	var sheet = preload("res://Cards/kerenel_Cards.png")
	var atlas = AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(int(card_info[1])*56, (int(card_info[0])-1)*80, 56, 80)
	return atlas
