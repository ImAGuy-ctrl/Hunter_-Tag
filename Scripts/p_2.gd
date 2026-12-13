extends CharacterBody2D

#Refrences Collision
@onready var main_collide: CollisionShape2D = $Main_collide
@onready var slide_collide: CollisionShape2D = $Slide_Collide
@onready var P2: CharacterBody2D = $"."
@onready var get_tagged: RayCast2D = $tagged
@onready var get_tagged_2: RayCast2D = $tagged_2


@onready var can_tag_time: Timer = $"../can_tag"


@onready var timer: Timer = $Timer

@onready var jump_buffer: RayCast2D = $Jump_buffer

@onready var animation: AnimatedSprite2D = $animation


#Handles movement 
const SPEED = 500
const JUMP_VELOCITY = -500
var can_jump = true

#handles dash
var can_slide = true
var slide_facing = 1
var is_slide = false

var can_stand = true

var can_tag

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
		await get_tree().create_timer(1).timeout
		can_stun = true
	else:
		direct_slide()
		sliding()
		jump_dictation()
		jumping()
		smoothment()
		move_and_slide()

#handle basic movment

func jump_dictation():
	if jump_buffer.is_colliding() or is_on_floor():
		can_jump = true
	if not is_on_floor():
		await get_tree().create_timer(0.5).timeout
		can_jump = false
		


func jumping():
	if Input.is_action_just_pressed("P2 up") and can_jump == true:
		velocity.y = JUMP_VELOCITY * 0.5
		can_jump = false
		await  get_tree().create_timer(0.05).timeout
		if Input.is_action_pressed("P2 up"):
			velocity.y = JUMP_VELOCITY * 0.75
			await get_tree().create_timer(0.05).timeout
			if Input.is_action_pressed("P2 up"):
				velocity.y = JUMP_VELOCITY 




func smoothment():
	var direction := Input.get_axis("P2 left", "P2 right")
	if direction and is_slide == false:
		velocity.x = direction * SPEED
		animation.play("run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		animation.play("idle")

#handle slide
func direct_slide():
	if Input.is_action_just_pressed("P2 right") and can_stand:
		slide_facing = 1
		animation.flip_h = false
	else:
		if Input.is_action_just_pressed("P2 left") and can_stand:
			slide_facing = -1
			animation.flip_h = true


func sliding():
	if is_on_floor() and can_slide == true and Input.is_action_just_pressed("P2 down"):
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







func _on_area_2d_3_body_entered(_body: Node2D) -> void:
	if can_stun == true:
		stun = true


func _on_area_2d_2_body_entered(_body: Node2D) -> void:
	if Global.tagged == 2 and Global.can_tag == true:
		Global.tagged = 1
		Global.can_tag = false
		await get_tree().create_timer(0.8).timeout 
		Global.can_tag = true
	elif Global.tagged == 1 and Global.can_tag == true:
		Global.tagged = 2
		Global.can_tag = false
		await get_tree().create_timer(0.8).timeout 
		Global.can_tag = true
