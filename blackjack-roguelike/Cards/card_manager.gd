extends Node2D

const CARD_SCENE_PATH = "res://card.tscn"
const CARD_DISTANCE = 160

@onready var deck_position = Vector2(get_viewport().size.x/2,get_viewport().size.y/2)
var card_scene = preload(CARD_SCENE_PATH)
var center_screen_x
var hand_y
var player_cards = []
var deck = []


## Initializes the player's card manager.
## Calculates the vertical and horizontal positions of the player's hand,
## creates a deck of cards and shuffles it.
func _ready() -> void:
	hand_y = get_viewport().size.y - 300*get_viewport().size.y/1080
	center_screen_x = get_viewport().size.x / 2
	var cards_drawn = 0
	add_deck(deck)
	deck.shuffle()


# Adds the deck list
## Populates the provided deck array with all 52 playing cards.
## Each card is represented by a string containing its suit and value.
##
## @param deck: The array in which the cards will be stored.
func add_deck(deck) -> void:
	for suit in range(4):
		for value in range(13):
			deck.append(str(suit+1) + "_" + str(value+1))


# Adds a card to player cards
## Creates a new card instance, assigns it a name and texture,
## removes the drawn card from the deck and adds it to the player's hand.
## Finally, updates the positions of all cards in the player's hand.
##
## @param player_cards: The array containing the player's cards.
## @param deck: The array containing the remaining cards in the deck.
func add_player_card(player_cards,deck) -> void:
	var new_card = card_scene.instantiate()
	add_child(new_card)
	new_card.name = deck[0]
	new_card.position = deck_position
	new_card.get_node("Card image").texture = add_card_texture(new_card)
	deck.remove_at(0)
	player_cards.append(new_card)
	update_card_positions(player_cards)


# Updates the position of cards
## Recalculates and updates the position of every card
## in the player's hand so that the cards remain evenly spaced
## and centered on the screen.
##
## @param player_cards: The array containing the player's cards.
func update_card_positions(player_cards) -> void:
	for i in (player_cards.size()):
		var new_position = Vector2(calculate_card_pos(i,player_cards.size()), hand_y)
		var card = player_cards[i]
		move_card_to_position(card,new_position)


# Calculates the position
## Calculates the horizontal position of a card based on its index
## and the total number of cards, keeping the hand centered.
##
## @param index: The position of the card in the hand.
## @param size: The total number of cards in the hand.
## @return: The calculated horizontal position.
func calculate_card_pos(index,size):
	var x_offset = center_screen_x+CARD_DISTANCE*index-(size-1)*CARD_DISTANCE/2
	return x_offset


# Moves it to the position
## Moves a card smoothly to its target position using a tween animation.
##
## @param card: The card node that needs to be moved.
## @param new_position: The target position of the card.
func move_card_to_position(card,new_position) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, 0.2)


## Creates an AtlasTexture for the specified card by selecting
## the correct region from the card sprite sheet.
##
## @param card: The card node whose name contains its suit and value.
## @return: An AtlasTexture containing the corresponding card image.
func add_card_texture(card):
	var card_info = card.name.split("_")
	var sheet = preload("res://Cards/kerenel_Cards.png")
	var atlas = AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(int(card_info[1])*56, (int(card_info[0])-1)*80, 56, 80)
	return atlas
