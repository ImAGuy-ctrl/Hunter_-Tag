extends CharacterBody2D

#Refrences Collision
@onready var main_collide: CollisionShape2D = $Main_collide
@onready var slide_collide: CollisionShape2D = $Slide_Collide
@onready var P2: CharacterBody2D = $"."

@onready var animation: AnimatedSprite2D = $animation

@onready var timer: Timer = $Timer

@onready var jump_buffer: RayCast2D = $Jump_buffer
@onready var get_tagged: RayCast2D = $get_tagged

@onready var get_tagged_2: RayCast2D = $get_tagged_2



#Handles movement 
const SPEED = 500
const JUMP_VELOCITY = -500
var can_jump = true

#handles dash
var can_slide = true
var slide_facing = 1
var is_slide = false

var can_stand = true

var can_trap = true
#Handle stun
var stun = false
var can_stun = true

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if stun:
		can_stun = false
		await get_tree().create_timer(3).timeout
		stun = false
		await get_tree().create_timer(0.5).timeout
		can_stun = true
	else:
		direct_slide()
		sliding()
		jump_dictation()
		jumping()
		smoothment()
		move_and_slide()

		#is_tagger()
#handle basic movment

func jump_dictation():
	if jump_buffer.is_colliding() or is_on_floor():
		can_jump = true
	if not is_on_floor():
		await get_tree().create_timer(0.5).timeout
		can_jump = false
		


func jumping():
	if Input.is_action_just_pressed("P1 up") and can_jump == true:
		velocity.y = JUMP_VELOCITY * 0.5
		can_jump = false
		await  get_tree().create_timer(0.05).timeout
		if Input.is_action_pressed("P1 up"):
			velocity.y = JUMP_VELOCITY * 0.75
			await get_tree().create_timer(0.05).timeout
			if Input.is_action_pressed("P1 up"):
				velocity.y = JUMP_VELOCITY 

func is_tagger():
	if Global.tagged == 1 and Global.can_tag == true and (get_tagged.is_colliding() or get_tagged_2.is_colliding()):
		Global.tagged = 2
		Global.can_tag = false
		await get_tree().create_timer(0.8).timeout 
		Global.can_tag = true

func smoothment():
	var direction := Input.get_axis("P1 left", "P1 right")
	if direction and is_slide == false:
		velocity.x = direction * SPEED
		animation.play("run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

#handle slide
func direct_slide():
	if Input.is_action_just_pressed("P1 right") and can_stand:
		slide_facing = 1
		get_tagged.enabled = true
		get_tagged_2.enabled = false
		animation.flip_h = false

	else:
		if Input.is_action_just_pressed("P1 left") and can_stand:
			slide_facing = -1
			get_tagged.enabled = false
			get_tagged_2.enabled = true
			animation.flip_h = true

func sliding():
	if is_on_floor() and can_slide == true and Input.is_action_just_pressed("P1 down"):
		can_slide = false
		velocity.x = slide_facing * SPEED * 8
		is_slide = true
		#swaps Hit boxes
		main_collide.call_deferred("set","disabled", true)
		slide_collide.call_deferred("set","disabled", false)
		animation.play("slide")
		timer.start(0.15)
		



#Sgnals
func _on_area_2d_body_entered(_body: Node2D) -> void:
	can_stand = false


func _on_area_2d_body_exited(_body: Node2D) -> void:
	can_stand = true

# Stops softlock
func _on_timer_timeout() -> void:
		if can_stand == false:
			position.x += 10 * slide_facing
			timer.start(0.00005)
		else:
			animation.play("idle")
			is_slide = false
			slide_collide.call_deferred("set","disabled", true)
			main_collide.call_deferred("set","disabled", false)

			await get_tree().create_timer(1).timeout
			can_slide = true




func _on_stun_body_entered(_body: Node2D) -> void:
	if can_stun == true:
		stun = true
