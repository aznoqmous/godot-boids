@tool
extends Node3D
class_name Boid

var main: Main

@export var direction : Vector3
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var csg_cylinder_3d: CSGCylinder3D = $CSGCylinder3D

func _ready():
	
	direction = Vector3.RIGHT.rotated(Vector3.UP, randf_range(0, TAU)).rotated(Vector3.LEFT, randf_range(0, TAU))
	look_at(position + direction)
	
func _process(delta):
	#look_at(direction)

	if not main: return;
	if Engine.is_editor_hint() and not main.simulated: return;
	rotation = direction
	
	## DECOMPOSED
	#var alignment = get_alignment()
	#var center_mass = get_center_mass()
	#var separation = get_separation()
	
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
	
	var target_direction = separation * main.boid_separation_factor+ (center_mass - position).normalized() * main.boid_cohesion_factor+ alignment.normalized() * main.boid_alignment_factor
	
	## RAYCAST
	#ray_cast_3d.force_raycast_update()
	##csg_cylinder_3d.material.set("albedo_color", Color.WHITE)
	#if ray_cast_3d.is_colliding():
		#var collider = ray_cast_3d.get_collider()
		#target_direction = collider.position - position
	csg_cylinder_3d.material.set("albedo_color", Color.from_hsv(count / 20.0, 0.7, count / 3.0))
	#
	var dir = Quaternion.from_euler(direction)
	var target = Quaternion.from_euler(target_direction)
	direction = dir.slerp(target, delta * main.boid_rotation_speed).get_euler().normalized()
	look_at(position + direction)
	position += direction * main.boid_speed * delta
	
	
func get_separation():
	var separation = Vector3.ZERO
	var count = 0
	for f in main.flock:
		if f == self: continue
		if f.position.distance_to(position) > main.boid_min_distance: continue
		count += 1
		separation += (position - f.position) / position.distance_to(f.position)
	if count == 0: return Vector3.ZERO
	return separation / count
	

func get_alignment():
	var alignment = Vector3.ZERO
	var count = 0
	for f in main.flock:
		if f == self: continue
		if f.position.distance_to(position) > main.boid_min_distance: continue
		#if f == self: continue;
		count += 1
		alignment += f.direction
	if count == 0: return Vector3.ZERO
	return alignment / count

func get_center_mass():
	var center = Vector3.ZERO
	var count = 0
	for f in main.flock:
		if f == self: continue
		if f.position.distance_to(position) > main.boid_min_distance: continue
		center += f.position
		count += 1
	if count == 0: return Vector3.ZERO
	return center / count
