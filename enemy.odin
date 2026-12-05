package main

import rl "vendor:raylib"
import "core:fmt"


EnemyBehaviourState ::enum {NONE, IDLE, MOVE, SHOOT}

EnemyBehaviourStateData :: struct
{
	current_state: EnemyBehaviourState
}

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
	color_invulnerable : rl.Color
}

EnemyData :: struct
{
	health_system_comp : int
}

enemy : EnemyData

enemy_sprite : EnemySpriteData
enemy_move : EnemyMovementData
enemy_collision: EnemyCollisionData
enemy_start_position :[2]f32 = {420, 100}

enemy_health_data : HealthSystemData

enemy_gun_data : GunData

init_enemy::proc()
{
	enemy_move.position = enemy_start_position

	//Collision
	update_enemy_collision_position()
	enemy_collision.HitBox.width = 32
	enemy_collision.HitBox.height = 32

	//Sprite
	enemy_sprite.size = {32,32}
	enemy_sprite.offset = player_sprite.size / 2
	enemy_sprite.color = rl.RED
	enemy_sprite.color_invulnerable = {0,0,0,128}

	//Health
	enemy.health_system_comp = create_health_system(100,60)

	//Gun
	c : Canon
	c.position = {-20,64}
	append(&enemy_gun_data.canons,c)

	c1 : Canon
	c1.position = {20,64}
	append(&enemy_gun_data.canons,c1)

	enemy_gun_data.cooldown_timer.max_time = 0.5
}

update_enemy_collision_position::proc()
{
	enemy_collision.HitBox.x = enemy_move.position.x
	enemy_collision.HitBox.y = enemy_move.position.y
}

update_enemy::proc(delta_time : f32)
{
	update_timer(&enemy_gun_data.cooldown_timer, delta_time)
	gun_shoot(&enemy_gun_data,enemy_move.position, letal_bullet[:])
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
				//fmt.println("Enemy touched")
				take_damage(enemy.health_system_comp, 10)
			}
		}
	}
}

draw_enemy::proc()
{
	draw_position :  [2] f32 = enemy_move.position - enemy_sprite.offset
	rl.DrawRectangleV(draw_position ,enemy_sprite.size,enemy_sprite.color)
	rl.DrawPixelV(enemy_move.position, rl.GREEN)

	current_health_data , success := get_health_system_comp(enemy.health_system_comp)
	if success
	{
		health_str : cstring = fmt.ctprintf("health %v", current_health_data.current_health)
		rl.DrawText(health_str,i32(enemy_move.position.x),i32(enemy_move.position.y - 30), 10, rl.WHITE)

		invulnerable_str : cstring = fmt.ctprintf("invulnerable %v", current_health_data.current_frame_invulnerable)
		rl.DrawText(invulnerable_str,i32(enemy_move.position.x + 50 ),i32(enemy_move.position.y - 30), 10, rl.WHITE)

		if current_health_data.is_invulnerable
		{
			rl.DrawRectangleV(draw_position ,enemy_sprite.size, enemy_sprite.color_invulnerable)
		}
	}

}
