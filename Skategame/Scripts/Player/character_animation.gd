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
	var ref_basis    : Basis = char_controller.global_basis
	var target_basis : Basis = Char.global_basis
	
	var ref_up : Vector3 = ref_basis.y
	var new_up : Vector3 = target_basis.y
	new_up = new_up.slerp(ref_up, _delta * _speed).normalized()
	var forward : Vector3 = ref_basis.z.normalized()
	var right   : Vector3 = forward.cross(-new_up).normalized()
	forward = right.cross(-new_up).normalized()

	var new_basis : Basis = Basis(right, new_up, -forward)
	var new_transform : Transform3D = char_controller.transform
	new_transform.basis =  new_basis
	Char.global_transform = new_transform
	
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
