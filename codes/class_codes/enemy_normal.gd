extends enemy_base
class_name enemy_normal
func _health_management():
	if health <= 0:
		parent.call_deferred("_erase")
func _movement(delta):
	if is_on_floor():
		velocity.x = stats.speed * direction
	else:
		velocity.x = stats.air_speed * direction
		velocity += get_gravity() * 1.5 * delta
