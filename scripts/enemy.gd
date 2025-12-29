extends CharacterBody3D

# --- إعدادات قابلة للتعديل من الـ Inspector ---
@export var speed := 3.5
@export var attack_range := 2.2
@export var max_health := 100
@export var parry_threshold := 1.8 # لو البطة ضربت والعدو مخدش ضرر بقاله مدة، هيعمل باري
@export var anim_speed := 1.1

# --- النودز ---
@onready var anim_player = $enemy/AnimationPlayer2

# --- المتغيرات الداخلية ---
var player: CharacterBody3D
var current_health: int
var attack_timer := 0.0
var time_since_last_hit := 5.0 
var is_dead := false
var is_taking_damage := false
var is_parrying := false

func _ready():
	add_to_group("Enemy") # مهم عشان لو أي سيستم تاني محتاج يدور على الأعداء
	current_health = max_health
	
	# البحث عن البطة (اللاعب)
	player = get_tree().get_first_node_in_group("Player")
	
	# ربط منطقة الإصابة (Hurtbox)
	if has_node("Hurtbox"):
		$Hurtbox.area_entered.connect(_on_hurtbox_area_entered)

func _physics_process(delta):
	time_since_last_hit += delta
	
	if is_dead: return
	
	# لو العدو بيتضرب أو بيعمل باري، حركته بتقف مؤقتاً
	if is_taking_damage or is_parrying:
		velocity = velocity.move_toward(Vector3.ZERO, 10.0 * delta)
		move_and_slide()
		return
	
	if not player: return
	
	if attack_timer > 0: 
		attack_timer -= delta

	# تحديد موقع البطة (على نفس مستوى الأرض)
	var player_pos = Vector3(player.global_position.x, global_position.y, player.global_position.z)
	var dist = global_position.distance_to(player_pos)

	if dist > attack_range:
		# مطاردة البطة
		var dir = (player_pos - global_position).normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
		
		# العدو يبص للبطة وهو بيجري
		look_at(player_pos, Vector3.UP)
		
		if not is_attacking(): 
			anim_player.play("metarigAction", 0.2, anim_speed) # أنيميشن الجري
	else:
		# لو وصل لمسافة الهجوم
		velocity = Vector3.ZERO
		look_at(player_pos, Vector3.UP)
		
		if attack_timer <= 0:
			perform_attack() # تنفيذ الهجوم
		elif not is_attacking():
			anim_player.play("metarigAction_002", 0.2, 1.0) # أنيميشن الوقوف (Idle)
			
	move_and_slide()

# دالة للتأكد هل العدو في حالة هجوم حالياً؟
func is_attacking():
	var cur = anim_player.current_animation
	return cur in ["metarigAction_001", "metarigAction_003", "metarigAction_004"]

# تنفيذ هجوم عشوائي من 3 ضربات
func perform_attack():
	attack_timer = 2.5 # وقت انتظار بين الهجمات
	var anims = ["metarigAction_001", "metarigAction_003", "metarigAction_004"]
	anim_player.play(anims[randi() % 3], 0.1, anim_speed)

# الحساس المسؤول عن تلقي الضربات من البطة
func _on_hurtbox_area_entered(area):
	if is_dead or is_parrying: return
	
	# التأكد إن اللي خبط العدو هو سلاح البطة
	if area.is_in_group("PlayerWeapon"):
		var p = area.get_owner()
		
		# ربط مع كود البطة الجديد: التأكد إن البطة في حالة هجوم (State.ATTACK = 1)
		if p and p.has_method("die"):
			if p.current_state != 1: # لو البطة مش بتهاجم فعلياً، الضربة متتحسبش
				return
		
		# لو العدو مخدش ضربة بقاله فترة، هيعمل "باري" (يصد ضربة البطة)
		if time_since_last_hit > parry_threshold:
			is_parrying = true
			anim_player.play("metarigAction_005", 0.1, 1.2) # أنيميشن الباري
			await anim_player.animation_finished
			is_parrying = false
		else:
			# لو مالحقش يصد، ياخد ضرر عادي
			take_damage(20)
			
		time_since_last_hit = 0.0

# دالة نقص الصحة
func take_damage(amount):
	current_health -= amount
	
	if current_health <= 0:
		# لو مات
		is_dead = true
		anim_player.play("metarigAction_007") # أنيميشن الموت
		# تعطيل التصادم عشان البطة متخبطش في جثة العدو
		if has_node("CollisionShape3D"):
			$CollisionShape3D.set_deferred("disabled", true)
	else:
		# لو لسه عايش بياخد رد فعل الإصابة (Hit Stun)
		is_taking_damage = true
		anim_player.play("metarigAction_006", 0.1, 1.2)
		await anim_player.animation_finished
		is_taking_damage = false
