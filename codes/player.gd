extends CharacterBody2D
@onready var saved_velocity: Vector2
@export var strong_destroy_attack_area: Array[Area2D]
@export var damaging_area: Array[Area2D]
@onready var fall_stun: bool = false
@onready var foward_fall: bool = false
@onready var start_fall: bool = false
@onready var jump_wait: bool = false
@onready var jump_wait_time: float
@onready var jumped: bool = false
@onready var jumped_timer: float = 0
@onready var queued_jump_timer: float = 0
@onready var defeat_animation: bool = false
@onready var direction_full: Vector2
@onready var queued_defeat: bool = false
@export var screens: Node2D
@onready var was_on_ground: bool = false
@onready var last_ground_time: float = 0
@export var DASHING = false
@export var health: float = 10
@export var ENEMY_COLLISION = false
@export var DASH_Y_CHANGE = 0
@export var CROUCH = false
@export var DASH_DIRECTION = 0
@export var parent: Node2D
@export var DASH_MOVE = false
@export var POSSESS_END = false
@export var current_animation: int
@onready var next_animation: int
@export var CROUCH_BLOCK = false
@export var INVINCIBLE = false
@onready var KNOCKBACK_DURATION: float = 0
@export var INVINCIBLE_HOLD = false
@onready var invincible_timer: float = 0
@onready var invincible_count: bool = false
@onready var current_state: int = 0
@onready var animation_lock: bool = false
@onready var hitstopped: bool = false
@onready var hitstop_time: float = 0
@onready var previous_velocity: Vector2
@onready var dashing: bool = false
@onready var dash_time: float = false
@onready var bounce_attack: bool = false
@export var health_bar: Node
@export var ability_bar: Node
@export var text_box: Node
@export var camera: Node
@onready var recorded_direction: Vector2
@export var stats_possess: Dictionary
enum states {
	NORMAL,
	LOAD_JUMP,
	LOAD_JUMP_FALL,
	LOAD_JUMP_LAND,
	STUNNED,
	DEFEATED,
	LONG_FALL,
	LONG_FALL_STUN
}
@export var DEF_stats: Dictionary = {
	"speed": 120,
	"jump": -400,
	"slide": 60,
	"damage_multiplier": -1,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 120,
	"damage": 1,
	"extra_damage": 5,
	"ability_display": "Dash",
	"ability": "Tulto",
	"species": "Tulto",
	"individual": 0,
	"sprite": "player_sprites",
	"tag": ["no_possess_stop"]
}
@export var stats: Dictionary = {
	"speed": 120,
	"jump": -400,
	"slide": 60,
	"damage_multiplier": -1,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 120,
	"damage": 1,
	"extra_damage": 5,
	"ability_display": "Dash",
	"ability": "Tulto",
	"species": "Tulto",
	"individual": 0,
	"sprite": "player_sprites",
	"tag": ["no_possess_stop"]
}
@onready var queued_jump: bool = false
@export var TEXTURE_LOCK: bool
@export var CHARGE = 0
@export var ABILITY_USE = true
@export var bodies: Array
@export var SAVABLE = false
@export var SAVE_THINGS: Dictionary
@export var DASH_LOCK = false
@export var MOVE_LOCK = false
@export var ABILITY_LOCK = false
@export var SPEED_MULTIPLIER = 1
@export var POSSESS_START = true
@export var TARGET_POS = Vector2(0, 0)
@export var ATTACK_COLLISION = false
@export var HAS_TARGET = 0
@export var OVERLAPPING_SAVE = "none"
@export var SAVE = preload("res://scenes/misc/save.tscn")
@export var MAP: Node2D
@export var treasure: Node
@export var treasure_gettable = false
@export var initial_y: int
@export var map_changable: float = 120
@export var fixed_camera: bool = false
@onready var attack_time: bool = false
@onready var attacking: float = 0
@onready var hurt_animation: bool = false
@onready var fast_fall: bool = false
@onready var hurt_time: float = 0
@onready var load_jump_fall_idle: bool = false
@onready var falling: bool = false
@onready var moving: bool = false
@onready var currently_played_animation: String
@onready var timer_temporary_invincibility: float = 0
enum dash_direction {
	NON_DASH,
	UP,
	DOWN,
	LEFT,
	RIGHT,
	UP_RIGHT,
	UP_LEFT,
	DOWN_RIGHT,
	DOWN_LEFT
}
enum animation_enum {
	IDLE,
	MOVE,
	CROUCH,
	FALL,
	START_FALL,
	FALL_IDLE,
	JUMP,
	HURT,
	DEFEAT,
	DASH_HORIZONTAL,
	DASH_VERTICAL,
	DASH_DIAGONAL,
	INIT_FALL_LAND,
	FOWARD_FALL_IDLE
}
@onready var current_dash_direction: int
@onready var queued_damage: float = 0
@onready var temporary_invincibility: bool = false
@onready var generized_dash_direction: int
@onready var test_string: String = "Health is %s, queued damage is %s"
enum generized_dash_direction_list {
	NON_DASH,
	HORIZONTAL,
	VERTICAL,
	DIAGONAL
}

func _basic_slide_set(base_slide, air_slide, crouch_slide, base_damage, air_damage, crouch_damage):
	if not is_on_floor():
		stats.slide = air_slide
		stats.damage_multiplier = air_damage
	elif CROUCH:
		stats.slide = crouch_slide
		stats.damage_multiplier = crouch_damage
	else:
		stats.slide = base_slide
		stats.damage_multiplier = base_damage
func _basic_side_movment(base_mult, air_mult):
	if current_state == states.NORMAL:
		if direction_full.x:
			moving = true
			if not is_on_floor():
				_movement(air_mult, direction_full.x, true)
			if is_on_floor():
				_movement(base_mult, direction_full.x, false)
	if current_state != states.NORMAL or not direction_full.x:
		moving = false
		velocity.x = move_toward(velocity.x, 0, stats.slide)
func _basic_gravity(base_mult: float, fast_mult: float, delta: float):
	if direction_full.y > 0 or fast_fall:
		if velocity.y < 0:
			velocity.y = 0
		start_fall = false
		fast_fall = true
		falling = true
		_gravity(fast_mult, delta)
	else:
		_gravity(base_mult, delta)
