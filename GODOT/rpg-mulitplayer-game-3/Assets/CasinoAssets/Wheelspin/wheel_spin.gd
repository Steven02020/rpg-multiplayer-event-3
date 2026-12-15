class_name Wheelspin
extends Area3D



@export_group("Tokens")
@export_range(0, 1000000, 1) var tokenCost: int = 2

@export_group("Spinning")
@export var minRotateSpeed : int = 10
@export var maxRotateSpeed : int = 20
@export var slowingRotationMultiplayer = 1 #0.3

@export_group("Reward")
@export var yellowReward = 1 #najlepiej żeby się w pełni nie zwracało
@export var greenReward = 5

var currentRotationSpeed = 0
var isSpinning : bool = false
var wheelspin : Node3D

# Called when the node enters the scene tree for the first time.
func _ready():
	isSpinning = false
	wheelspin = $wheelspin.getSpinner()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	wheelspin.rotation.x += currentRotationSpeed * delta
	wheelspin.rotation.y = deg_to_rad(90)
	wheelspin.rotation.z = deg_to_rad(90)
	
	currentRotationSpeed -= currentRotationSpeed * slowingRotationMultiplayer * delta
	if currentRotationSpeed == 0:
		return
	if currentRotationSpeed < 0.1:
		currentRotationSpeed = 0
		isSpinning = false
		getResult()

func spin():
	isSpinning = true
	currentRotationSpeed = randi_range(minRotateSpeed, maxRotateSpeed)
	TokenManager.try_spend_tokens(tokenCost)

func getInteractionText() -> String:
	if isSpinning:
		return "Wait for result"
	if tokenCost == 0:
		return "[E] Play (free)"
	if not TokenManager.can_afford(tokenCost):
		return "Not enough tokens (%d required)" % tokenCost
	var token_word := "token" if tokenCost == 1 else "tokens"
	return "[E] Play (%d %s)" % [tokenCost, token_word]

func getIsSpinning():
	return isSpinning

func getResult():
	var wheelRotation = rad_to_deg(wheelspin.rotation.x)
	wheelRotation = fposmod(wheelRotation, 360)
	var triangle = int(floor(wheelRotation / 11.25))
	print(triangle)
	#if(triangle % 2 == 0):
	#	pass
	if(triangle % 4 == 1):
		TokenManager.add_tokens(greenReward)
	if(triangle % 4 == 3):
		TokenManager.add_tokens(yellowReward)
	
	
