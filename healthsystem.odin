package main

HealthSystemData :: struct
{
	current_health: int,
	max_health : int
}

init_health::proc(healthdata : ^HealthSystemData)
{
	if healthdata == nil
	{
		return
	}

	healthdata.current_health = healthdata.max_health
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