func _gravity(multiplier: float, value: float):
	if velocity.y <= get_gravity().y * value * multiplier * 15:
		velocity += get_gravity() * value * multiplier
	else:
		velocity.y = get_gravity().y * value * multiplier * 15
		falling = true
		fast_fall = false
		# ● body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int)
func _strong_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int):
	if body.is_in_group("tile_breakable"):
		var destroy_tile = body.get_coords_for_body_rid(body_rid)
		body.erase_cell(destroy_tile)
func body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int):
	if body.is_in_group("tile_breakable_weak"):
		var destroy_tile = body.get_coords_for_body_rid(body_rid)
		body.erase_cell(destroy_tile)
func _update_destroy_tiles():
	for strong_destroy in strong_destroy_attack_area:
		if not strong_destroy.is_connected("body_shape_entered", _strong_body_shape_entered):
			strong_destroy.body_shape_entered.connect(_strong_body_shape_entered)
	for normal_destroy in damaging_area:
		if not normal_destroy.is_connected("body_shape_entered", body_shape_entered):
			normal_destroy.body_shape_entered.connect(body_shape_entered)
			print(normal_destroy.body_shape_entered)
func _call_jump(value: float):
	if current_state == states.NORMAL:
		if was_on_ground:
			was_on_ground = false
			_jump(value)
func _movement(value: float, facing: float, air: bool):
	moving = true
	if KNOCKBACK_DURATION <= 0:
		if air:
			velocity.x = move_toward(velocity.x, facing * stats.air_speed * value, stats.slide * 2)
		else:
			velocity.x = move_toward(velocity.x, facing * stats.speed * value, stats.slide * 2)
func _jump(value: float):
	jumped_timer = 0.5
	jump_wait_time = 0.3
	jump_wait = true
func _immediate_jump(value: float):
	velocity.y = stats.jump * value
func _actual_jump(value: float):
	jump_wait = false
	jumped = true
	velocity.y = stats.jump * value
func _facing(facing: float):
	if current_state == states.NORMAL:
		if facing > 0:
			$Sprite2D.flip_h = false
		if facing < 0:
			$Sprite2D.flip_h = true
func _ready() -> void:
	_update_destroy_tiles()
	Autoloads.player = self
	health_bar.call_deferred("_health_value", 10, true)
func _dash_hold_stop():
	await get_tree().create_timer(0.05).timeout
	if is_on_floor():
		ATTACK_COLLISION = false
		INVINCIBLE_HOLD = false
		DASH_LOCK = false
		INVINCIBLE = false
func _health_process(DAMAGE: float, knockback: bool, way: float, inflicted_hitstop: float, knockback_direction: Vector2) -> void:
	if not (INVINCIBLE or temporary_invincibility):
		if not hitstopped:
			previous_velocity = velocity
		if inflicted_hitstop > 0:
			hitstop_time = inflicted_hitstop
			hitstopped = true
		if DAMAGE > 0:
			hurt_animation = true
			$AnimatedSprite2D.play("hurt")
			next_animation = animation_enum.HURT
			hurt_time = 50
			if knockback:
				previous_velocity = knockback_direction
				KNOCKBACK_DURATION = 2
			queued_damage = DAMAGE * stats.damage_multiplier
			health_bar.call_deferred("_health_loss", queued_damage)
		INVINCIBLE = true
		invincible_timer = 7.5
		invincible_count = true
		await get_tree().create_timer(0.2).timeout
func _queued_damage():
	return queued_damage
func _death():
	INVINCIBLE = true
	hurt_time = 0
	defeat_animation = true
	CROUCH = false
	screens.call("_death", Autoloads.LAST_LOADED)
func _shoot():
	var SHOOT_BULLET = preload("res://scenes/projectile/player_projectile.tscn").instantiate()
	owner.add_child.call_deferred(SHOOT_BULLET)
	SHOOT_BULLET.position = position
func _big_slimy_ability():
	$AttackCollision.set_meta("player_hitstop_time", 2)
	$AttackCollision.set_meta("hitstop_time", 2)
	$AttackCollision.set_meta("damage", 2)
	INVINCIBLE = true
	DASH_LOCK = true
	CHARGE = 0
	TARGET_POS = get_local_mouse_position()
	if abs(TARGET_POS.x) > 150:
		if TARGET_POS.x > 0:
			TARGET_POS.x = 150
		else:
			TARGET_POS.x = -150
	velocity.x = TARGET_POS.x * 2
	velocity.y = -200
func _whistledash():
	CHARGE = 0
	INVINCIBLE = true
	DASH_LOCK = true
	TARGET_POS = get_local_mouse_position()
func _ability_use(ability):
	if stats.tag.has("no_recover_usage"):
		ability_bar.call("_ability_value", 0, true)
	match ability:
		"BigSlimy":
			Autoloads.POSSESS_ENEMY.call_deferred("_stomp_stop")
			call_deferred("_big_slimy_ability")
		"BladeShooter":
			if Autoloads.POSSESS_ENEMY.projectile_amount < 3:
				Autoloads.POSSESS_ENEMY.call_deferred("_summon_projectile", 3, false)
			else:
				Autoloads.POSSESS_ENEMY.call_deferred("_call_fly",get_global_mouse_position())
				ability_bar.call("_ability_value", 30, true)
		"Crystaline":
			Autoloads.POSSESS_ENEMY.call("_attack")
			Autoloads.PLAYER_ATTACK = true
		"WhistleDasher":
			_whistledash()
		"Dropper":
			_shoot()
		"Bouncer":
			INVINCIBLE = true
			ATTACK_COLLISION = true
			if was_on_ground:
				_jump(2)
			else:
				if Input.is_action_pressed("down"):
					_jump(-4)
				else:
					_jump(1.5)
			attacking = true
		"Pyrofighto":
			ABILITY_LOCK = true
			$ExtraAttack/CollisionShape2D.disabled = false
			$ExtraAttack/Sprite2D.visible = true
			if $Sprite2D.flip_h:
				$ExtraAttack.position = Vector2(-10, 0)
			if not $Sprite2D.flip_h:
				$ExtraAttack.position = Vector2(10, 0)
			await get_tree().create_timer(0.2).timeout
			$ExtraAttack/CollisionShape2D.disabled = true
			$ExtraAttack/Sprite2D.visible = false
			$ExtraAttack.position = Vector2(0, 0)
			ABILITY_LOCK = false
	if not stats.tag.has("no_recover_usage"):
		ability_bar.call_deferred("_ability_value", 0, true)
