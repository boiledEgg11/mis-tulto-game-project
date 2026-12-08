class_name enemy_normal extends enemy_base
var health_display: String = "%s is health, %s is possess health"
func _health_management():
	if defeat_state == defeat.DEFEATED:
		parent.call_deferred("_erase")
