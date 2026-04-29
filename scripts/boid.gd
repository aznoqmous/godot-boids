@tool
extends Node3D
class_name Boid

var main: Main

@export var direction : Vector3
@export var raycasts_count:= 6
@onready var csg_cylinder_3d: CSGCylinder3D = $DebugMesh
@onready var ray_casts_container: Node3D = $RayCastsContainer
@onready var debug_mesh: CSGCylinder3D = $DebugMesh
@onready var fish_mesh: Node3D = $FishMesh

@export_tool_button("Generate RayCasts") var generate = generate_raycasts

var raycasts : Array[RayCast3D]

func _ready():
	
	direction = Vector3.RIGHT.rotated(Vector3.UP, randf_range(0, TAU)).rotated(Vector3.LEFT, randf_range(0, TAU))
	look_at(position + direction)
	generate_raycasts()

func generate_raycasts():
	for r in ray_casts_container.get_children():
		r.queue_free()
	raycasts.clear()
	
	for i in raycasts_count:
		var nr = RayCast3D.new()
		nr.target_position = Vector3(5, 0, -10)
		nr.rotate_z(i / float(raycasts_count) * TAU)
		nr.hit_from_inside = true
		nr.collide_with_areas = true
		raycasts.append(nr)
		ray_casts_container.add_child(nr)
		nr.owner = get_tree().edited_scene_root

func _process(delta):
	if not main: return;
	debug_mesh.set_visible(main.show_debug_mesh)
	fish_mesh.set_visible(not main.show_debug_mesh)
	if Engine.is_editor_hint() and not main.simulated: 
		csg_cylinder_3d.material.set("albedo_color", Color.WHITE)
		for r in raycasts:
			r.force_raycast_update()
			if r.is_colliding():
				csg_cylinder_3d.material.set("albedo_color", Color.RED)
		return;
	
	## UNITED
	var separation = Vector3.ZERO
	var alignment = Vector3.ZERO
	var center_mass = Vector3.ZERO
	var count = 0
	for f in main.flock:
		if f == self: continue
		if f.position.distance_to(position) > main.boid_min_distance: continue
		count += 1
		separation += (position - f.position) / position.distance_to(f.position)
		alignment += f.direction
		center_mass += f.position
	
	if count != 0:
		separation = separation / count
		alignment = alignment / count
		center_mass = center_mass / count
	else:
		separation = Vector3.ZERO
		alignment = Vector3.ZERO
		center_mass = Vector3.ZERO
	
	var target_direction = separation * main.boid_separation_factor + (center_mass - position).normalized() * main.boid_cohesion_factor + alignment.normalized() * main.boid_alignment_factor
	
	var obstacle_position := Vector3.ZERO
	csg_cylinder_3d.material.set("albedo_color", Color.from_hsv(count / 20.0, 0.7, count / 3.0))
	for r in raycasts:
		r.force_raycast_update()
		if r.is_colliding():
			var point = r.get_collision_point() - global_position
			obstacle_position += point / point.length() / point.length()
			csg_cylinder_3d.material.set("albedo_color", Color.RED)
	
	
	if obstacle_position.length():
		target_direction = obstacle_position.rotated(direction, PI)
	
	var dir = Quaternion.from_euler(direction)
	var target = Quaternion.from_euler(target_direction)
	direction = dir.slerp(target, delta * main.boid_rotation_speed).get_euler().normalized()
	look_at(position + direction)
	position += direction * main.boid_speed * delta
	