extends Node2D
@onready var label: Label = $Label
var trap = preload("res://Scenes/animatable_body_2d.tscn")
var can_trap1 = true
var can_trap2 = true
@onready var p_1: CharacterBody2D = $Players/P1
@onready var p_2: CharacterBody2D = $Players/P2
@onready var game_timer: Timer = $"Game Timer"
@onready var label_2: Label = $Label2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	game_timer.start()
	print("timer start")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	label.text = "P" + str(Global.tagged) + " is it"
	label_2.text = "Time left: " + str(int(game_timer.time_left))
	create_trap1()
	create_trap2()

func create_trap2():
	var instance = trap.instantiate()
	instance.position = p_2.position
	if Input.is_action_just_pressed("P2 trap ") and can_trap2:
		add_child(instance)
		can_trap2 = false
		await get_tree().create_timer(1.5).timeout
		can_trap2 = true

func create_trap1():
	var instance = trap.instantiate()
	instance.position = p_1.position
	if Input.is_action_just_pressed("P1 trap") and can_trap1:
		add_child(instance)
		can_trap1 = false
		await get_tree().create_timer(1.5).timeout
		can_trap1 = true



func _on_game_timer_timeout() -> void:
	print("Game Over")
	get_tree().change_scene_to_file("res://Scenes/victory_screen.tscn")
