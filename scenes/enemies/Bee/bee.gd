extends Enemy 

@export var fly_height: float = 50.0 
@export var fly_speed: float = 2.0   

var start_y_position: float
var time_counter: float = 0.0
var player: Node2D = null

@onready var sprite = $AnimatedSprite2D

func _ready():
	super() 
	
	start_y_position = global_position.y
	player = get_tree().get_first_node_in_group("player")

func _process(delta):
	if is_dying:
		return

	# flying
	time_counter += delta * fly_speed
	var new_y = start_y_position + sin(time_counter) * fly_height
	global_position.y = new_y
	
	# fliping toward the player
	if player and is_instance_valid(player):
		sprite.flip_h = (player.global_position.x < global_position.x)
