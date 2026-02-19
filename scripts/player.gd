extends Node

var max_hands: int = 3
var max_rerolls: int = 2

var money: int = 0

var poker_hands: Dictionary = {
	diceData.HandType.CHANCE: PokerHand.new("Chance", -10, 0.5),
	diceData.HandType.PAIR: PokerHand.new("Pair", 0.0, 1.0),
	diceData.HandType.TWO_PAIR: PokerHand.new("Two pair", 10.0, 1.5),
	diceData.HandType.THREE_OF_A_KIND: PokerHand.new("Pair", 15.0, 2.0),
	diceData.HandType.SMALL_STRAIGHT: PokerHand.new("Pair", 25.0, 2.5),
	diceData.HandType.FULL_HOUSE: PokerHand.new("Full house", 25.0, 3.0),
	diceData.HandType.BIG_STRAIGHT: PokerHand.new("Big straight", 40.0, 3.5),
	diceData.HandType.FOUR_OF_A_KIND: PokerHand.new("Four of a kind", 40.0, 4.0),
	diceData.HandType.YAHTZEE: PokerHand.new("Yahtzee", 50.0, 5.0),
}
