extends Area2D

@export var speed: float = 250.0
@export var target_size: float = 65.0

var is_bad = false
var collected = false


func _ready():
	# 40% Bad Objects
	is_bad = randf() < 0.40

	var folder = "res://obstacles/"

	if is_bad:
		folder = "res://bad_obstacles/"

	var images = []
	var files = DirAccess.get_files_at(folder)

	for file in files:
		if file.ends_with(".png"):
			images.append(folder + file)

	if not images.is_empty():
		$Sprite2D.texture = load(images.pick_random())

		var texture_size = $Sprite2D.texture.get_size()

		var scale_factor = target_size / max(
			texture_size.x,
			texture_size.y
		)

		$Sprite2D.scale = Vector2(
			scale_factor,
			scale_factor
		)

		$Sprite2D.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	else:
		print("Aucune image dans ", folder)
		queue_free()
		return

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	monitoring = true


func _physics_process(delta):
	position.y += speed * delta

	if position.y > get_viewport_rect().size.y + 100:
		queue_free()


func _on_body_entered(body: Node2D):
	if body is CharacterBody2D and not collected:
		collected = true

		if is_bad:
			get_tree().current_scene.game_over()
		else:
			get_tree().current_scene.add_score()

		queue_free()
