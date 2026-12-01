package main

import rl "vendor:raylib"
import "core:fmt"

EnemyMovementData :: struct
{
	position : [2]f32,
	speed: f32,
	direction : [2]f32,
}

EnemyCollisionData::struct
{
	HitBox : rl.Rectangle
}

EnemySpriteData::struct
{
	size : [2]f32,
	offset : [2]f32,
	color: rl.Color,
}

enemy_sprite : EnemySpriteData
enemy_move : EnemyMovementData
enemy_collision: EnemyCollisionData
enemy_start_position :[2]f32 = {420, 100}

enemy_health_data : HealthSystemData

init_enemy::proc()
{
	enemy_move.position = enemy_start_position

	//Collision
	update_enemy_collision_position()
	enemy_collision.HitBox.width = 32
	enemy_collision.HitBox.height = 32

	//sprite
	enemy_sprite.size = {32,32}
	enemy_sprite.offset = player_sprite.size / 2
	enemy_sprite.color = rl.RED

	enemy_health_data.max_health = 100

	init_health(&enemy_health_data)
}

update_enemy_collision_position::proc()
{
	enemy_collision.HitBox.x = enemy_move.position.x
	enemy_collision.HitBox.y = enemy_move.position.y

}

check_enemy_collision::proc()
{
	for &bullet in bullet_player_pool
	{
		if bullet.active == true
		{
			circle_center: rl.Vector2 = {bullet.movement_data.position.x, bullet.movement_data.position.y}
			if rl.CheckCollisionCircleRec(circle_center, bullet_test_collision.radius,enemy_collision.HitBox) == true
			{
				remove_bullet(bullet_player_pool[:],bullet.index)
				fmt.println("Enemy touched")
				update_health(&enemy_health_data, -10)
			}
		}
	}
}

draw_enemy::proc()
{

	health_str : cstring = fmt.ctprintf("health %v", enemy_health_data.current_health)

	rl.DrawText(health_str,i32(enemy_move.position.x),i32(enemy_move.position.y - 30), 10, rl.WHITE)

	draw_position :  [2] f32 = enemy_move.position - enemy_sprite.offset
	rl.DrawRectangleV(draw_position ,enemy_sprite.size,enemy_sprite.color)
	rl.DrawPixelV(enemy_move.position, rl.GREEN)
}
