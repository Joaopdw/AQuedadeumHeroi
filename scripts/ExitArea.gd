extends Area2D
 
@export_file("*.tscn") var target_scene:    String  = ""
@export var            spawn_marker_name:   String  = ""
@export var            spawn_position:      Vector2 = Vector2.ZERO
 
var _transitioning: bool = false
 
func _ready() -> void:
	body_entered.connect(_on_body_entered)
 
func _on_body_entered(body: Node2D) -> void:
	if _transitioning or not body.is_in_group("player"):
		return
 
	var scene_path := target_scene
	if scene_path.begins_with("uid://"):
		scene_path = ResourceUID.get_id_path(ResourceUID.text_to_id(scene_path))
 
	if scene_path == "":
		push_warning("ExitArea: target_scene não definido em %s" % name)
		return
 
	_transitioning = true
	SceneTransition.go_to(scene_path, spawn_position, spawn_marker_name)
 
