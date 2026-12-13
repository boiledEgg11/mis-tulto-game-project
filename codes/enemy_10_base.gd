extends enemy_parent_base
func _erase():
	for projectile in $EnemyTest10.projectiles:
		projectile.call_deferred("_erase")
	$EnemyTest10.projectiles.clear()
	super()
