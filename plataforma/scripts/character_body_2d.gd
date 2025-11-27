extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var camera_2d: Camera2D = $Camera2D

var vidas = 3

@export var SPEED = 250.0
@export var JUMP_VELOCITY = -410.0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction:
		animated_sprite_2d.play("default")
		velocity.x = direction * SPEED
		
		# --- PARTE NOVA: VIRAR O PERSONAGEM ---
		if direction < 0:
			animated_sprite_2d.flip_h = true # Vira para a esquerda
		elif direction > 0:
			animated_sprite_2d.flip_h = false # Vira para a direita (normal)
		# --------------------------------------
		
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	
	if position.y > 400:
		vidas -= 1
		get_tree().reload_current_scene()
		if vidas == 0:
			print("morri")


func _on_hit_box_area_entered(area: Area2D) -> void:
	print(area)
	area.get_parent().queue_free()
