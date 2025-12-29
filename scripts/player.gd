extends CharacterBody3D

# --- الإشارات لربط الـ HUD ---
signal health_changed(new_health)
signal stamina_changed(new_value)
signal stun_changed(new_value)

# --- CONFIG ---
@export_group("Animations")
@export var anim_idle := "metarigAction_002"
@export var anim_run := "metarigAction"
@export var anim_attack_1 := "metarigAction_001"
@export var anim_attack_2 := "metarigAction_003"
@export var anim_heavy := "metarigAction_004"
@export var anim_deflect := "metarigAction_005"
@export var anim_hit := "metarigAction_006"
@export var anim_death := "metarigAction_007"

@export_group("Combat Settings")
@export var move_speed := 7.0
@export var heavy_hold_time := 0.35
@export var attack_anim_speed := 1.0
@export var max_health := 100.0
@export var max_stamina := 100.0
@export var max_stun := 100.0

# --- PARTICLES ---
@export var parry_slash_scene: PackedScene

# --- NODES ---
@onready var animation_player = $duck/AnimationPlayer
@onready var _camera_pivot: Node3D = %CameraPivot
@onready var _camera: Camera3D = %Camera3D
@onready var _duck: Node3D = %duck
@onready var sword_collision = %CollisionShape3D
@onready var player_hurtbox = $PlayerHurtbox
@onready var parry_effects = $ParryEffects

# --- SOUND NODES ---
@onready var sfx_attack = $SfxAttack
@onready var sfx_heavy = $SfxHeavy
@onready var sfx_hit = $SfxHit
@onready var sfx_parry = $SfxParry
@onready var sfx_footsteps = $SfxFootsteps

# --- STATE ---
enum State { MOVE, ATTACK, DEFLECT, HIT, DEAD }
var current_state = State.MOVE
var combo_count := 0
var is_holding_attack := false
var click_hold_timer := 0.0

# --- عدادات الصحة والاستامينا ---
var current_health := 100.0
var stamina := 100.0
var stun_meter := 0.0

# --- عدادات التجديد (Regen) ---
var health_regen_timer := 0.0
var health_regen_wait := 5.0 # ثواني انتظار قبل بدء شحن الدم
var stamina_regen_timer := 0.0
var stamina_regen_wait := 1.5 # ثواني انتظار قبل بدء شحن الاستامينا

# =====================================================
# READY
# =====================================================
func _ready():
	add_to_group("Player") # ضروري لربط الـ HUD
	current_health = max_health
	stamina = max_stamina
	stun_meter = 0.0
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	animation_player.animation_finished.connect(_on_animation_finished)
	
	if player_hurtbox:
		player_hurtbox.area_entered.connect(_on_hurtbox_entered)
	
	if sword_collision:
		sword_collision.disabled = true
	
	stop_footsteps()

# =====================================================
# PHYSICS PROCESS
# =====================================================
func _physics_process(delta):
	if current_state == State.DEAD:
		return
	
	# تشغيل العدادات (تجديد الصحة والاستامينا)
	handle_timers(delta)
	
	if is_holding_attack:
		click_hold_timer += delta
	
	if current_state == State.MOVE:
		handle_movement(delta)
		handle_combat_input()
	else:
		stop_footsteps()
		velocity = velocity.move_toward(Vector3.ZERO, 15.0 * delta)
		move_and_slide()

# =====================================================
# 1. دالة العدادات (Regeneration)
# =====================================================
func handle_timers(delta):
	# تجديد الصحة تلقائياً
	health_regen_timer += delta
	if health_regen_timer >= health_regen_wait and current_health < max_health:
		current_health = min(current_health + 5.0 * delta, max_health)
		emit_signal("health_changed", current_health)

	# تجديد الاستامينا تلقائياً
	stamina_regen_timer += delta
	if stamina_regen_timer >= stamina_regen_wait and stamina < max_stamina:
		stamina = min(stamina + 20.0 * delta, max_stamina)
		emit_signal("stamina_changed", stamina)

