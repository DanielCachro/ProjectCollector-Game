extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const LAYER_PLATFORMS = 2
const KNOCKBACK_POWER = 200.0 
const KNOCKBACK_JUMP = -150.0 

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player = $AnimationPlayer
@onready var sword_hitbox = $WeaponHolder/WeaponPivot/SwordHitbox
@onready var weapon_holder = $WeaponHolder 

@export_group("Audio")
@export var sfx_jump: AudioStream 
@export var sfx_attack: AudioStream  
@export var sfx_hurt: AudioStream    
@export var sfx_through_platform: AudioStream    
@export var sfx_death: AudioStream 

var is_dropping: bool = false
var is_hurt: bool = false 
var is_turning: bool = false 
var is_facing_right: bool = true 
var is_attacking: bool = false
var is_dead: bool = false 
var attack_damage: int = 10

func _ready():
	$WeaponHolder/WeaponPivot/SwordHitbox/CollisionShape2D.disabled = true
	update_weapon_direction()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_dead:
		move_and_slide() # allow body to fall via gravity
		# block everything when player dead
		return

	# block moving when knockback (not is_hurt)
	if not is_hurt:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			SoundManager.play_sfx(sfx_jump, self)
			
		if is_on_floor() and not is_dropping:
			if Input.is_action_just_pressed("down"):
				drop_through_platform(0.0)
			elif Input.is_action_pressed("down"):
				drop_through_platform(0.15)

		@warning_ignore("confusable_local_declaration")
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

		handle_input()

	move_and_slide()
	
	# --- ANIMATION HANDLING ---
	if is_hurt:
		return 
	
	if is_turning:
		return 
	
	# handling animations
	var direction = Input.get_axis("left", "right")
	if direction != 0 and not is_hurt:
		if (direction > 0 and not is_facing_right) or (direction < 0 and is_facing_right):
			play_turn_animation(direction > 0)
		else:
			animated_sprite.play("run")
	elif direction == 0 and not is_attacking:
		animated_sprite.play("idle")

func play_turn_animation(going_right: bool) -> void:
	is_turning = true
	is_facing_right = going_right
	update_weapon_direction()
	animated_sprite.play("turn")
	await animated_sprite.animation_finished
	animated_sprite.flip_h = not is_facing_right 
	is_turning = false
	if is_inside_tree() and not is_hurt and not is_dead: 
		if Input.get_axis("left", "right") != 0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")

func update_weapon_direction():
	if is_facing_right:
		weapon_holder.scale.x = 1
	else:
		weapon_holder.scale.x = -1

func is_standing_on_platform() -> bool:
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider is CollisionObject2D:
			if collider.get_collision_layer_value(LAYER_PLATFORMS):
				return true
	return false

func drop_through_platform(delay_time: float) -> void:
	if not is_standing_on_platform():
		return
	is_dropping = true
	if delay_time > 0.0:
		await get_tree().create_timer(delay_time).timeout
	if Input.is_action_pressed("down"):
		set_collision_mask_value(LAYER_PLATFORMS, false)
		SoundManager.play_sfx(sfx_through_platform, self)
		await get_tree().create_timer(0.1).timeout
		set_collision_mask_value(LAYER_PLATFORMS, true)
	is_dropping = false

func take_damage(damage_amount: int, source_position: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return 
		
	GameState.diminish_health(damage_amount)
	
	if GameState.player_life <= 0:
		die()
		return 

	SoundManager.play_sfx(sfx_hurt, self)
	
	if not is_inside_tree():
		return

	is_hurt = true
	animated_sprite.play("hit")
	
	# knockback logic
	if source_position != Vector2.ZERO:
		var knock_dir = 1
		if global_position.x < source_position.x:
			knock_dir = -1
		
		velocity.x = knock_dir * KNOCKBACK_POWER
		velocity.y = KNOCKBACK_JUMP
	
	if is_turning:
		is_turning = false
		is_facing_right = not is_facing_right
		animated_sprite.flip_h = not is_facing_right
		update_weapon_direction()
	
	await animated_sprite.animation_finished
	
	is_hurt = false
	
	if not is_dead:
		velocity = Vector2.ZERO
	
	if is_inside_tree() and not is_dead:
		if Input.get_axis("left", "right") != 0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")

func die() -> void:
	is_dead = true
	velocity.x = 0 
	
	# diable collisiont on layer 1 to prevent enemies to move dead body (collisions with ground are still here)
	set_collision_layer_value(1, false) 
	
	SoundManager.play_global_sfx(sfx_death, global_position)
	
	if animated_sprite.sprite_frames.has_animation("die"):
		animated_sprite.play("die")
		await animated_sprite.animation_finished
		await get_tree().create_timer(0.8).timeout
	
	GameState.game_over()

func handle_input():
	if Input.is_action_just_pressed("attack") and not is_attacking:
		perform_attack()

func perform_attack():
	is_attacking = true
	SoundManager.play_sfx(sfx_attack, self)
	
	animation_player.play("attack_swing")
	await animation_player.animation_finished
	is_attacking = false
	if animation_player.has_animation("RESET"):
		animation_player.play("RESET")

func _on_sword_hitbox_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(attack_damage)
