extends Node2D
@onready var hint: Label = $Hint
@onready var dog: NinePatchRect = $Dog
@onready var plate: Sprite2D = $Plate
@onready var hold: Button = $Hold
@onready var results: Panel = $Results
@onready var restart: Button = $Results/Restart
@onready var final_score: Label = $Results/FinalScore
@onready var crunch: AudioStreamPlayer = $AudioEffects/Crunch
@onready var stretching: AudioStreamPlayer = $AudioEffects/Stretching
@onready var button_click: AudioStreamPlayer = $AudioEffects/ButtonClick
@onready var result_screen: AudioStreamPlayer = $AudioEffects/ResultScreen
@onready var full_score: AudioStreamPlayer = $AudioEffects/FullScore
@onready var low_score: AudioStreamPlayer = $AudioEffects/LowScore
@onready var missed: AudioStreamPlayer = $AudioEffects/Missed
@onready var background_music: AudioStreamPlayer = $BackgroundMusic

const TURNS = 11

func _ready() -> void:
	hold.grab_focus()
	var score = 0
	background_music.play()
	
	for i in range(TURNS): 
		dog.size.x = 360
		plate.position.x = randi_range(500, 810)
		hint.text = "Try %d/%d   Score  %d" % [i + 1,TURNS, score]
		hint.label_settings.font_color = Color.BLACK
		
		await hold.button_down
		var pull = create_tween()
		pull.tween_property(dog, "size:x", 900, 1.8 - i * 0.1)
		stretching.play()
		await hold.button_up
		stretching.stop()
		pull.kill()
		
		
		var hit = abs(dog.size.x - plate.position.x) <= 70
		score += int(hit)
		if hit:
			hint.text = "YOU ATE IT!!"
			crunch.play()
			hint.label_settings.font_color = Color.GREEN
		else :
			hint.text = "AWW YOU MISSED"
			missed.play()
			hint.label_settings.font_color = Color.RED
		
		
		#hint.text = "Chomp!" if hit else "Miss!"
		await get_tree().create_timer(0.5).timeout
	
	hold.hide()
	results.show()
	final_score.text = str("%d / %d Biscuits" % [score, TURNS])
	if score == TURNS :
		full_score.play()
	elif score <= 3:
		low_score.play()
	else:
		result_screen.play()
		
	background_music.stop()
	await restart.pressed
	button_click.play()
	result_screen.stop()
	get_tree().reload_current_scene()
	
	#hint.text = "%d/11 Press to replay" % score
	#await hold.button_up
	#get_tree().reload_current_scene()
