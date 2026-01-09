extends Enemy

@export var move_speed: float = 50.0

var direction: int = 1 

@onready var sprite = $AnimatedSprite2D 

func _ready():
	super() 
	update_flip()

func _physics_process(delta):
	if is_dying:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_on_wall():
		direction *= -1
		update_flip()

	velocity.x = direction * move_speed
	move_and_slide()

func update_flip():
	if sprite:
		sprite.flip_h = (direction < 0)
