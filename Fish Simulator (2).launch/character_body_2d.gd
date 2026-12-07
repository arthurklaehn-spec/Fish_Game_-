extends CharacterBody2D
# extends bedeutet, dass unser Fisch die Eigenschaften von CharacterBody2D benutzt.
# CharacterBody2D ist eine Art Objekt in Godot, das sich bewegen kann.
# 2D bedeutet, dass das Spiel nur Höhe und Breite hat.


# Einstellungen für die Geschwindigkeit
# @export bedeutet, dass wir diese Werte direkt im Godot-Editor ändern können,
# ohne den Code bearbeiten zu müssen.
# Zum Beispiel können wir dort die Schwimmgeschwindigkeit erhöhen.

@export var swim_speed = 35.0 # Normale Schwimmgeschwindigkeit
@export var burst_speed = 70.0 # Geschwindigkeit beim schnellen Schwimmen
@export var turn_speed = 2.0 # Wie schnell sich der Fisch dreht


# Einstellungen für Richtungsänderungen
@export var min_change_time = 2.0 # Kürzeste Wartezeit bis zur neuen Richtung
@export var max_change_time = 5.0 # Längste Wartezeit bis zur neuen Richtung


# Name der Schwimm-Animation
@export var swim_animation_name = "swim"


# Einstellungen für die Auf-und-ab-Bewegung
@export var bob_amplitude = 8.0 # Wie stark sich der Fisch auf und ab bewegt
@export var bob_frequency = 2.0 # Wie schnell diese Bewegung ist


# Einstellungen für den Geschwindigkeitsschub
@export var burst_chance = 0.02 # Chance, dass der Fisch schneller schwimmt
@export var burst_duration = 1 # Wie lange der Fisch schneller schwimmt


# @onready bedeutet, dass diese Zeile ausgeführt wird,
# sobald der Fisch bereit ist.
# $AnimatedSprite2D findet die Animation des Fisches.
@onready var anim_sprite = $AnimatedSprite2D


# var bedeutet, dass wir eine Variable erstellen.
# Eine Variable speichert Informationen.

var target_direction = Vector2.RIGHT # Richtung, in die der Fisch schwimmt
var timer = 0.0 # Zeit bis zur nächsten Richtungsänderung
var time_passed = 0.0 # Zeit seit dem Start

var current_speed = 70.0 # Aktuelle Geschwindigkeit
var burst_timer = 0.0 # Zeit, die der Geschwindigkeitsschub noch dauert


# func bedeutet, dass wir eine Funktion erstellen.
# Eine Funktion ist ein Teil des Codes, der eine bestimmte Aufgabe erledigt.

# Diese Funktion läuft, wenn der Fisch startet.
func _ready():
	current_speed = swim_speed

	# Wenn die Schwimm-Animation existiert, wird sie gestartet.
	if anim_sprite.sprite_frames.has_animation(swim_animation_name):
		anim_sprite.play(swim_animation_name)
	else:
		anim_sprite.play()

	# Der Fisch bekommt eine zufällige Schwimmrichtung.
	_pick_new_direction()

	# Die Startzeit wird zufällig gewählt.
	time_passed = randf() * 10


# Diese Funktion läuft während des Spiels immer wieder.
func _physics_process(delta):

	# delta ist die Zeit seit dem letzten Bild.
	# Damit können Bewegungen gleichmäßig ablaufen.

	time_passed += delta # Die Zeit wird weitergezählt
	timer -= delta # Der Timer wird kleiner
	burst_timer -= delta # Der Geschwindigkeitsschub-Timer wird kleiner


	# if bedeutet "wenn".
	# Wenn der Timer bei 0 angekommen ist, ändert der Fisch seine Richtung.
	if timer <= 0:
		_pick_new_direction()


	# Manchmal schwimmt der Fisch für kurze Zeit schneller.
	if burst_timer <= 0:
		if randf() < burst_chance:
			burst_timer = burst_duration


	# Wenn der Geschwindigkeitsschub aktiv ist, schwimmt der Fisch schneller.
	# Sonst benutzt er seine normale Geschwindigkeit.
	if burst_timer > 0:
		current_speed = burst_speed
	else:
		current_speed = swim_speed


	# Der Fisch dreht sich langsam in seine neue Richtung.
	var angle = target_direction.angle()
	rotation = lerp_angle(rotation, angle, turn_speed * delta)


	# Wenn der Fisch nach links schwimmt, wird er gespiegelt.
	if cos(rotation) < 0:
		anim_sprite.flip_v = true
	else:
		anim_sprite.flip_v = false


	# Hier wird berechnet, wie sich der Fisch vorwärts bewegt.
	var forward = Vector2.RIGHT.rotated(rotation) * current_speed


	# Hier wird die Auf-und-ab-Bewegung berechnet.
	var bob = cos(time_passed * bob_frequency) * bob_amplitude


	# velocity speichert, wie schnell und in welche Richtung sich der Fisch bewegt.
	velocity = forward + Vector2.UP * bob


	# move_and_slide bewegt den Fisch.
	# Dabei werden auch Zusammenstöße erkannt.
	move_and_slide()


	# Wenn der Fisch eine Wand berührt, ändert er seine Richtung.
	if get_slide_collision_count() > 0:

		# Hier wird der Zusammenstoß gespeichert.
		var collision = get_slide_collision(0)

		# Der Fisch dreht sich von der Wand weg.
		target_direction = target_direction.bounce(collision.get_normal())

		# Danach wartet er eine zufällige Zeit bis zur nächsten Richtungsänderung.
		timer = randf_range(min_change_time, max_change_time)


# Diese Funktion sucht eine neue zufällige Richtung aus.
func _pick_new_direction():

	# Die Wartezeit bis zur nächsten Richtungsänderung wird zufällig gewählt.
	timer = randf_range(min_change_time, max_change_time)

	# x steht für links und rechts.
	# y steht für oben und unten.
	# randf_range wählt eine zufällige Zahl zwischen -1 und 1.
	var x = randf_range(-1, 1)
	var y = randf_range(-1, 1)

	# Vector2 erstellt eine Richtung aus den beiden Werten.
	# normalized sorgt dafür, dass die Geschwindigkeit nicht von der Richtung abhängt.
	target_direction = Vector2(x, y).normalized()
