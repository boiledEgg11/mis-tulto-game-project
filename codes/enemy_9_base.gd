extends enemy_parent_base
func _erase():
	for projectile in $EnemyTest9.projectiles:
		projectile.call_deferred("_erase")
	$EnemyTest9.projectiles.clear()
	super()
