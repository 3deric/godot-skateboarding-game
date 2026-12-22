@tool
extends EditorScenePostImport

const OFFSET : float = 0.05
const PATH_INTERVAL : float = 0.25
const TANGENT_SAMPLE : float = 0.01 # AI GENERATED

func _post_import(scene):
	var nodes : Array = scene.get_children()
	for node in nodes:
		if node.name.split('_')[1] == 'Col':
			setup_static_body(node)
			
		if node.name.split('_')[1] == 'Rail':
			setup_rail(node, scene)
	return scene

func setup_static_body(node : Node3D) -> void:
	var name = node.name
	match name.split('_')[2]:
		'Floor':
			node.add_to_group('floor', true)
		'Wall':
			node.add_to_group('wall', true)
		'Pipe':
			node.add_to_group('pipe', true)
			
func setup_rail(node : Node3D, scene : Node3D) -> void:
	var parent : Node = node.get_parent()
	var name = node.name
	var _csg: CSGPolygon3D = CSGPolygon3D.new()
	var _mesh = node.get_mesh()
	var _mesh_arrays = _mesh.surface_get_arrays(0)
	var _path : Path3D = Path3D.new()
	var _curve: Curve3D = Curve3D.new()
	for i : int in len(_mesh_arrays[0]):
		#add points with parent offset
		var _pos : Vector3 = _mesh_arrays[0][i]
		var _t : Transform3D = parent.transform.affine_inverse()
		_pos *= _t
		_curve.add_point(_pos)

	# AI GENERATED: Calculate curve tilt from Blender vertex colours
	for i : int in range(_curve.point_count):
		var _up : Vector3 = _get_point_normal(i, _mesh_arrays)
		var _offset : float = _curve.get_closest_offset(_curve.get_point_position(i))
		# Calculate actual tangent
		var _p1 : Vector3 = _curve.sample_baked(maxf(0.0, _offset - TANGENT_SAMPLE))
		var _p2 : Vector3 = _curve.sample_baked(_offset + TANGENT_SAMPLE)
		var _tangent : Vector3 = (_p2 - _p1).normalized()
		# Get default curve frame
		var _frame : Transform3D = _curve.sample_baked_with_rotation(_offset, true, true)
		var _reference_up : Vector3 = _frame.basis.y.normalized()
		# Project upvector onto plane perpendicular to tangent
		_up = (_up - _tangent * _up.dot(_tangent)).normalized()
		# Calculate signed tilt
		var _angle : float = atan2(_tangent.dot(_reference_up.cross(_up)),_reference_up.dot(_up))
		_curve.set_point_tilt(i, _angle)
		
	if name.split('_')[2] == 'Closed':
		_curve.closed = true
		
	# add path and csg to the scene
	_path.curve = _curve
	parent.add_child(_path)
	_path.owner = scene
	_path.name = name + "_Path"
	_path.add_child(_csg)
	_csg.owner = scene
	_csg.name = name + "_CSG"

	#offset _path to the scene orgin
	#_path.global_position = Vector3.ZERO
	#_path.global_rotation = Vector3.ZERO
	
	#center extruded _path and change thickness
	_csg.mode = CSGPolygon3D.MODE_PATH
	_csg.path_interval = PATH_INTERVAL
	_csg.path_node = _csg.get_path_to(_path)
	_csg.polygon = PackedVector2Array([
		Vector2(-OFFSET/2, -OFFSET/2),
		Vector2(-OFFSET/2, OFFSET/2),
		Vector2(OFFSET/2, OFFSET/2),
		Vector2(OFFSET/2, -OFFSET/2),
		])
	#add _csg to rampRail group
	_csg.add_to_group('rampRail', true)
	#enable collision
	_csg.use_collision = true
	# ignore the transform of the parent
	_csg.top_level = true
	#set collision layer
	_csg.set_collision_layer_value(1,false)
	_csg.set_collision_layer_value(4,true)
	#turn off shadow casting
	_csg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	#set material
	_csg.material = load('res://Assets/Materials/M_path.tres')
	#_csg.set_script(load('res://Scripts/Editor/rail_init.gd'))

# AI GENERATED: Decode Blender vertex colours into Godot upvectors
func _get_point_normal(i : int, mesh_arrays) -> Vector3:
	var color : Color = mesh_arrays[Mesh.ARRAY_COLOR][i]
	var up : Vector3 = Vector3(color.r, color.g, color.b)
	up = up * 2.0 - Vector3.ONE
	# Blender -> Godot coordinate conversion
	up = Vector3(up.x, up.z, -up.y)
	return up.normalized()