func _possess_movements(delta: float):
		current_state = states.NORMAL
		if stats.ability_display != "None":
			ability_bar.call("_ability_label", stats.ability_display)
		else:
			ability_bar.call("_ability_label", "")
		if POSSESS_START:
			foward_fall = false
			current_state = states.NORMAL
			$Player_Shape.position = Vector2(0, 0)
			$AnimatedSprite2D.play("idle")
			next_animation = animation_enum.IDLE
			$Sprite2D.position = Vector2(0, 0)
			$AnimatedSprite2D.position = Vector2(0, 0)
			$AnimatedSprite2D.visible = false
			$Sprite2D.visible = true
			$Sprite2D.texture = load(stats.sprite)
			POSSESS_START = false
			$PlayerIndicator.visible = true
			$GroundExistingChecker.position = Vector2(0, stats.hitbox.y / 2 + 0.5)
		$PlayerIndicator.position = Vector2i(0, stats.hitbox.y / -2 - (stats.hitbox.y / 1.5))
		$Player_Shape.shape.size = Vector2(stats.hitbox.x, stats.hitbox.y)
		$PossessArea/PossessShape.disabled = true
		if INVINCIBLE:
			$DamageCollision/PlayerDamageCollision.shape.size = Vector2(0, 0)
		if not DASH_MOVE:
			if Input.is_action_just_pressed("ability_use"):
				if ability_bar.value == 60:
					_ability_use(stats.ability)
func _movments_possessed(delta):
		match stats.species:
			"BigSlimy":
				if ABILITY_LOCK:
					$AttackCollision/CollisionShape2D.disabled = false
					_gravity(3, delta)
					if is_on_floor():
						Autoloads.POSSESS_ENEMY.call_deferred("_huge_stomp", velocity.x)
						ABILITY_LOCK = false
						DASH_LOCK = false
						await get_tree().process_frame
						await  get_tree().process_frame
						Autoloads.POSSESS_ENEMY.call_deferred("_stomp_start")
						$AttackCollision/CollisionShape2D.disabled = true
						INVINCIBLE = false
				if DASH_LOCK:
					CHARGE += 0.1
					if CHARGE > 3:
						velocity = Vector2(0, 0)
					if CHARGE > 3.7:
						CHARGE = 0
						ABILITY_LOCK = true
				if not DASH_LOCK:
					_facing(direction_full.x)
					_basic_slide_set(30, 0, 30, -0.75, -0.9, -0.75)
					if not is_on_floor():
						_basic_gravity(1.5, 2.5, delta)
					if queued_jump:
						if CHARGE > 7 and was_on_ground:
							CHARGE = 0
							_call_jump(1)
						CHARGE += 1
					if direction_full.x:
						if not is_on_floor():
							CHARGE = 0
							_movement(1, direction_full.x, true)
						if was_on_ground:
							if CHARGE > 15:
								_jump(0.5)
							if KNOCKBACK_DURATION <= 0:
								velocity.x = 0
					if not direction_full.x:
						velocity.x = move_toward(velocity.x, 0, stats.slide)
			"BladeShooter":
				_facing(direction_full.x)
				_basic_slide_set(30, 0, 30, -1, -1.2, -1)
				if not is_on_floor():
					_basic_gravity(1.5, 2.5, delta)
					if queued_jump:
						_call_jump(1)
				_basic_side_movment(1, 1)
			"Crystaline":
				$Sprite2D.visible = false
				if is_instance_valid(Autoloads.POSSESS_ENEMY):
					global_position = Autoloads.POSSESS_ENEMY.global_position
					global_rotation = Autoloads.POSSESS_ENEMY.global_rotation
				velocity.x = 0
				velocity.y = 0
				if is_on_floor():
					stats.slide = 100
				else:
					stats.slide = 45
				if not is_on_floor():
					_gravity(2.5, delta)
				if not Input.is_action_pressed("ability_use"):
					DASH_LOCK = true
					if ability_bar.value >= 60:
						_ability_use(stats.ability)
					else:
						ability_bar.call("_ability_value", 0, true)
				else:
					DASH_LOCK = false
			"Bouncer":
				if attacking:
					if velocity.y >= 0:
						attacking = false
						ATTACK_COLLISION = false
						INVINCIBLE = false
				_facing(direction_full.x)
				if not is_on_floor():
					stats.slide = 0
					stats.damage_multiplier = -1.2
				else:
					stats.slide = 30
					stats.damage_multiplier = -1
				if not is_on_floor():
					_basic_gravity(1.5, 2.5, delta)
				if queued_jump:
					if CHARGE > 7:
						CHARGE = 0
						_call_jump(1)
				CHARGE += 1
				if direction_full.x:
					if not is_on_floor():
						CHARGE = 0
						_movement(1, direction_full.x, true)
					if was_on_ground:
						if CHARGE > 15:
							was_on_ground = false
							_jump(1)
					if is_on_floor():
						velocity.x = 0
				if not direction_full.x:
					velocity.x = move_toward(velocity.x, 0, stats.slide)
			"Dropper":
				if not is_on_floor():
					stats.slide = 2
					stats.damage_multiplier = -1.2
				else:
					stats.slide = 30
					stats.damage_multiplier = -1
				if not is_on_floor() and not Input.is_action_pressed("ability_use"):
					_basic_gravity(0.2, 1.5, delta)
				if $groundchecker.is_colliding():
					CHARGE = 0
				if not Input.is_action_pressed("ability_use"):
					if ability_bar.value == 60:
						_ability_use(stats.ability)
					else:
						ability_bar.call("_ability_value", 0, true)
					SPEED_MULTIPLIER = 1
					DASH_LOCK = true
				else:
					if $groundchecker.is_colliding():
						velocity.y = Input.get_axis("move_up", "move_down") * SPEED_MULTIPLIER * stats.air_speed
					if not $groundchecker.is_colliding():
						CHARGE += 1
						if CHARGE > 30:
							velocity.y = 30
						else:
							velocity.y = 0
					SPEED_MULTIPLIER = 0.25
					DASH_LOCK = false
				if not MOVE_LOCK or not ABILITY_LOCK:
					_facing(direction_full.x)
					if queued_jump and not Input.is_action_pressed("ability_use"):
						if was_on_ground:
							was_on_ground = false
							_immediate_jump(0.5)
						else:
							if $groundchecker.is_colliding():
								_immediate_jump(0.25)
					_basic_side_movment(SPEED_MULTIPLIER, SPEED_MULTIPLIER)
					if ABILITY_LOCK:
						velocity.x = move_toward(velocity.x, 0, stats.slide)
			"Spinny":
				Autoloads.move_amount = true
				if Input.is_action_just_pressed("ability_use"):
					Autoloads.move_amount = false
					Autoloads.tile_move[stats.individual - 1] = 0
				if not fixed_camera and stats.tag.has("camera_move"):
					if not Input.is_action_pressed("ability_use"):
						camera.call("_camera_position", Autoloads.CAMERA_LOCATION.x, Autoloads.CAMERA_LOCATION.y, true)
					else:
						camera.call("_camera_position", position.x, position.y, false)
				velocity = Vector2(0, 0)
				global_position = Autoloads.POSSESS_ENEMY.global_position
				global_rotation = Autoloads.POSSESS_ENEMY.global_rotation
				_spinny_movement(direction_full.x)
			"Bibiocular":
				velocity = Vector2(0, 0)
				global_position = Autoloads.POSSESS_ENEMY.global_position
				global_rotation = Autoloads.POSSESS_ENEMY.global_rotation
			"WhistleDasher":
				if DASH_LOCK:
					velocity = Vector2(0, 0)
					CHARGE += 0.1
					if CHARGE > 2:
						CHARGE = 0
						velocity = TARGET_POS.normalized() * 250
						MOVE_LOCK = true
						DASH_LOCK = false
				if MOVE_LOCK:
					CHARGE += 0.1
					if CHARGE > 4:
						CHARGE = 0
						velocity = Vector2(0, 0)
						MOVE_LOCK = false
						INVINCIBLE = false
						print("finish!")
				if not (DASH_LOCK or MOVE_LOCK):
					_facing(direction_full.x)
					if direction_full.x and HAS_TARGET == 0:
						_basic_side_movment(SPEED_MULTIPLIER, SPEED_MULTIPLIER)
					if ($groundchecker.is_colliding() or is_on_floor()) and Input.is_action_pressed("move_up"):
						_immediate_jump(0.5)
					if not is_on_floor():
						if Input.is_action_pressed("move_down"):
							_immediate_jump(-1)
						if not $groundchecker.is_colliding():
							_gravity(0.5, delta)
						else:
							velocity.y = move_toward(velocity.y, 0, 30)
			"Pyrofighto":
				if ability_bar.value == 0:
					$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
				if not is_on_floor():
					stats.slide = 2
					stats.damage_multiplier = -1.2
				else:
					stats.slide = 30
					stats.damage_multiplier = -1
				if not is_on_floor():
					_basic_gravity(1.5, 2.5, delta)
				if Input.is_action_just_pressed("ability_use"):
					_charge_blink()
				if not Input.is_action_pressed("ability_use"):
					SPEED_MULTIPLIER = 1
					DASH_LOCK = true
					if ability_bar.value >= 60:
						_ability_use(stats.ability)
					else:
						ability_bar.call("_ability_value", 0, true)
				else:
					SPEED_MULTIPLIER = 0.25
					DASH_LOCK = false
				if not MOVE_LOCK or not ABILITY_LOCK:
					_facing(direction_full.x)
					if queued_jump:
						_call_jump(1)
					_basic_side_movment(SPEED_MULTIPLIER, SPEED_MULTIPLIER)
					if ABILITY_LOCK:
						velocity.x = move_toward(velocity.x, 0, stats.slide)
			_:
				_facing(direction_full.x)
				_basic_slide_set(30, 2, 60, -1, -1.2, -0.8)
				if not is_on_floor():
					_basic_gravity(1.5, 2.5, delta)
				if is_on_floor():
					if queued_jump:
						_call_jump(1)
				_basic_side_movment(SPEED_MULTIPLIER, SPEED_MULTIPLIER)
