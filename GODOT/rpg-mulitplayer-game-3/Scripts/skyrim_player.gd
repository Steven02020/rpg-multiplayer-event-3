extends ArcadePlayer
@export var lock: Node3D
@export var pick: Node3D
@export var pick_working_range: float = 10.0

var angle: float = 0.0
var solution_angle: float = 0.0
const angle_range = 270.0

var lock_progress : float = 0.0

var movementInput := {"left": false, "right": false, "up": false, "down": false}
var steer: bool

func _reset_game():
	solution_angle = randf_range(-angle_range/2.0, angle_range/2.0 - pick_working_range)
	#solution_angle = 0.0
	angle = 0.0
	lock_progress = 0.0

func on_arcade_interact(isPlaying: bool):
	_reset_game()
	steer = isPlaying
	if isPlaying:
		MouseCapture.tryCapture()



func _ready() -> void:
	MouseCapture.tryCapture()

var progress_lock = false

func handle_input(event: InputEvent) -> void:
	if MouseCapture.captureOnInput(event):
		return
	if not progress_lock and lock_progress <= 0.0 and event is InputEventMouseMotion and MouseCapture.canLook():
		var sensitivity := Settings.mouseSensitivity * 0.08
		angle += event.relative.x * sensitivity
		if angle > angle_range/2.0:
			angle = angle_range/2.0
		elif angle < -angle_range/2.0:
			angle = -angle_range/2.0


func _physics_process(delta: float) -> void:
	progress_lock = false
	if steer:
		for action in movementInput:
			if Input.is_action_pressed(action):
				progress_lock = true
				break
	
	var rot_speed: float = delta * 100.0
	var lock_allowance: float = pick_working_range * 4.3
	var max_lock_progress = 0.03
	if angle < solution_angle and angle > solution_angle - lock_allowance :
		max_lock_progress = 1.0 - (solution_angle - angle) / lock_allowance
	elif angle > solution_angle + pick_working_range and angle < solution_angle + pick_working_range + lock_allowance:
		max_lock_progress = 1.0 - (angle - (solution_angle + pick_working_range)) / lock_allowance
	elif angle >= solution_angle and angle <= solution_angle + pick_working_range:
		max_lock_progress = 1.01
		

	if progress_lock:
		lock_progress = minf(max_lock_progress * 90.0, lock_progress + rot_speed)
		if lock_progress > 90.0:
			_reset_game()
	else:
		if lock_progress > 0.0:
			lock_progress -= rot_speed
	pick.rotation_degrees.z = -angle
	lock.rotation_degrees.z = lock_progress
	
