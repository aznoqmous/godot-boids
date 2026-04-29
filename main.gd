@tool
extends Node3D
class_name Main

const BOID = preload("res://boid.tscn")

@export var flock: Array[Boid]
@export var boids_count := 5
@export_tool_button("Generate") var generate_flock = generate
@export var simulated := false
@export var boid_speed := 5.0
@export var boid_rotation_speed := 5.0
@export var boid_min_distance := 5
@export var boid_separation_factor := 1.0
@export var boid_cohesion_factor := 20.0
@export var boid_alignment_factor := 1.0

@export var boids_container: Node3D

func _ready():
	generate()
	
func generate():
	for f in flock:
		f.queue_free()
	flock.clear()
	
	for i in boids_count:
		var nboid := BOID.instantiate() as Boid
		boids_container.add_child(nboid)
		nboid.global_position = Vector3.RIGHT.rotated(Vector3.UP, randf_range(0, TAU)).rotated(Vector3.FORWARD, randf_range(0, TAU)) * 50
		nboid.owner = self
		nboid.main = self
		flock.append(nboid)