func _physics_process(delta: float) -> void:
	if jumped:
		if velocity.y > -40:
			jumped = false
			start_fall = true
	if jump_wait:
		jump_wait_time -= 0.1
		if jump_wait_time <= 0:
			_actual_jump(1)
	if Input.is_action_just_pressed("jump"):
		queued_jump_timer = 0.5
		queued_jump = true
	if Input.is_action_just_released("jump"):
		queued_jump = false
	if queued_jump:
		queued_jump_timer -= 0.1
		if queued_jump_timer <= 0:
			queued_jump = false
	direction_full = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	if abs(direction_full.x) <= 0.3:
		direction_full.x = 0
	if abs(direction_full.y) <= 0.3:
		direction_full.y = 0
	if invincible_count:
		invincible_timer -= 0.1
		if invincible_timer < 0:
			INVINCIBLE = false
			invincible_count = false
			invincible_timer = 0
	if not fixed_camera:
		camera.call("_camera_position", position.x, position.y, false)
	if INVINCIBLE_HOLD:
		if is_on_floor():
			_dash_hold_stop()
		if not is_on_floor():
			INVINCIBLE = true
			DASH_LOCK = true
			ATTACK_COLLISION = true
	if KNOCKBACK_DURATION > 0:
		KNOCKBACK_DURATION -= 0.1
	if not Autoloads.PLAYER_POSSESSING:
		$Sprite2D.visible = false
		$AnimatedSprite2D.visible = true
	$AttackCollision/CollisionShape2D.disabled = not ATTACK_COLLISION
	var standing = $GroundExistingChecker.get_overlapping_bodies()
	for body in standing:
			if body.is_in_group("tile_move"):
				if body.is_in_group("moving_tile"):
					if not body.can_move:
						position += body.tile_move_value
				else:
					position += body.tile_move_value
	if Input.is_action_just_pressed("interact_stuff"):
		if SAVABLE:
			parent.call("_sprite_change", "BoxContainer", "visible")
			Autoloads.SAVE_SCREEN = true
			parent.get_parent().call("_pause")
			health_bar.call_deferred("_health_value", 10, true)
		if treasure_gettable:
			treasure.call_deferred("_found", self)
	if not queued_defeat:
		if global_position.y > Autoloads.current_death_height:
			current_state = states.DEFEATED
			velocity = Vector2(0, 0)
			queued_defeat = true
			_health_process(health, false, 0, 0.1, Vector2(0, 0))
	move_and_slide()
	if is_on_floor():
		if foward_fall:
			$PossessArea/PossessShape.disabled = true
			current_state = states.LOAD_JUMP_LAND
			foward_fall = false
			fall_stun = true
			next_animation = animation_enum.INIT_FALL_LAND
			animation_lock = true
			$AnimatedSprite2D.play("initial_fall_land")
		start_fall = false
		jumped = false
		fast_fall = false
		was_on_ground = true
		last_ground_time = 0.5 + abs(velocity.x / 240)
		falling = false
	if was_on_ground and not is_on_floor():
		last_ground_time -= 0.1
		if last_ground_time <= 0:
			was_on_ground = false
	if not direction_full.x:
		moving = false
	if Autoloads.PLAYER_POSSESSING:
		_possess_movements(delta)
		_movments_possessed(delta)
		if Input.is_action_just_pressed("possess_stop") or Autoloads.POSSESS_AMOUNT > 1 or POSSESS_END or not is_instance_valid(Autoloads.POSSESS_ENEMY):
			if stats.species == "spinny":
				Autoloads.move_amount = false
				Autoloads.tile_move[stats.individual - 1] = 0
			animation_lock = false
			call_deferred("_end_possess")
	if not Autoloads.PLAYER_POSSESSING:
		if current_state == states.LOAD_JUMP:
			if velocity.y >= 0:
				$PossessArea/PossessShape.disabled  = false
				current_state = states.LOAD_JUMP_FALL
		if current_state ==  states.LOAD_JUMP_FALL:
			if is_on_floor():
				current_state = states.LOAD_JUMP_LAND
				$PossessArea/PossessShape.disabled  = true
		ability_bar.call_deferred("_ability_label", stats.ability_display)
		$PlayerIndicator.visible = false
		if INVINCIBLE:
			$DamageCollision/PlayerDamageCollision.shape.size = Vector2(0, 0)
		if not DASH_MOVE:
			_facing(direction_full.x)
			_basic_slide_set(15, 2, 120, -1, -1.2, -0.8)
			if not is_on_floor():
				_basic_gravity(1.5, 2.5, delta)
			if is_on_floor():
				if Input.is_action_pressed("move_down"):
					CROUCH = true
					if not animation_lock and not hurt_animation:
						next_animation = animation_enum.CROUCH
				else:
					if not CROUCH_BLOCK:
						CROUCH = false
			if queued_jump:
				_call_jump(1)
			DASH_Y_CHANGE = Input.get_axis("move_up", "move_down")
			if current_state == states.NORMAL:
				_basic_side_movment(SPEED_MULTIPLIER, SPEED_MULTIPLIER)
				if ability_bar.value == 60 and direction_full:
					if Input.is_action_just_pressed("ability_use"): 
						_tulto_dash_fixed()
			if hurt_animation:
				next_animation = animation_enum.HURT
				hurt_time -= 0.1
				if hurt_time <= 0:
					hurt_animation = false
					next_animation = animation_enum.IDLE
	if not Autoloads.PLAYER_POSSESSING:
		_management()
	if hitstopped:
		temporary_invincibility = true
		velocity = Vector2(0, 0)
		hitstop_time -= 0.1
		if hitstop_time <= 0:
			hurt_time = 2
			hitstopped = false
			temporary_invincibility = false
			velocity = previous_velocity
			health_bar.call_deferred("_health_value", queued_damage, false)
			queued_damage = 0
			health_bar.call_deferred("_health_loss", 0)
	if bounce_attack and not hitstopped:
		velocity += get_gravity() * delta * 1.5
		if is_on_floor():
			velocity = Vector2(0, 0)
			DASH_LOCK = false
			DASH_MOVE = false
			bounce_attack = false
			dashing = false
			INVINCIBLE = false
			ATTACK_COLLISION = false
	if dashing and not hitstopped and not bounce_attack:
		_dash_time_management()
