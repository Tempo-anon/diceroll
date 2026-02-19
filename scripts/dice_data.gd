extends Node

class_name DiceData

enum FaceValue {ONE, TWO, THREE, FOUR, FIVE, SIX} # TODO: more face types?
enum FaceType {NONE, BASE, MULT, GOLD, HAND_BASE, HAND_MULT, HAND_GOLD}
enum HandType {CHANCE, PAIR, TWO_PAIR, THREE_OF_A_KIND, SMALL_STRAIGHT, FULL_HOUSE, BIG_STRAIGHT, FOUR_OF_A_KIND, YAHTZEE}

var num_to_faceValue: Dictionary = {
	1: FaceValue.ONE,
	2: FaceValue.TWO,
	3: FaceValue.THREE,
	4: FaceValue.FOUR,
	5: FaceValue.FIVE,
	6: FaceValue.SIX
}

var faceValue_to_num: Dictionary = {
	FaceValue.ONE: 1, 
	FaceValue.TWO: 2, 
	FaceValue.THREE: 3, 
	FaceValue.FOUR: 4,
	FaceValue.FIVE: 5,
	FaceValue.SIX: 6
}
