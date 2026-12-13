extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var direction = 1
@onready var right: RayCast2D = $right
@onready var left: RayCast2D = $left


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	move()
	facing()


	move_and_slide()


func facing():
	if right.is_colliding():
		direction = -1
	elif left.is_colliding():
		direction = 1

func move():
	velocity.y = SPEED * direction