# =====================================================
# MOVEMENT & INPUT
# =====================================================
func _input(event):
	if current_state == State.DEAD: return
	
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: return

	# الهجوم
	if event.is_action_pressed("left_click"):
		if stamina >= 10: # شرط وجود حد أدنى للاستامينا للهجوم
			is_holding_attack = true
			click_hold_timer = 0.0
	
	if event.is_action_released("left_click"):
		if is_holding_attack:
			handle_attack_release()
			is_holding_attack = false

	# الصد (باري)
	if event.is_action_pressed("right_click") and current_state == State.MOVE:
		if stamina >= 5:
			current_state = State.DEFLECT
			stamina -= 5.0
			stamina_regen_timer = 0.0 # إعادة ضبط عداد تجديد الاستامينا
			emit_signal("stamina_changed", stamina)
			stop_footsteps()
			play_sfx(sfx_attack, 1.2)
			animation_player.play(anim_deflect, 0.1, 1.2)

	if event is InputEventMouseMotion:
		_camera_pivot.rotation.x -= event.relative.y * 0.003
		_camera_pivot.rotation.y -= event.relative.x * 0.003
		_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, -1.2, 1.2)

func handle_movement(delta):
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var dir = (_camera_pivot.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	velocity.x = dir.x * move_speed
	velocity.z = dir.z * move_speed
	move_and_slide()
	
	if dir.length() > 0.1:
		_duck.look_at(global_position + dir, Vector3.UP)
		animation_player.play(anim_run, 0.2, 1.0)
		start_footsteps()
	else:
		animation_player.play(anim_idle, 0.2, 1.0)
		stop_footsteps()

func handle_combat_input():
	# يمكن إضافة لوجيك إضافي هنا إذا لزم الأمر
	pass

# =====================================================
# ACTIONS (ATTACK / SFX / PARRY)
# =====================================================
func handle_attack_release():
	current_state = State.ATTACK
	stop_footsteps()
	
	# استهلاك الاستامينا عند الضرب
	stamina -= 15.0
	stamina_regen_timer = 0.0
	emit_signal("stamina_changed", stamina)
	
	if sword_collision: 
		sword_collision.set_deferred("disabled", false)
	
	if click_hold_timer >= heavy_hold_time:
		play_sfx(sfx_heavy, 0.8)
		animation_player.play(anim_heavy, 0.1, attack_anim_speed)
	else:
		play_sfx(sfx_attack, 1.0)
		combo_count = (combo_count % 2) + 1
		var anim = anim_attack_1 if combo_count == 1 else anim_attack_2
		animation_player.play(anim, 0.1, attack_anim_speed)

func play_sfx(player_node, base_pitch):
	if player_node:
		player_node.pitch_scale = base_pitch + randf_range(-0.1, 0.1)
		player_node.play()

func stop_footsteps():
	if sfx_footsteps and sfx_footsteps.playing: sfx_footsteps.stop()

func start_footsteps():
	if sfx_footsteps and not sfx_footsteps.playing: sfx_footsteps.play()

func play_parry_slash_effect(hit_pos):
	if not parry_slash_scene: return
	var slash = parry_slash_scene.instantiate()
	parry_effects.add_child(slash)
	slash.global_position = hit_pos
	slash.look_at(hit_pos + -global_transform.basis.z, Vector3.UP)
	if slash is GPUParticles3D:
		slash.restart()
		slash.emitting = true
	await get_tree().create_timer(0.5).timeout
	slash.queue_free()

# =====================================================
# DAMAGE / DEATH
# =====================================================
func _on_hurtbox_entered(area):
	if current_state == State.DEAD: return
	
	if area.is_in_group("EnemyWeapon"):
		if current_state == State.DEFLECT:
			play_sfx(sfx_parry, 1.0)
			play_parry_slash_effect(area.global_position)
			print("⚔️ PARRY!")
		else:
			take_damage(20)

func take_damage(amount):
	stop_footsteps()
	current_health -= amount
	health_regen_timer = 0.0 # تصفير عداد الريجن عند أخذ ضرر
	emit_signal("health_changed", current_health)
	play_sfx(sfx_hit, 1.0)
	
	if current_health <= 0:
		die() # استدعاء دالة الموت المستقلة لضمان التنظيم
	else:
		current_state = State.HIT
		animation_player.play(anim_hit, 0.1, 1.0)

func die():
	current_state = State.DEAD
	animation_player.play(anim_death, 0.2, 1.0)
	
	# استدعاء شاشة الموت من الجروب
	var death_ui = get_tree().get_first_node_in_group("DeathUI")
	if death_ui:
		death_ui.play_death_sequence()
	else:
		print("Error: DeathUI group not found!")

func _on_animation_finished(_anim_name):
	if current_state == State.DEAD: return
	if sword_collision:
		sword_collision.set_deferred("disabled", true)
	current_state = State.MOVE
