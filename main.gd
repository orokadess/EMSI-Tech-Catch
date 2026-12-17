extends Node2D

var obstacle_scene = preload("res://obstacle.tscn")

var score = 0
var target_score = 20
var lives = 3
var best_score = 0
var game_finished = false

const SAVE_PATH = "user://best_score.save"

var final_score_label: Label
var result_best_label: Label

@onready var panel = $HUD/ResultPanel
@onready var title_label = $HUD/ResultPanel/TitleLabel
@onready var restart_button = $HUD/ResultPanel/RestartButton


func _ready():
	get_tree().paused = false

	load_best_score()
	setup_result_panel()

	panel.hide()

	if not restart_button.pressed.is_connected(_on_restart_button_pressed):
		restart_button.pressed.connect(_on_restart_button_pressed)

	if not $ObstacleTimer.timeout.is_connected(spawn_obstacle):
		$ObstacleTimer.timeout.connect(spawn_obstacle)

	update_score()
	update_lives()
	update_best_score()

	$ObstacleTimer.start()


func spawn_obstacle():
	if game_finished:
		return

	var obstacle = obstacle_scene.instantiate()

	obstacle.position = Vector2(
		randf_range(40, get_viewport_rect().size.x - 40),
		-50
	)

	add_child(obstacle)


func add_score():
	if game_finished:
		return

	score += 1
	update_score()

	if score >= target_score:
		finish_game(true)


func game_over():
	if game_finished:
		return

	lives -= 1
	update_lives()

	if lives <= 0:
		finish_game(false)


func update_score():
	$HUD/ScoreLabel.text = "Score: " + str(score) + " / " + str(target_score)


func update_lives():
	$HUD/LivesLabel.text = "Lives: " + "♥ ".repeat(lives) + "♡ ".repeat(3 - lives)
	$HUD/LivesLabel.add_theme_color_override("font_color", Color("#FF4545"))
	$HUD/LivesLabel.add_theme_font_size_override("font_size", 30)


func update_best_score():
	$HUD/BestScoreLabel.text = "Best Score: " + str(best_score)


func finish_game(won: bool):
	game_finished = true
	$ObstacleTimer.stop()

	if score > best_score:
		best_score = score
		save_best_score()

	update_best_score()

	if won:
		title_label.text = "YOU WIN!"
		title_label.add_theme_color_override("font_color", Color("#76E69A"))
	else:
		title_label.text = "GAME OVER"
		title_label.add_theme_color_override("font_color", Color("#FF6464"))

	final_score_label.text = "Final Score: " + str(score) + " / " + str(target_score)
	result_best_label.text = "Best Score: " + str(best_score)

	$HUD/ScoreLabel.hide()
	$HUD/LivesLabel.hide()
	$HUD/BestScoreLabel.hide()

	panel.show()
	restart_button.show()

	get_tree().paused = true


func setup_result_panel():
	# Design du panel
	var style = StyleBoxFlat.new()

	style.bg_color = Color("#14251C")
	style.border_color = Color("#4CAF50")
	style.set_border_width_all(4)

	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.size = Vector2(420, 320)
	panel.position = (get_viewport_rect().size - panel.size) / 2
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel.z_index = 10

	# Titre
	title_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	title_label.position = Vector2(0, 25)
	title_label.size = Vector2(420, 60)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 40)
	title_label.show()

	# Score final
	final_score_label = Label.new()
	panel.add_child(final_score_label)

	final_score_label.position = Vector2(0, 105)
	final_score_label.size = Vector2(420, 50)
	final_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_score_label.add_theme_font_size_override("font_size", 30)
	final_score_label.add_theme_color_override("font_color", Color.WHITE)

	# Best Score
	result_best_label = Label.new()
	panel.add_child(result_best_label)

	result_best_label.position = Vector2(0, 165)
	result_best_label.size = Vector2(420, 40)
	result_best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_best_label.add_theme_font_size_override("font_size", 24)
	result_best_label.add_theme_color_override("font_color", Color("#FFD166"))

	# Restart Button
	restart_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	restart_button.position = Vector2(110, 240)
	restart_button.size = Vector2(200, 55)
	restart_button.text = "PLAY AGAIN"
	restart_button.add_theme_font_size_override("font_size", 24)
	restart_button.process_mode = Node.PROCESS_MODE_ALWAYS

	var button_style = StyleBoxFlat.new()
	button_style.bg_color = Color("#347C49")
	button_style.border_color = Color("#79B98B")
	button_style.set_border_width_all(3)

	restart_button.add_theme_stylebox_override("normal", button_style)

	var hover_style = button_style.duplicate()
	hover_style.bg_color = Color("#459E60")

	restart_button.add_theme_stylebox_override("hover", hover_style)


func _on_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()


func save_best_score():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file != null:
		file.store_32(best_score)
		file.close()


func load_best_score():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)

		if file != null:
			best_score = file.get_32()
			file.close()
