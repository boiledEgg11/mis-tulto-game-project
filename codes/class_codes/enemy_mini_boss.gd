class_name enemy_mini_boss extends enemy_base
@onready var defeat_time: float = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func _health_management():
	if defeat_state == defeat.QUEUED:
		defeat_time -= 0.1
		if defeat_time <= 0:
			parent.call_deferred("_erase")
func _process(delta: float) -> void:
	pass
func _defeat(area, sprite, stun_sprite_path: String, knockback):
	defeat_state = defeat.DEFEATED
	sprite.texture = load(stun_sprite_path)
	velocity = Vector2(300 * knockback, -500)
	possessable = true
	area.remove_from_group("damage")
func _hit_lag_management():
	velocity = Vector2(0, 0)
	hitstop_time -= 0.1
	if hitstop_time <= 0:
		_hit_lag_end()
func _hit_lag_end():
		hitstopped = false
		if defeat_state == defeat.DEFEATED:
			defeat_time -= queued_damage * 6
		else:
			health -= queued_damage
			if health <= 0:
				self.call_deferred("_defeat", self_area, self_sprite, sprite_stun, knockback_direction)
		velocity = previous_velocity
		possess_health -= queued_possess_damage
		queued_damage = 0
		queued_possess_damage = 0
		if Autoloads.tracked_health == self:
			Autoloads.enemy_health_bar.call_deferred("_queued_damage", 0)
