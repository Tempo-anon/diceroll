extends Node2D

var score: float = 0.0
var total_sum: int = 0
var collected_faces: Array[diceData.FaceValue] = []
@onready var hand_type_label: Label = $"../labels/handTypeLabel"
@onready var base_label: Label = $"../labels/baseLabel"
@onready var mult_label: Label = $"../labels/multLabel"
@onready var score_label: Label = $"../labels/scoreLabel"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for die in get_tree().get_nodes_in_group("dice"):
		die.select_done.connect(_calculate_hand)
		die.roll_done.connect(_calculate_hand)


func _calculate_hand() -> diceData.HandType:
	var roll_counts: Dictionary = _get_dice_count()
	var num_pairs: int = 0
	var has_pair: bool = false
	var has_three_of_a_kind: bool = false
	var has_four_of_a_kind: bool = false
	var has_five_of_a_kind: bool = false
	var has_big_straight: bool = false
	var has_small_straight: bool = false
	
	var seq = ""
	for faceValue in roll_counts:
		if roll_counts[faceValue] > 0:
			seq += "1"
		else:
			seq += "0"
	
	if "11111" in seq:
		has_big_straight = true
	if "1111" in seq:
		has_small_straight = true
	
	for faceValue in roll_counts:
		var count = roll_counts[faceValue]
		if count == 5:
			has_five_of_a_kind = true
		if count == 4:
			has_four_of_a_kind = true
		if has_big_straight:
			has_big_straight = true
		if count == 3:
			has_three_of_a_kind = true
		if count == 2:
			has_pair = true
			num_pairs += 1
	var handType
	var base
	var mult
	if has_five_of_a_kind:
		handType = diceData.HandType.YAHTZEE
		_update_labels(handType)
		return handType
	if has_four_of_a_kind:
		handType = diceData.HandType.FOUR_OF_A_KIND
		_update_labels(handType)
		return handType
	if has_big_straight: 
		handType = diceData.HandType.BIG_STRAIGHT
		_update_labels(handType)
		return handType
	if has_three_of_a_kind and has_pair:
		handType = diceData.HandType.FULL_HOUSE
		_update_labels(handType)
		return handType
	if has_small_straight:
		handType = diceData.HandType.SMALL_STRAIGHT
		_update_labels(handType)
		return handType
	if has_three_of_a_kind:
		handType = diceData.HandType.THREE_OF_A_KIND
		_update_labels(handType)
		return handType
	if num_pairs > 1:
		handType = diceData.HandType.TWO_PAIR
		_update_labels(handType)
		return handType
	if has_pair:
		handType = diceData.HandType.PAIR
		_update_labels(handType)
		return handType
	
	handType = diceData.HandType.CHANCE
	_update_labels(handType)
	return handType
		
	
func _update_labels(handType: diceData.HandType):
	hand_type_label.text = "Hand type: " + str(Player.poker_hands[handType].getName())
	base_label.text = "Base: " + str(Player.poker_hands[handType].getBase())
	mult_label.text = "Mult: " + str(Player.poker_hands[handType].getMult())
	

func _get_dice_count():
	var roll_counts: Dictionary = {
		DiceData.FaceValue.ONE: 0,
		DiceData.FaceValue.TWO: 0,
		DiceData.FaceValue.THREE: 0,
		DiceData.FaceValue.FOUR: 0,
		DiceData.FaceValue.FIVE: 0,
		DiceData.FaceValue.SIX: 0
	}
	for die in get_tree().get_nodes_in_group("selectedDice"):
		roll_counts[die.get_face().getFaceValue()] += 1
	return roll_counts
	
func _get_scoring_dice(roll_counts: Dictionary, handType: diceData.HandType):
	var scoring_dice = []
	if (handType == diceData.HandType.YAHTZEE 
	or handType == diceData.HandType.FOUR_OF_A_KIND 
	or handType == diceData.HandType.FULL_HOUSE
	or handType == diceData.HandType.THREE_OF_A_KIND
	or handType == diceData.HandType.TWO_PAIR
	or handType == diceData.HandType.PAIR
	):
		for die in get_tree().get_nodes_in_group("selectedDice"):
			if roll_counts[die.get_face().getFaceValue()] > 1:
				scoring_dice.append(die)
	if (handType == diceData.HandType.CHANCE
	or handType == diceData.HandType.BIG_STRAIGHT
	):
		for die in get_tree().get_nodes_in_group("selectedDice"):
				scoring_dice.append(die)
	if handType == diceData.HandType.SMALL_STRAIGHT:
		# TODO: this can be refactored probably
		if roll_counts[DiceData.FaceValue.TWO] == 0:
			for die in get_tree().get_nodes_in_group("selectedDice"):
				if die.get_face().getFaceValue() != diceData.FaceValue.ONE and roll_counts[die.get_face().getFaceValue()] == 1:
					scoring_dice.append(die)
		if roll_counts[DiceData.FaceValue.FIVE] == 0:
			for die in get_tree().get_nodes_in_group("selectedDice"):
				if die.get_face().getFaceValue() != diceData.FaceValue.SIX  and roll_counts[die.get_face().getFaceValue()] == 1:
					scoring_dice.append(die)
	return scoring_dice

func _score_hand():
	var handType = _calculate_hand()
	var base = Player.poker_hands[handType].getBase()
	var mult = Player.poker_hands[handType].getMult()
	base_label.text = "Base: " + str(base)
	mult_label.text = "Mult: " + str(mult)
	
	var scoring_dice = _get_scoring_dice(_get_dice_count(), _calculate_hand())
	
	for die in get_tree().get_nodes_in_group("selectedDice"):
		if die in scoring_dice:
			base += diceData.faceValue_to_num[die.get_face().getFaceValue()]
			base_label.text = "Base: " + str(base)
			die.highlight_as_scoring()
		else:
			die.fade_out_non_scoring()
	
	var calc_score = base * mult
	score += calc_score
	score_label.text = "Score: " + str(score)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func _on_roll_button_pressed() -> void:
	total_sum = 0
	collected_faces = []
	get_tree().call_group("selectedDice", "_roll_dice")


func _on_calc_button_pressed() -> void:
	_calculate_hand()
