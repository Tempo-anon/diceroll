extends Node

class_name PokerHand

var hand_name: String = "Choice"

var level: int = 1
var base: float = 1
var mult: float = 1

func _init(_hand_name: String, _base: float, _mult: float) -> void:
	hand_name = _hand_name
	base = _base
	mult = _mult
func getName():
	return hand_name
func getBase():
	return base
func getMult():
	return mult
