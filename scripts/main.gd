@tool
extends Node3D
class_name Main

const BOID = preload("res://scenes/boid.tscn")

@export_category("Boids")
@export_tool_button("Generate Boids") var generate_flock = generate
@export var show_debug_mesh:= false
@export var simulated := false
@export var flock: Array[Boid]
@export var boids_count := 5
@export var boid_generation_radius := 5.0
@export var boid_speed := 5.0
@export var boid_rotation_speed := 5.0
@export var boid_min_distance := 5
@export var boid_separation_factor := 1.0
@export var boid_cohesion_factor := 20.0
@export var boid_alignment_factor := 1.0
@export var boids_container: Node3D

@export_category("Environment")
@export_tool_button("Generate Environment") var generate_e = generate_environment

@export var environment_size := 50.0
@export var environment_inner_size := 10.0
@export var poisson_disc_max_tries := 10.0
@export var poisson_disc_max_total_tries := 100.0
@export var poisson_disc_radius := 1.0
@export var poisson_min_size := 1.0
@export var poisson_max_size := 2.0
@export var world_container: Node3D

func _ready():
	generate()

func generate():
	for f in boids_container.get_children():
		f.queue_free()
	flock.clear()
	
	for i in boids_count:
		var nboid := BOID.instantiate() as Boid
		boids_container.add_child(nboid)
		nboid.global_position = Vector3.RIGHT.rotated(Vector3.UP, randf_range(0, TAU)).rotated(Vector3.FORWARD, randf_range(0, TAU)) * boid_generation_radius
		nboid.owner = self
		nboid.main = self
		flock.append(nboid)

func generate_environment():
	for n in world_container.get_children(): n.queue_free()
	var objects = [{"position": Vector3(0, 0, 0), "size": environment_inner_size}]
	var scene_objects = [objects[0]]
	var tries = 0
	while objects.size() > 0:
		var success = true
		tries += 1
		for i in poisson_disc_max_tries:
			var size = randf_range(poisson_min_size, poisson_max_size)
			var radius = poisson_disc_radius + size + objects[0].size
			var nobject = {"position":  objects[0].position + Vector3(randf() * 2.0 - 1.0, randf() * 2.0 - 1.0, randf() * 2.0 - 1.0).normalized() * radius, "size": size}
			for so in scene_objects:
				if nobject.position.distance_to(so.position) > so.size + nobject.size: continue
				success = false
			if success:
				if nobject.position.length() < environment_size:
					objects.append(nobject)
				scene_objects.append(nobject)
				var nsphere = CSGSphere3D.new()
				nsphere.position = nobject.position
				nsphere.use_collision = true
				nsphere.radius = nobject.size
				world_container.add_child(nsphere)
				
		if not success:
			objects.erase(objects[0])
		if tries > poisson_disc_max_total_tries:
			break
			
		print(tries)
		await get_tree().create_timer(0).timeout
	print("DONE")
	#scene_objects.erase(scene_objects[0])
	#for so in scene_objects:
		#var no = CSGSphere3D.new()
		#no.position = so.position
		#no.use_collision = true
		#no.radius = so.size
		#world_container.add_child(no)
