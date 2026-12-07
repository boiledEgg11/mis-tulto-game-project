class_name enemy_normal extends enemy_base
var health_display: String = "%s is health, %s is possess health"
func _health_management():
	var health_show = health_display % [health, possess_health]
	print(health_show)
	if health <= 0:
		parent.call_deferred("_erase")
func _movement(delta):
	if is_on_floor():
		velocity.x = stats.speed * direction
	else:
		velocity.x = stats.air_speed * direction
func _gravity(delta, strength):
	velocity += get_gravity() * strength * delta
