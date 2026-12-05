package main

import "core:fmt"

HealthSystemData :: struct
{
	current_health: int,
	max_health : int,

	is_invulnerable : bool,
	current_frame_invulnerable : int,
	max_frame_invulnerable : int
}

HealthManager :: struct
{
	health_system: [dynamic]HealthSystemData
}

currentHealthManager : HealthManager

create_health_system::proc(new_health : int, new_frame_invulnerable : int) -> int
{
	new_health_system : HealthSystemData
	new_health_system.max_health = new_health
	new_health_system.current_health = new_health
	new_health_system.max_frame_invulnerable = new_frame_invulnerable

	append(&currentHealthManager.health_system,new_health_system)

	return len(currentHealthManager.health_system) - 1
}

init_health::proc(healthdata : ^HealthSystemData)
{
	if healthdata == nil
	{
		return
	}

	healthdata.current_health = healthdata.max_health
}

update_health_invulnerable::proc(healthdata : ^HealthSystemData)
{
	if healthdata == nil
	{
		return
	}

	healthdata.current_frame_invulnerable+=1
	if healthdata.current_frame_invulnerable>= healthdata.max_frame_invulnerable
	{
		stop_invulnerable(healthdata)
	}
}


update_health_manager_invulnerable::proc()
{
	for &h in currentHealthManager.health_system
	{
		if h.is_invulnerable == true
		{
			update_health_invulnerable(&h)
		}
	}
}
update_health_manager::proc()
{
	if len(currentHealthManager.health_system) <=0
	{
		return
	}

	update_health_manager_invulnerable()
}

update_health::proc(healthdata : ^HealthSystemData, add_to_health: int)
{
	if healthdata == nil
	{
		return
	}

	healthdata.current_health += add_to_health
	healthdata.current_health = clamp(healthdata.current_health,0,healthdata.max_health)
}


start_invulnerable :: proc(healthdata : ^HealthSystemData)
{
	if healthdata == nil
	{
		return
	}
	healthdata.current_frame_invulnerable = 0
	healthdata.is_invulnerable = true
}

stop_invulnerable :: proc(healthdata : ^HealthSystemData)
{
	if healthdata == nil
	{
		return
	}
	healthdata.is_invulnerable = false
}

take_damage::proc(health_system_index : int, damage : int)
{

	if len(currentHealthManager.health_system ) <=0
	{
		return
	}

	if health_system_index >= len(currentHealthManager.health_system)
	{
		return
	}

	current_health_data : ^HealthSystemData = &currentHealthManager.health_system[health_system_index]
	if current_health_data == nil
	{
		return
	}

	if current_health_data.current_health <=0
	{
		return
	}

	if current_health_data.is_invulnerable
	{
		fmt.println("Enemy invulnerable")
		return
	}

	update_health(current_health_data, - damage)
	start_invulnerable(current_health_data)
	fmt.println("Enemy touched")

}


get_health_system_comp :: proc(health_system_index : int) -> (^HealthSystemData , bool)
{
	current_health_data : ^HealthSystemData

	if len(currentHealthManager.health_system )<=0
	{
		return current_health_data, false
	}

	if health_system_index >= len(currentHealthManager.health_system)
	{
		return current_health_data, false
	}

	current_health_data = &currentHealthManager.health_system[health_system_index]
	if current_health_data == nil
	{
		return current_health_data, false
	}

	return current_health_data , true
}
