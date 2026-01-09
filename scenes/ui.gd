extends Control

@onready var hearts = [
	$LiveBar/Heart1,
	$LiveBar/Heart2,
	$LiveBar/Heart3,
	$LiveBar/Heart4,
	$LiveBar/Heart5
]

@onready var boss_health_container: Control = $BossHealthContainer
@onready var boss_health_bar: TextureProgressBar = $BossHealthContainer/TextureProgressBar 

func _ready() -> void:
	GameState.player_life_changed.connect(update_hearts)
	update_hearts(GameState.player_life)
	
	GameState.boss_life_changed.connect(update_boss_health)
	GameState.boss_activated.connect(show_boss_bar)
	
	boss_health_bar.max_value = GameState.starting_boss_life
	boss_health_bar.min_value = 0
	boss_health_bar.value = GameState.boss_life
	
	boss_health_container.modulate.a = 0.0
	boss_health_container.visible = true

func update_hearts(current_life: int) -> void:
	for i in range(hearts.size()):
		hearts[i].visible = i < current_life

func update_boss_health(new_health: int) -> void:
	boss_health_bar.value = new_health 

func show_boss_bar() -> void:
	boss_health_container.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(boss_health_container, "modulate:a", 1.0, 1.5)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
