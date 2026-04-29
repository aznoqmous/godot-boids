# Boids / Poisson Disc Sampling / Reaction Diffusion
![](./full.gif)

Tiny scene with **Boids** that avoid obstacles, 3D **Poisson Disc Sampling** generated obstacles, and a **Reaction Diffusion** texture shader.

## Boids 
**Boids** avoid obstacles using their own 6 rotated raycasts.

Here we see boids in action in this debug view bellow. Colored boids have lots of friends in range, dark boids have 0 friend.

![](./boids.gif)
[Single Boid Code](./scripts/boid.gd) 


## Poisson Disc Sampling
Obstacles are generated using **Poisson Disc Sampling** in 3D space.

![](./poisson.gif)

[Poisson Disc Sampling Code *(line 50)*](./scripts/main.gd) 

## Reaction Diffusion
Using a Godot **Subviewport**, we are able to produce a render texture that we will feed back into our shader. This way, we can read previous state and write to the next easily. 

![](./reaction-diffusion.gif)

[Reaction Diffusion Shader Code](./shaders/rd.gdshader)  
