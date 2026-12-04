class_name CharacterAnimation
extends Node

#controls the animtree of the Char_Controller
@onready var anim_tree: AnimationTree = %AnimationTree
@onready var Char : Node3D = $"../../Character_Visual"
@onready var Char_Input : CharacterInput = $"../Char_Input"
@onready var skeleton_3d: Skeleton3D = $"../../Character_Visual/Char_Skeleton/Skeleton3D"
@onready var body_mesh : MeshInstance3D = $"../../Character_Visual/Char_Skeleton/Skeleton3D/char_body"

var anim_blend : Vector2 = Vector2.ZERO #blendvector for animations
var ANIM_INTERP_SPEED : float = 5.0 #interpolation speed between anim states
var vis_up : Vector3 = Vector3.UP

var trick_anim : bool = false #false if first trick animation is used, true if second
var trick0 : AnimationNode
var trick1 : AnimationNode

func init(is_playing : bool) -> void:
	reset()
	skeleton_3d.show_rest_only = false
	var playback : AnimationNodeStateMachinePlayback = anim_tree.get("parameters/playback")
	playback.start("Start")
	body_mesh.set_blend_shape_value(2,0.3) # smile
	body_mesh.set_blend_shape_value(3,0) # blink
	trick0 = anim_tree.tree_root.get_node("Trick0")
	trick1 = anim_tree.tree_root.get_node("Trick1")
	if !is_playing:
		anim_tree.set('parameters/conditions/is_setup', true)
	
func _process(delta: float) -> void:
	var _input = Char_Input.input
	anim_blend = anim_blend.lerp(Vector2(_input.x, _input.y), delta * ANIM_INTERP_SPEED)	
		
func reset():
	anim_tree.set('parameters/conditions/is_setup', false)
	anim_tree.set('parameters/conditions/is_riding', false)
	anim_tree.set('parameters/conditions/is_stopped', false)
	anim_tree.set('parameters/conditions/is_trick0', false)
	anim_tree.set('parameters/conditions/is_trick1', false)	

func set_vis_balance(state : int, balance_angle : float) -> void:
	if state == 0:
		var current_rotation  = skeleton_3d.rotation
		skeleton_3d.rotation = Vector3(current_rotation.x, current_rotation.y, -balance_angle * 0.5)
	elif state == 1:
		var current_rotation = skeleton_3d.rotation
		skeleton_3d.rotation = Vector3(-balance_angle * 0.5, current_rotation.y, current_rotation.z)
	else:
		skeleton_3d.rotation = Vector3(0,0,0)
		
func reset_vis_balance() -> void:
	skeleton_3d.rotation = Vector3(0,0,0)	
		
func set_vis_transform(char_controller : CharacterController, _delta, _speed) -> void:
	# interpolates only the visual upvector
	var target_basis = char_controller.global_transform.basis
	var current_basis = Char.global_transform.basis
	# interpolate upvector only
	var new_up = current_basis.y.slerp(target_basis.y, _delta * _speed).normalized()
	# construct a new basis
	var new_forward = target_basis.z
	var new_right = new_up.cross(new_forward).normalized()
	new_forward = new_right.cross(new_up).normalized()
	# apply only the smoothed upvector rotation, but keep the position
	Char.global_transform.basis = Basis(new_right, new_up, new_forward)
	Char.global_position = char_controller.global_position

func reset_vis_transform(_transform : Transform3D) -> void:
	Char.global_transform = _transform

func animation_handler_ground_pipe(_delta : float, _velocity : Vector3):
	if _velocity.length() > 0.05:
		anim_tree.set('parameters/conditions/is_riding', true)
		anim_tree.set('parameters/conditions/is_stopped', false)
	else:
		anim_tree.set('parameters/conditions/is_riding', false)
		anim_tree.set('parameters/conditions/is_stopped', true)
	anim_tree.set('parameters/Ground/blend_position', anim_blend)
	anim_tree.set('parameters/conditions/is_trick0', false)
	anim_tree.set('parameters/conditions/is_trick1', false)	
	
func set_trick_animation(animation: String) -> void:
	anim_tree.set('parameters/conditions/is_riding', false)
	anim_tree.set('parameters/conditions/is_stopped', false)
	if !trick_anim:
		trick_anim = true
		trick0.animation = animation
		anim_tree.set('parameters/conditions/is_trick0',true)
		anim_tree.set('parameters/conditions/is_trick1',false)
	else:
		trick_anim = false
		trick1.animation = animation
		anim_tree.set('parameters/conditions/is_trick0',false)
		anim_tree.set('parameters/conditions/is_trick1',true)
	print(animation)
