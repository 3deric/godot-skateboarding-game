class_name CharacterPathFollow
extends Node

@onready var path_3d: Path3D = $Path3D
@onready var path_follow_3d: PathFollow3D = $Path3D/PathFollow3D

var path : Path3D = null
var path_closed : bool = false
var path_length : float = 0.0
var path_dir : int = 0
var path_offset : float = 0.0
var path_vel : float = 0.0

func set_path(_path : Path3D) -> void:
	path = _path
	
func set_offset(_delta : float) -> void:
	path_offset = path_vel * _delta
