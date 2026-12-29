class_name enemy_parent_base extends object_base
@onready var possessed:bool = false
@export var child: Node2D
@export var individual: int
@export var natural_spawn: bool = true
func _erase():
	if child:
		child.queue_free()
		if child.name == "Enemy8":
			for i in 5:
				if child.projectile[i].name == "Enemy8_projectile":
					child.projectile[i].call_deferred("_screen_not_visible")
	if is_instance_valid(child):
		child.queue_free()
	queue_free()
func _load_possess_start():
	Autoloads.POSSESS_AMOUNT =  1
	child.possess_health = 0
	child.call_deferred("_load_possess")
func _possess_start():
	child.possess_health = 0
	child.call_deferred("_possess_start")
func _process(delta: float) -> void:
	if get_child_count() != 0:
		if is_instance_valid(child):
			if child.possess_health == 0:
				possessed = true
func _possessed():
	Autoloads.POSSESS_ENEMY = child
func _possess_end():
	possessed = false
func _individual_set(individual_set):
	child.stats.individual = individual_set
	child.START = true
func _summon_individual_set(individual_set):
	child.stats.individual = individual
	child.START = true
func _ready() -> void:
	if is_instance_valid(Autoloads.center):
		Autoloads.center.call_deferred("_type_set", node_type, self)
	_summon_individual_set(individual)
func _get_possess():
	if is_instance_valid(child):
		return child.call("_get_possess")
	else:
		return false
