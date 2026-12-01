package main

import "core:c"
import rl "vendor:raylib"


CircleCollider :: struct
{
	center : [2]f32,
	radius : f32,
	debug_color : rl.Color
}

collider_active : [dynamic]rl.Rectangle

update_all_collisions :: proc()
{
	if len(collider_active) <=0
	{
		return
	}

	for &col in collider_active
	{
		//for
		//rl.CheckCollisionRecs(col)
	}
}

//draw_collision::proc(rec)
