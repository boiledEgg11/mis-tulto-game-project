class_name enemy_normal extends enemy_base
var health_display: String = "%s is health, %s is possess health"
func _defeat(area, sprite, stun_sprite_path: String, knockback):
	if defeat_state == defeat.DEFEATED:
		parent.call_deferred("_erase")
func _physics_full(delta, sprite, sprite_path, ground_check_path, area_path):
	if possess_health > 0:
		if state == "stun_jump":
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy.png")
			_stun_jump()
		if hitstopped:
			_hit_lag_management()
		standing = $GroundExistingChecker2.get_overlapping_bodies()
		for body in standing:
				if body.is_in_group("tile_move"):
					position += body.tile_move_value
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, true, "res://assets/placeholders/placeholder_enemy.png", "res://assets/placeholders/placeholder_enemy_stun.png")
		if not hitstopped:
			if not stunned:
				if not state == "stun_jump":
					if not ground_exist:
						direction *= -1
						ground_exist = true
					_movement(1, 1)
			_gravity(delta, 1.5)
