package main

import "vendor:darwin/CoreVideo"
import "vendor:windows/GameInput"
import "core:fmt"

import rl "vendor:raylib"
import la "core:math/linalg"

import mu "vendor:microui"

Game :: struct
{
	window_size : [2]i32,
	game_size : [2]i32,
	position : [2]i32,
	horizontal_boundary : [2]i32,
	vertical_boundary : [2]i32
}

get_game_position :: proc() -> [2]i32
{
	return game.position
}

get_game_size :: proc() -> [2]i32
{
	return game.game_size
}

get_game_horizontal_boundary::proc()->[2]i32
{
	return game.horizontal_boundary
}

get_game_vertical_boundary::proc()->[2]i32
{
	return game.vertical_boundary
}

game : Game

delta_time : f32

init_game_window :: proc()
{

	set_game_window_size({1280,720})

	rl.SetConfigFlags({/*.WINDOW_RESIZABLE,*/.BORDERLESS_WINDOWED_MODE})

	rl.InitWindow(game.window_size.x, game.window_size.y,"Rondache")
	rl.SetWindowMaxSize(1920, 1080)
	rl.SetWindowMinSize(720, 480)

	rl.SetTargetFPS(60)


	//rl.ToggleFullscreen()
}

set_game_window_size :: proc(new_game_window_size : [2]i32)
{
	game.window_size = new_game_window_size

	game_side_width :i32 = game.window_size.x / 4
	game.game_size.x = game_side_width * 2
	game.game_size.y = game.window_size.y

	game.position.x = game_side_width
	game.position.y = 0

	update_game_boundaries()
}

update_game_boundaries::proc()
{
	game.horizontal_boundary.x = game.position.x
	game.horizontal_boundary.y = game.position.x + game.game_size.x

	game.vertical_boundary.x = game.position.y
	game.vertical_boundary.y = game.position.y + game.game_size.y
}

update_game_window ::proc()
{
	//Window resize
	if rl.IsWindowResized() == true
	{
		previous_game_pos :[2]i32 = get_game_position()
		previous_game_size :[2]i32 = get_game_size()

		set_game_window_size({rl.GetScreenWidth(), rl.GetScreenHeight()})
		player_move.position = update_entity_position_window_resized(previous_game_pos, previous_game_size, player_move.position)
	}

	if rl.IsKeyPressed(.F11) == true
	{
		previous_game_pos :[2]i32 = get_game_position()
		previous_game_size :[2]i32 = get_game_size()
		rl.ToggleFullscreen()
		player_move.position = update_entity_position_window_resized(previous_game_pos, previous_game_size, player_move.position)
	}
}

update_entity_position_window_resized :: proc(previous_game_pos :[2]i32, previous_game_size : [2]i32, previous_entity_position : [2]f32 ) -> [2]f32
{
	uniform_position :  [2]f32

	uniform_position.x =  inv_lerp(f32(previous_game_pos.x), f32(previous_game_pos.x + previous_game_size.x) , previous_entity_position.x)
	uniform_position.y =  inv_lerp(f32(previous_game_pos.y), f32(previous_game_pos.y + previous_game_size.y) , previous_entity_position.y)

	new_position : [2]f32

	new_position.x = lerp(f32(get_game_position().x), f32(get_game_position().x + get_game_size().x), uniform_position.x)
	new_position.y = lerp(f32(get_game_position().y), f32(get_game_position().y + get_game_size().y), uniform_position.y)

	return new_position
}

/*
set_game_window_size :: proc(new_game_window_size : [2]i32)
{
	previous_game_window_size : [2]i32 = game.window_size
	game.window_size = new_game_window_size
	set
}

*/


init_game::proc()
{
	init_game_window()
}

exit_game :: proc()
{
	rl.CloseWindow()
}

main :: proc()
{

	init_game()

	init_player()

	init_input()

	init_bullet_test()

	init_bullet_pool(bullet_player_pool[:] , bullet_test_move, bullet_test_sprite, bullet_test_collision)

	init_letal_bullet()

	init_bullet_pool(letal_bullet[:] , letal_bullet_move, letal_bullet_sprite, letal_bullet_collision)

	init_enemy()

	for rl.WindowShouldClose() == false
	{

		update_game_window()

 		delta_time = rl.GetFrameTime()

		handle_input()

		update_player(delta_time)

		update_enemy(delta_time)

		update_all_bullet_movement(bullet_player_pool[:], delta_time)

		update_all_bullet_movement(letal_bullet[:], delta_time)

		update_health_manager()

		check_enemy_collision()

		rl.BeginDrawing()
		rl.ClearBackground(rl.BLANK)
		//Draw Game Area
		rl.DrawRectangle(get_game_position().x,get_game_position().y,get_game_size().x,get_game_size().y, rl.BLUE)

		draw_player()

		draw_bullet(bullet_player_pool[:])

		draw_bullet(letal_bullet[:])

		draw_enemy()

		frame_debug : cstring =fmt.ctprintf("frame time %v \nfps %v\n ",delta_time, rl.GetFPS())
		rl.DrawText(frame_debug , 10 , 10, 20,rl.WHITE)

		resolution_debug : cstring =fmt.ctprintf("screen size %v \ngame area position %v\ngame area size %v ",game.window_size, game.position, game.game_size)
		rl.DrawText(resolution_debug , 10 , 50, 20,rl.WHITE)


		rl.EndDrawing()
	}

	exit_game()
}