func _variable_fix():
	defeat_animation = false
	queued_defeat = false
	queued_damage = 0
func _dash_time_management():
	if Autoloads.PLAYER_POSSESSING:
		generized_dash_direction = generized_dash_direction_list.NON_DASH
		current_dash_direction = dash_direction.NON_DASH
		dashing = false
		dash_time = 0
		$PossessArea/PossessShape.disabled = true
		INVINCIBLE = false
		DASH_LOCK = false
		DASH_MOVE = false
		velocity = Vector2(0, 0)
	else:
		velocity = saved_velocity
		dash_time -= 0.1
		if dash_time <= 0 and not hitstopped:
			generized_dash_direction = generized_dash_direction_list.NON_DASH
			current_dash_direction = dash_direction.NON_DASH
			dashing = false
			dash_time = 0
			$PossessArea/PossessShape.disabled = true
			INVINCIBLE = false
			DASH_LOCK = false
			DASH_MOVE = false
			velocity = Vector2(0, 0)
		else:
			if is_on_floor() and direction_full.y > 0:
				$PossessArea/PossessShape.disabled = true
				$AttackCollision/CollisionShape2D.disabled = false
				$AttackCollision.set_meta("player_hitstop_time", 0.5)
				$AttackCollision.set_meta("hitstop_time", 0.5)
				$AttackCollision.set_meta("damage", 1)
				position += Vector2(0, -1)
				bounce_attack = true
				dash_time = 0
				ATTACK_COLLISION = true
				velocity = Vector2(300 * direction_full.x, -250)
func _management():
				_animation_fix()
				if current_animation != next_animation:
					print(next_animation)
					_animation_change()
				if CROUCH:
					stats.speed = 30
					$Player_Shape.shape.size = Vector2(stats.hitbox.x, stats.hitbox.y / 2)
					$Player_Shape.position = Vector2(0, stats.hitbox.y / 4)
					if not INVINCIBLE:
						@warning_ignore("integer_division")
						$DamageCollision/PlayerDamageCollision.shape.size = Vector2(stats.hitbox.x - 0.5, stats.hitbox.y / 2 - 0.5)
						$DamageCollision/PlayerDamageCollision.position = Vector2(0, stats.hitbox.y / 4)
						$AnimatedSprite2D.play("crouch")
					$Sprite2D.texture = load("res://assets/placeholders/placeholder_player_crouch.png")
				if not CROUCH:
					stats.speed = 120
					$Player_Shape.shape.size = Vector2(stats.hitbox.x, stats.hitbox.y)
					$Player_Shape.position = Vector2(0, 0)
					if not INVINCIBLE:
						@warning_ignore("integer_division")
						$DamageCollision/PlayerDamageCollision.shape.size = Vector2(stats.hitbox.x - 0.5, stats.hitbox.y - 0.5)
						$DamageCollision/PlayerDamageCollision.position = Vector2(0, 0)
