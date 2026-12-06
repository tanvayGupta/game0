extends Control

@onready var score_label: Label = $ScorePanel/ScoreLabel

func _ready() -> void:
	Global.score_changed.connect(update_score)
	update_score(Global.score)

func update_score(new_score: int) -> void:
	score_label.text = "SCORE  " + str(new_score)
