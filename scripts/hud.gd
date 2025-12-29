extends CanvasLayer

# --- ربط نودز البارات (تأكد من صحة المسارات في الـ Scene Tree) ---
@onready var health_bar = $Control/MarginContainer/VBoxContainer/HealthBar
@onready var stamina_bar = $Control/MarginContainer/VBoxContainer/StaminaBar
@onready var stun_bar = $Control/MarginContainer/VBoxContainer/StunBar

func _ready():
	# البحث عن اللاعب في الجروب
	var player = get_tree().get_first_node_in_group("Player")
	
	if player:
		# 1. ربط الإشارات (Signals) اللي في كود البطة بالدوال اللي تحت
		player.health_changed.connect(_on_health_updated)
		player.stamina_changed.connect(_on_stamina_updated)
		player.stun_changed.connect(_on_stun_updated)
		
		# 2. ضبط القيم الابتدائية عشان البارات متظهرش فاضية أول ما تفتح
		health_bar.value = player.current_health
		stamina_bar.value = player.stamina
		stun_bar.value = player.stun_meter
	else:
		print("تحذير: ملقيتش نود في جروب Player!")

# --- دوال التحديث (تشتغل أوتوماتيك أول ما القيمة تتغير في اللاعب) ---

func _on_health_updated(new_val):
	# تحديث بار الهيلث
	health_bar.value = new_val

func _on_stamina_updated(new_val):
	# تحديث بار الاستامينا
	stamina_bar.value = new_val

func _on_stun_updated(new_val):
	# تحديث بار الـ Stun
	stun_bar.value = new_val
