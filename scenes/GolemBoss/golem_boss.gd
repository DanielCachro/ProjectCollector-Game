extends CharacterBody2D

enum State { SLEEP, RISE, HOVER, DASH_ATTACK, DEATH }
var current_state: State = State.SLEEP

@export var hover_speed: float = 150.0
@export var dash_speed: float = 250.0 
@export var activation_range: float = 150.0 

@onready var player_target = %Player
@onready var hitbox: Area2D = $Hitbox 
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export_group("Audio")
@export var sfx_rise: AudioStream
@export var sfx_dash_attack: AudioStream
@export var sfx_death: AudioStream 

var damaged_bodies: Array = [] 
var attack_timer: float = 0.0
var time_between_attacks: float = 3.0

func _ready() -> void:
	sprite.modulate = Color(1, 1, 1)
	current_state = State.SLEEP
	sprite.flip_h = true
	sprite.play("rise")
	sprite.pause()
	sprite.frame = 0

func _physics_process(delta: float) -> void:
	if player_target == null:
		return 
	
	# prevent flipping if sleeping, rising, or dead
	if velocity.x != 0 and current_state not in [State.SLEEP, State.RISE, State.DEATH]:
		sprite.flip_h = velocity.x < 0

	match current_state:
		State.SLEEP:
			_process_sleep_state()
		State.RISE:
			pass 
		State.HOVER:
			_process_hover_state(delta)
		State.DASH_ATTACK:
			_process_dash_state(delta)
		State.DEATH:
			pass 

	move_and_slide()

func _process_sleep_state():
	velocity = Vector2.ZERO
	var distance = global_position.distance_to(player_target.global_position)
	if distance < activation_range:
		wake_up_boss()

func wake_up_boss():
	current_state = State.RISE
	sprite.play("rise")
	GameState.boss_activated.emit()
	SoundManager.play_sfx(sfx_rise, self)
	await sprite.animation_finished
	current_state = State.HOVER
	sprite.play("idle")

func _process_hover_state(delta: float):
	var target_pos = player_target.global_position + Vector2(0, -115)
	velocity = velocity.lerp((target_pos - global_position).normalized() * hover_speed, 5 * delta)
	
	attack_timer += delta
	if attack_timer >= time_between_attacks:
		start_dash_attack()

# start dash attack
func start_dash_attack():
	var attack_direction = (player_target.global_position - global_position).normalized()
	velocity = attack_direction * dash_speed
	current_state = State.DASH_ATTACK
	attack_timer = 0.0
	damaged_bodies.clear()
	sprite.modulate = Color("fff2cc")
	sprite.play("glow")
	SoundManager.play_sfx(sfx_dash_attack, self)

# end dash atack and start hover state
func _process_dash_state(delta: float):
	attack_timer += delta
	if attack_timer > 1.0: 
		velocity = Vector2.ZERO 
		attack_timer = 0.0 
		current_state = State.HOVER
		sprite.modulate = Color(1, 1, 1)
		sprite.play("idle")

# damage when player enters boss hitbox
func _on_hitbox_body_entered(body: Node2D) -> void:
	if current_state == State.DEATH:
		return

	if body == player_target:
		if not body in damaged_bodies:
			damaged_bodies.append(body)
			
			if body.has_method("take_damage"):
				body.take_damage(1, global_position)

func take_damage(amount: int) -> void:
	if current_state == State.SLEEP or current_state == State.DEATH:
		return 
		
	GameState.diminish_boss_health(amount)
	
	if GameState.boss_life <= 0:
		die()
	else:
		flash_damage()

func flash_damage() -> void:
	sprite.modulate = Color('ff5c5c')
	
	if is_inside_tree():
		await get_tree().create_timer(0.3).timeout
	
	if is_instance_valid(sprite) and current_state != State.DEATH:
		sprite.modulate = Color(1,1,1)

func die() -> void:
	current_state = State.DEATH
	velocity = Vector2.ZERO
	
	# disable hitbox so player dont get hurt by dying boss
	hitbox.set_deferred("monitoring", false)
	
	sprite.modulate = Color(1, 1, 1)
	
	SoundManager.play_sfx(sfx_death, self)
	
	if sprite.sprite_frames.has_animation("die"):
		sprite.play("die")
		await sprite.animation_finished
	
	GameState.victory()
