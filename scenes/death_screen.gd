extends CanvasLayer

# --- ربط النودز ---
@onready var anim_player = $AnimationPlayer
# تأكد إن المسار ده يطابق ترتيب النودز عندك في الـ Scene Tree
@onready var buttons_container = $CenterContainer/VBoxContainer/ButtonsContainer
@onready var background_rect = $BackgroundRect

func _ready():
	# 1. إضافة الشاشة لجروب "DeathUI" عشان البطة تقدر تلاقيها
	add_to_group("DeathUI")
	
	# 2. إخفاء الشاشة في بداية اللعبة
	hide()
	
	# 3. ربط أزرار "إعادة المحاولة" و"الخروج" بالكود
	$CenterContainer/VBoxContainer/ButtonsContainer/RestartButton.pressed.connect(_on_restart_pressed)
	$CenterContainer/VBoxContainer/ButtonsContainer/QuitButton.pressed.connect(_on_quit_pressed)

# الدالة اللي البطة بتناديها أول ما تموت
func play_death_sequence():
	# إظهار الـ CanvasLayer
	show()
	
	# حل مشكلة الماوس: إظهار الماوس وتحريره عشان نعرف نضغط على الأزرار
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE) 
	
	# تصفير شفافية الأزرار (عشان تظهر تدريجياً مع الأنيميشن)
	buttons_container.modulate.a = 0
	
	# تشغيل أنيميشن الموت (اللي فيه السواد والكانجي وكلمة Death)
	anim_player.play("show_death")
	
	# إيقاف زمن اللعبة (عشان البطة والعدو يثبتوا مكانهم)
	# ملحوظة: لازم الـ Process Mode للنود دي يكون "Always" من الـ Inspector
	get_tree().paused = true 

# دالة زرار "Get your Honor" (إعادة المحاولة)
func _on_restart_pressed():
	# 1. فك تجميد اللعبة أولاً
	get_tree().paused = false 
	
	# 2. إعادة تحميل المرحلة الحالية من الصفر
	get_tree().reload_current_scene()

# دالة زرار "Be a Baby" (الخروج)
func _on_quit_pressed():
	# الخروج من اللعبة تماماً
	get_tree().quit()
