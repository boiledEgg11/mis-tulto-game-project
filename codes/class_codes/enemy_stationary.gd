class_name enemy_stationary extends enemy_normal
func _physics_full(delta, sprite, sprite_path, ground_check_path, area_path):
	if possess_health > 0:
		if hitstopped:
			_hit_lag_management()
		standing = ground_check_path.get_overlapping_bodies()
		for body in standing:
				if body.is_in_group("tile_move"):
					position += body.tile_move_value
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		sprite.visible = true
		if stunned:
			_stun_management(area_path, sprite, true, "res://assets/placeholders/placeholder_enemy.png", "res://assets/placeholders/placeholder_enemy_stun.png")
		if not hitstopped:
			_gravity(delta, 1.5)
func _damage_reaction():
	pass
func _damage_management(area: Area2D, damage_multiplier : float, possess_damage_multiplier: float):
	if area.is_in_group("player_attack") or area.is_in_group("player_possess_attack"):
		_get_found_entry()
	if area.is_in_group("player_possess_attack"):
		if area.has_meta("knockback"):
			_damage_calculation(area.get_meta("possess_damage") * possess_damage_multiplier, "possess", area.get_meta("hitstop_time"), true, area.get_meta("knockback"), area)
		else:
			_damage_calculation(area.get_meta("possess_damage") * possess_damage_multiplier, "possess", area.get_meta("hitstop_time"), false, Vector2(0,0), area)
	else:
		if area.is_in_group("player_attack"):
			_damage_reaction()
		else:
			if area.is_in_group("player_damaging"):
				if "safe_attack" in area:
					if area.safe_attack != self:
						_damage_reaction()
				else:
					_damage_reaction()
