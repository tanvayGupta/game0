extends Node

signal score_changed(new_score: int)

var score: int = 0
var hitZonerelative : float = 0.75
var bpm: float = 0.0
var tileHeight: float = 0.0
var tileWidth: float = 0.0
var lane_cooldown: float = 0.85
var speedCoefficient: float = 6.7

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)

func reset_score() -> void:
	score = 0
	score_changed.emit(score)
