package main

Timer::struct
{
	active: bool,
	current_time : f32,
	max_time : f32,

	end_timer_delegate : proc(),
}

launch_timer::proc(timer : ^Timer)
{
	if timer == nil
	{
		return
	}

	timer.current_time = 0.0
	timer.active = true
}

update_timer :: proc(timer : ^Timer, dt : f32)
{
	if timer == nil
	{
		return
	}

	if timer.active == false
	{
		return
	}

	timer.current_time += dt
	if timer.current_time >= timer.max_time
	{
		end_timer(timer)
	}
}

end_timer :: proc(timer : ^Timer)
{
	if timer == nil
	{
		return
	}
	timer.active = false

	if timer.end_timer_delegate == nil
	{
		return
	}

	timer.end_timer_delegate()
}