func _tulto_dash_fixed():
	if direction_full.x > 0:
		direction_full.x = 1
	if direction_full.x < 0:
		direction_full.x = -1
	if direction_full.y > 0:
		direction_full.y = 1
	if direction_full.y < 0:
		direction_full.y = -1
	falling = false
	moving = false
	hurt_animation = false
	hurt_time = 0
	ability_bar.call_deferred("_ability_value", 0, true)
	DASH_LOCK = true
	DASH_MOVE = true
	INVINCIBLE = true
	$PossessArea.set_meta("player_hitstop_time", 0.3)
	$PossessArea.set_meta("hitstop_time", 0.3)
	$PossessArea.set_meta("possess_damage", 1)
	$PossessArea.set_meta("damage", 1)
	if direction_full.x:
		if direction_full.y:
			generized_dash_direction = generized_dash_direction_list.DIAGONAL
		else:
			generized_dash_direction = generized_dash_direction_list.HORIZONTAL
	else:
		generized_dash_direction = generized_dash_direction_list.VERTICAL
	match generized_dash_direction:
		generized_dash_direction_list.HORIZONTAL:
			if direction_full.x > 0:
				current_dash_direction = dash_direction.RIGHT
			elif direction_full.x < 0:
				current_dash_direction = dash_direction.LEFT
		generized_dash_direction_list.DIAGONAL:
			if direction_full.x > 0:
				if direction_full.y > 0:
					current_dash_direction = dash_direction.DOWN_RIGHT
				elif direction_full.y < 0:
					current_dash_direction = dash_direction.UP_RIGHT
			elif direction_full.x < 0:
				if direction_full.y > 0:
					current_dash_direction = dash_direction.DOWN_LEFT
				elif direction_full.y < 0:
					current_dash_direction = dash_direction.UP_LEFT
		generized_dash_direction_list.VERTICAL:
			if direction_full.y > 0:
				current_dash_direction = dash_direction.DOWN
			elif direction_full.y < 0:
				current_dash_direction = dash_direction.UP
	if direction_full.x and not direction_full.y:
		dash_time = 2
		dashing = true
		next_animation = animation_enum.DASH_HORIZONTAL
		velocity = Vector2(stats.speed * 4 * direction_full.x, 0)
		$PossessArea/PossessShape.disabled = false
	elif direction_full.y and not direction_full.x:
		match direction_full.y:
			-1:
				current_dash_direction = dash_direction.UP
			1:
				current_dash_direction = dash_direction.DOWN
		dash_time = 2
		dashing = true
		next_animation = animation_enum.DASH_VERTICAL
		if direction_full.y < 0:
			$AnimatedSprite2D.flip_v = true
		velocity = Vector2(0, stats.speed * 2 * direction_full.y)
		$PossessArea/PossessShape.disabled = false
	else:
		if direction_full.y > 0:
			$AnimatedSprite2D.flip_v = true
		dash_time = 1.5
		dashing = true
		next_animation = animation_enum.DASH_DIAGONAL
		velocity = direction_full * Vector2(stats.speed * 2, stats.speed * 2)
		$PossessArea/PossessShape.disabled = false
	saved_velocity = velocity
func _process(_delta: float) -> void:
	if map_changable > 0:
		map_changable -= 1
	if ability_bar.value == 60:
		parent.call("_sprite_change", "DashRecover", "max_dash")
	else:
		if stats.tag.has("charge"):
			parent.call("_sprite_change", "DashRecover", "charge_dash")
		else:
			parent.call("_sprite_change", "DashRecover", "normal")
	health = health_bar.value
	if health <= 2.5:
		parent.call("_sprite_change", "PlayerHealth", "low_health")
	else:
		if health <= 5:
			parent.call("_sprite_change", "PlayerHealth", "middle_health")
		else:
			parent.call("_sprite_change", "PlayerHealth", "high_health")
	_dash_recover_process(1)
	if not dashing:
		$AnimatedSprite2D.flip_h = $Sprite2D.flip_h
		$AnimatedSprite2D.flip_v = $Sprite2D.flip_v
		$AnimatedSprite2D.rotation = $Sprite2D.rotation
	if Autoloads.PLAYER_POSSESSING:
		$PossessArea/PossessShape.disabled = true
func _dash_recover_process(delta:float) -> void:
	if not DASH_LOCK:
		ability_bar.call("_ability_value", delta, false)
func _on_crouch_exit_test_area_body_exited(body) -> void:
	if body.is_in_group("tile"):
		CROUCH_BLOCK = false
		print("can crouch")
	if body.is_in_group("save"):
		SAVABLE = false 
	if body.is_in_group("treasure"):
		print("out of treasure")
		treasure_gettable = false
func _on_crouch_test_area_body_entered(body) -> void:
	if body.is_in_group("tile"):
		CROUCH_BLOCK = true
func _on_damage_collision_area_entered(area: Node2D) -> void:
	if current_state != states.DEFEATED:
		if area.is_in_group("direct_connection"):
			print("collided find")
			area.get_parent().call_deferred("_get_found_entry")
		if area.is_in_group("damage"):
			var knockback: int
			ENEMY_COLLISION = true
			if not INVINCIBLE:
				if area.global_position > global_position:
					knockback = -1
				else:
					knockback = 1
				INVINCIBLE = false
				if area.has_meta("knockback_multiplier"):
					_health_process(area.get_meta("damage"), true, knockback, area.get_meta("hit_lag"), Vector2(100 * knockback, -200) * area.get_meta("knockback_multiplier"))
				else:
					_health_process(area.get_meta("damage"), true, knockback, area.get_meta("hit_lag"), Vector2(100 * knockback, -200))
	if area.is_in_group("background_attack"):
		_background_calculations()
func _background_calculations():
	pass
func _on_damage_collision_area_exited(area) -> void:
	if area.is_in_group("damage"):
		ENEMY_COLLISION = false
