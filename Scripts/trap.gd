extends AnimatableBody2D
@onready var stun_box: CollisionShape2D = $stun_box
@onready var spike_trap: AnimatableBody2D = $"."

var can_trap

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
		await get_tree().create_timer(1).timeout
		can_trap = true



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_area_2d_body_entered(_body: Node2D) -> void:
	if can_trap:
		stun_box.call_deferred("set","disabled", false)
		await get_tree().create_timer(1).timeout
		spike_trap.queue_free()
