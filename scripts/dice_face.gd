extends Resource

class_name DiceFace

@export var diceFaceValue: diceData.FaceValue
@export var diceFaceType: diceData.FaceType

func _init(dfv=diceData.FaceValue.ONE, dft=diceData.FaceType.NONE):
	diceFaceValue = dfv
	diceFaceType = dft

func getFaceValue():
	return diceFaceValue
func getFaceType():
	return diceFaceType
