extends Node2D

const CARD_SCENE_PATH = "res://card.tscn"
const CARD_DISTANCE = 160

@onready var deck_position = Vector2(get_viewport().size.x/2, get_viewport().size.y/2)

var card_scene = preload(CARD_SCENE_PATH)
var center_screen_x
var hand_y
var dealer_cards = []
var deck = []


## Initializes the dealer's card manager.
## Calculates the vertical and horizontal positions of the dealer's hand.
func _ready() -> void:
	hand_y = 200*get_viewport().size.y/1080
	center_screen_x = get_viewport().size.x / 2


# Adds a card deck
## Populates the provided deck array with all 52 playing cards.
## Each card is represented by a string containing its suit and value.
##
## @param deck: The array in which the cards will be stored.
func add_deck(deck) -> void:
	for suit in range(4):
		for value in range(13):
			deck.append(str(suit+1) + "_" + str(value+1))


# Adds a card to dealer cards
## Creates a new card instance for the dealer, assigns its name
## and texture, removes the drawn card from the deck and adds it
## to the dealer's hand. Updates the positions of all dealer cards.
##
## @param dealer_cards: The array containing the dealer's cards.
## @param deck: The array containing the remaining cards in the deck.
func add_dealer_card(dealer_cards, deck) -> void:
	var new_card = card_scene.instantiate()
	add_child(new_card)
	new_card.name = deck[0]
	new_card.position = deck_position
	new_card.get_node("Card image").texture = add_card_texture(new_card)
	deck.remove_at(0)
	dealer_cards.append(new_card)
	update_card_positions(dealer_cards)


# Updates the position of dealer cards
## Recalculates and updates the position of every card
## in the dealer's hand so that the cards remain evenly spaced
## and centered on the screen.
##
## @param dealer_cards: The array containing the dealer's cards.
func update_card_positions(dealer_cards) -> void:
	for i in range(dealer_cards.size()):
		var new_position = Vector2(calculate_card_pos(i, dealer_cards.size()), hand_y)
		var card = dealer_cards[i]
		move_card_to_position(card, new_position)


# Calculates the position of a card
## Calculates the horizontal position of a dealer's card
## based on its index and the total number of cards,
## keeping the dealer's hand centered.
##
## @param index: The position of the card in the hand.
## @param size: The total number of cards in the hand.
## @return: The calculated horizontal position.
func calculate_card_pos(index, size):
	var x_offset = center_screen_x + CARD_DISTANCE*index - (size-1)*CARD_DISTANCE/2
	return x_offset


# Moves a card to its position
## Moves a dealer's card smoothly to its target position
## using a tween animation.
##
## @param card: The card node that needs to be moved.
## @param new_position: The target position of the card.
func move_card_to_position(card, new_position) -> void:
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, 0.2)


## Creates an AtlasTexture for the specified dealer card
## by selecting the correct region from the card sprite sheet.
##
## @param card: The dealer card node whose name contains its suit and value.
## @return: An AtlasTexture containing the corresponding card image.
func add_card_texture(card):
	var card_info = card.name.split("_")
	var sheet = preload("res://Cards/kerenel_Cards.png")
	var atlas = AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(int(card_info[1])*56, (int(card_info[0])-1)*80, 56, 80)
	return atlas
