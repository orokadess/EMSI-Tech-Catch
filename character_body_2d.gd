extends CharacterBody2D

var speed = 200

func _ready():
	var screen = get_viewport_rect().size
	position.x = screen.x / 2
	position.y = screen.y - 70

func _physics_process(_delta):
	var direction = Input.get_axis("ui_left", "ui_right")

	velocity.x = direction * speed
	velocity.y = 0

	if direction != 0:
		$AnimatedSprite2D.play("walk")
		$AnimatedSprite2D.flip_h = direction < 0
	else:
		$AnimatedSprite2D.play("idle")

	move_and_slide()

	var screen = get_viewport_rect().size
	position.x = clamp(position.x, 40, screen.x - 40)
	position.y = screen.y - 70