func _on_crouch_exit_test_area_body_entered(body) -> void:
	if body.is_in_group("save"):
		SAVABLE = true
		OVERLAPPING_SAVE = body.get_parent()
	if body.is_in_group("treasure"):
		treasure_gettable = true
		treasure = body
func _goal():
	text_box.call_deferred("text_open", 4, true)
	Progressions.progression.map_1_box = true
func _charge_blink():
	while Input.is_action_pressed("ability_use"):
		await get_tree().create_timer(0.3).timeout
		$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosive_charge.png")
		await get_tree().create_timer(0.3).timeout
		$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
func _on_loaded_area_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	body.add_to_group("is_on_screen")
func _on_loaded_area_body_shape_exited(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	body.remove_from_group("is_on_screen")
func _possess_revisible():
	$Sprite2D.visible = true
	$AnimatedSprite2D.visible = false
	$PlayerIndicator.visible = true
func _change_map_finish(next_map, location, added_map):
	if jump_wait:
		jump_wait = false
	owner.visible = true
	MAP = added_map
	Autoloads.current_map = added_map
	Autoloads.current_map.call_deferred("_zoom_recalculate")
	match next_map:
		Autoloads.map_list.start_map:
			match location:
				0:
					global_position = Vector2(0, 0)
		Autoloads.map_list.cave_1:
			match location:
				0:
					global_position = Vector2(0, 0)
				1:
					global_position = Vector2(-32, 8)
		Autoloads.map_list.test_map_1:
			match location:
				0:
					global_position = Vector2(0, 0)
				1:
					global_position = Vector2(912, -208)
		Autoloads.map_list.test_map_2:
			match location:
				0:
					global_position = Vector2(0, 0)
				1:
					global_position = Vector2(24, 16)
				2:
					global_position = Vector2(-1144, 88)
				_:
					global_position = Vector2(0, 0)
		Autoloads.map_list.test_map_3:
			match location:
				0:
					global_position = Vector2(0, 0)
				1:
					global_position = Vector2(24, 16)
				_:
					global_position = Vector2(0, 0)
		Autoloads.map_list.test_map_4:
			match location:
				0:
					global_position = Vector2(0, 0)
				1:
					global_position = Vector2(0, -268)
				2:
					global_position = Vector2(-1608, -64)
		Autoloads.map_list.test_map_5:
			match location:
				0:
					global_position = Vector2(0, 0)
				1:
					global_position = Vector2(-8, 0)
func _initial_map_addition(next_map, location):
	parent.call("_set_data")
	parent.call("_erase_enemies")
	if is_instance_valid(MAP):
		MAP.call_deferred("_erase")
	match next_map:
		Autoloads.map_list.start_map:
			MAP = preload("res://scenes/tile_map/portion1/start_map.tscn").instantiate()
		Autoloads.map_list.cave_1:
			MAP = preload("res://scenes/tile_map/portion1/cave_map_1.tscn").instantiate()
		Autoloads.map_list.test_map_1:
			MAP = preload("res://scenes/tile_map/test_level_map.tscn").instantiate()
		Autoloads.map_list.test_map_2:
			MAP = preload("res://scenes/tile_map/test_level_map_2.tscn").instantiate()
		Autoloads.map_list.test_map_3:
			MAP = preload("res://scenes/tile_map/test_level_map_3.tscn").instantiate()
		Autoloads.map_list.test_map_4:
			MAP = preload("res://scenes/tile_map/test_level_map_4.tscn").instantiate()
		Autoloads.map_list.test_map_5:
			MAP = preload("res://scenes/tile_map/test_level_map_5.tscn").instantiate()
	owner.add_child(MAP)
	_change_map_finish(next_map, location, MAP)
func _change_map(next_map, location):
	parent.call("_set_data")
	owner.visible = false
	parent.call("_erase_enemies")
	if is_instance_valid(MAP):
		MAP.call_deferred("_erase")
	match next_map:
		Autoloads.map_list.start_map:
			Autoloads.loading_screen.call_deferred("_start_scene_load", "res://scenes/tile_map/portion1/start_map.tscn", owner, [next_map, location])
		Autoloads.map_list.cave_1:
			Autoloads.loading_screen.call_deferred("_start_scene_load", "res://scenes/tile_map/portion1/cave_map_1.tscn", owner, [next_map, location])
		Autoloads.map_list.test_map_1:
			Autoloads.loading_screen.call_deferred("_start_scene_load", "res://scenes/tile_map/test_level_map.tscn", owner, [next_map, location])
		Autoloads.map_list.test_map_2:
			Autoloads.loading_screen.call_deferred("_start_scene_load", "res://scenes/tile_map/test_level_map_2.tscn", owner, [next_map, location])
		Autoloads.map_list.test_map_3:
			Autoloads.loading_screen.call_deferred("_start_scene_load", "res://scenes/tile_map/test_level_map_3.tscn", owner, [next_map, location])
		Autoloads.map_list.test_map_4:
			Autoloads.loading_screen.call_deferred("_start_scene_load", "res://scenes/tile_map/test_level_map_4.tscn", owner, [next_map, location])
		Autoloads.map_list.test_map_5:
			Autoloads.loading_screen.call_deferred("_start_scene_load", "res://scenes/tile_map/test_level_map_5.tscn", owner, [next_map, location])
	parent.call("_erase_enemies")
	get_tree().paused = true
func _raid_end():
	fixed_camera = false
	await get_tree().create_timer(0.2).timeout
	parent.call_deferred("_raid_end")
func _raid(map, area):
	match map:
		"test_level_4":
			fixed_camera = true
			camera.call_deferred("_camera_position", -1064.0, -87, false)
			parent.call_deferred("_raid", "test_map_4", area)
		"test_level_4_2":
			fixed_camera = true
			camera.call_deferred("_camera_position", -1064.0, -87, false)
			parent.call_deferred("_raid", "test_map_4_2", area)
		"test_level_5":
			fixed_camera = true
			camera.call_deferred("_camera_position", 312.0, -28, false)
			parent.call_deferred("_raid", "test_map_5", area)
func _end_possess():
	hurt_animation = false
	rotation = 0
	INVINCIBLE  = true
	POSSESS_END = false
	Autoloads.POSSESS_AMOUNT = 0
	$Sprite2D.rotation = 0
	$DamageCollision.rotation = 0
	Autoloads.PLAYER_POSSESS_STOP = true
	Autoloads.PLAYER_POSSESSING = false
	POSSESS_START = true
	DASH_LOCK = false
	stats = DEF_stats
	invincible_timer = 1.2
	invincible_count = true
func _possess_reset():
	Autoloads.PLAYER_POSSESSING = false
func _load_possess_movement():
	falling = false
	fast_fall = false
	velocity = Vector2(0, -300)
	await get_tree().process_frame
	$PossessArea.set_meta("possess_damage", 1)
	foward_fall = true
	current_state = states.LOAD_JUMP
	animation_lock = true
func _attack_knockback(enemy: Node, multiplier: Vector2):
	if enemy.global_position > global_position:
		velocity = Vector2(-100,-100) * multiplier
	if enemy.global_position < global_position:
		velocity = Vector2(100,-100) * multiplier
func _animation_change():
	print(next_animation)
	current_animation = next_animation
	match next_animation:
		animation_enum.FOWARD_FALL_IDLE:
			$AnimatedSprite2D.play("foward_fall_idle")
		animation_enum.FALL_IDLE:
			$AnimatedSprite2D.play("fall_idle")
		animation_enum.START_FALL:
			$AnimatedSprite2D.play("start_fall")
		animation_enum.JUMP:
			$AnimatedSprite2D.play("jump")
		animation_enum.DEFEAT:
			$AnimatedSprite2D.play("defeat")
		animation_enum.DASH_HORIZONTAL:
			$AnimatedSprite2D.play("dash")
		animation_enum.MOVE:
			$AnimatedSprite2D.play("move")
		animation_enum.CROUCH:
			$AnimatedSprite2D.play("crouch")
		animation_enum.INIT_FALL_LAND:
			$AnimatedSprite2D.play("initial_fall_land")
		animation_enum.FALL:
			$AnimatedSprite2D.play("fall")
		animation_enum.HURT:
			$AnimatedSprite2D.play("hurt")
		animation_enum.IDLE:
			$AnimatedSprite2D.play("idle")
		animation_enum.DASH_VERTICAL:
			$AnimatedSprite2D.play("dash_vertical")
		animation_enum.DASH_DIAGONAL:
			$AnimatedSprite2D.play("dash_diagonal")
func _fix_to_idle():
	next_animation = animation_enum.IDLE
func _animation_fix():
	currently_played_animation = $AnimatedSprite2D.animation
	match currently_played_animation:
		"foward_fall_idle":
			if not load_jump_fall_idle:
				_fix_to_idle()
			if is_on_floor():
				fall_stun = true
				load_jump_fall_idle = false
				next_animation = animation_enum.INIT_FALL_LAND
				current_state = states.LONG_FALL_STUN
		"initial_fall_land":
			if $AnimatedSprite2D.frame_progress == 1.0: 
				fall_stun = false
				animation_lock = false
				current_state = states.NORMAL
			if not fall_stun:
				_fix_to_idle()
			if current_state == states.NORMAL:
				fall_stun = false
		"defeat":
			if not defeat_animation:
				_fix_to_idle()
		"dash_vertical":
			if not dashing:
				_fix_to_idle()
		"dash_diagonal":
			if not dashing:
				_fix_to_idle()
		"dash":
			if not dashing:
				_fix_to_idle()
		"crouch":
			if not CROUCH:
				_fix_to_idle()
		"move":
			if not moving:
				_fix_to_idle()
		"fall":
			if not foward_fall:
				_fix_to_idle()
		"start_fall":
			if not start_fall:
				_fix_to_idle()
		"jump":
			if not (jumped or jump_wait):
				_fix_to_idle()
		"fall_idle":
			if not falling:
				_fix_to_idle()
	_fix_to_animation()
func _fast_fall():
	current_state = states.LONG_FALL
	load_jump_fall_idle = true
	next_animation = animation_enum.FOWARD_FALL_IDLE
func _fix_to_animation():
	if not dashing:
		if defeat_animation:
			next_animation = animation_enum.DEFEAT
		elif hurt_animation:
			next_animation = animation_enum.HURT
		elif jumped or jump_wait:
			next_animation = animation_enum.JUMP
		elif load_jump_fall_idle:
			next_animation = animation_enum.FOWARD_FALL_IDLE
		elif fall_stun:
			next_animation = animation_enum.INIT_FALL_LAND
		elif foward_fall:
			next_animation = animation_enum.FALL
		elif falling:
			next_animation = animation_enum.FALL_IDLE
		elif start_fall:
				next_animation = animation_enum.START_FALL
		elif CROUCH:
			next_animation = animation_enum.CROUCH
		elif moving:
			next_animation = animation_enum.MOVE
		else:
			next_animation = animation_enum.IDLE
	else:
		match generized_dash_direction:
			generized_dash_direction_list.HORIZONTAL:
				next_animation = animation_enum.DASH_HORIZONTAL
			generized_dash_direction_list.VERTICAL:
				next_animation = animation_enum.DASH_VERTICAL
			generized_dash_direction_list.DIAGONAL:
				next_animation = animation_enum.DASH_DIAGONAL
func _on_possess_area_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.is_in_group("player_damagable"):
		if not hitstopped:
			previous_velocity = velocity
		hitstop_time = $PossessArea.get_meta("player_hitstop_time")
		hitstopped = true
func _on_attack_collision_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.is_in_group("player_damagable"):
		if not hitstopped:
			previous_velocity = velocity
		hitstop_time = $AttackCollision.get_meta("player_hitstop_time")
		hitstopped = true
func _spinny_movement(direction):
	match stats.individual:
		3:
			if Input.is_action_pressed("interact_stuff"):
				Autoloads.tile_move[stats.individual - 1] = direction * 20
			else:
				Autoloads.tile_move[stats.individual - 1] = direction * 2
		_:
			if Input.is_action_pressed("interact_stuff"):
				Autoloads.tile_move[stats.individual - 1] = direction * 10
			else:
				Autoloads.tile_move[stats.individual - 1] = direction
	if direction:
		Autoloads.spin_moving = true
		$Sprite2D.rotation_degrees += Autoloads.tile_move[stats.individual - 1] * 10
		$DamageCollision.rotation_degrees += Autoloads.tile_move[stats.individual - 1] * 10
	else:
		Autoloads.spin_moving = false
func _animated_enemy_possess():
	pass
