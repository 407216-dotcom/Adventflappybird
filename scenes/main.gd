
extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")
const SAVE_PATH = "user://highscore.save"

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var next_icicle_x = 900.0
var icicle_list = []

var score = 0
var high_score = 0
var game_over = false
var can_restart = false

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel
@onready var high_score_label = $UI/HighScoreLabel
@onready var message_label = $UI/MessageLabel


func _ready() -> void:
	player.died.connect(_on_player_died)

	load_high_score()
	update_score_display()


func _process(_delta: float) -> void:
	borders.position.x = player.position.x

	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()


func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)

	add_child(icicles)
	icicle_list.append(icicles)


func _on_scored() -> void:
	score += 1

	if score > high_score:
		high_score = score
		save_high_score()

	update_score_display()


func update_score_display() -> void:
	score_label.text = "Score: " + str(score)
	high_score_label.text = "High Score: " + str(high_score)


func load_high_score() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		high_score = file.get_32()
		file.close()


func save_high_score() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_32(high_score)
	file.close()


func _on_player_died() -> void:
	game_over = true
	message_label.text = "Idc about reindeers, I am not not impressed :(\npress space to try again"
	message_label.show()

	await get_tree().create_timer(0.5).timeout
	can_restart = true
