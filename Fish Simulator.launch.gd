extends CharacterBody2D

# extends bedeutet, dass unser Fisch die Eigenschaften
# von CharacterBody2D benutzt.
# CharacterBody2D ist ein Objekt, das sich in einem 2D-Spiel bewegen kann.


# @export bedeutet, dass wir diese Werte im Godot-Editor ändern können,
# ohne den Code selbst zu verändern.
#
# var bedeutet, dass wir eine Variable erstellen.
# Eine Variable speichert einen Wert.
#
# float bedeutet, dass die Variable Zahlen mit Komma speichern kann,
# zum Beispiel 3.5 oder 100.0.

@export var swim_speed: float = 100.0 # Geschwindigkeit des Fisches
@export var turn_speed: float = 3.5 # Wie schnell sich der Fisch dreht
@export var min_change_time: float = 1.5 # Kürzeste Zeit bis zur neuen Richtung
@export var max_change_time: float = 3.5 # Längste Zeit bis zur neuen Richtung
@export var swim_animation_name: String = "swim" # Name der Schwimm-Animation

# Einstellungen für die Auf-und-ab-Bewegung
@export var bob_amplitude: float = 15.0 # Wie stark sich der Fisch auf und ab bewegt
@export var bob_frequency: float = 3.0 # Wie schnell er sich auf und ab bewegt


# @onready bedeutet, dass diese Variable erst geladen wird,
# wenn der Fisch bereit ist.
#
# $AnimatedSprite2D findet das Animations-Objekt unseres Fisches.
# AnimatedSprite2D ist für die Animationen zuständig.
#
# : AnimatedSprite2D sagt Godot, welche Art von Objekt hier gespeichert wird.
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D


# Hier speichern wir wichtige Informationen über den Fisch.
#
# Vector2 bedeutet, dass wir zwei Werte für eine Richtung benutzen:
# X = links und rechts
# Y = oben und unten

var target_direction: Vector2 = Vector2.RIGHT # Richtung des Fisches
var timer: float = 0.0 # Zeit bis zur nächsten Richtungsänderung
var time_passed: float = 0.0 # Zeit seit dem Start


# func bedeutet, dass wir eine Funktion erstellen.
# Eine Funktion ist ein Teil des Codes, der eine bestimmte Aufgabe erledigt.
#
# _ready wird einmal ausgeführt, wenn der Fisch startet.
# -> void bedeutet, dass die Funktion keinen Wert zurückgibt.
func _ready() -> void:

	# Wenn es die Schwimm-Animation gibt, wird sie gestartet.
	#
	# if bedeutet "wenn".
	# and bedeutet "und". Beide Bedingungen müssen stimmen.
	if anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation(swim_animation_name):
		anim_sprite.play(swim_animation_name)

	# Wenn es die Animation nicht gibt, wird eine andere verfügbare
	# Animation abgespielt.
	else:
		anim_sprite.play()

	# Der Fisch bekommt eine zufällige Richtung.
	_pick_new_direction()

	# Die Startzeit wird zufällig gewählt.
	# randf() gibt eine zufällige Zahl zwischen 0 und 1 zurück.
	time_passed = randf() * 10.0


# Diese Funktion läuft während des Spiels immer wieder.
# delta ist die Zeit seit dem letzten Bild.
# Dadurch kann Godot die Bewegung richtig berechnen.
func _physics_process(delta: float) -> void:

	# Die Zeit wird weitergezählt.
	time_passed += delta

	# Der Timer wird kleiner.
	timer -= delta

	# Wenn der Timer bei 0 angekommen ist,
	# bekommt der Fisch eine neue Richtung.
	if timer <= 0.0:
		_pick_new_direction()


	# Der Fisch dreht sich langsam in seine neue Richtung.
	#
	# angle() berechnet den Winkel der Richtung.
	# lerp_angle() sorgt für eine flüssige Drehung.
	var target_angle := target_direction.angle()
	rotation = lerp_angle(rotation, target_angle, turn_speed * delta)


	# Wenn der Fisch nach links schwimmt,
	# wird seine Animation gespiegelt.
	#
	# cos() hilft herauszufinden, in welche Richtung
	# der Fisch schaut.
	anim_sprite.flip_v = cos(rotation) < 0


	# Hier wird berechnet, wie sich der Fisch vorwärts bewegt.
	#
	# Vector2.RIGHT bedeutet nach rechts.
	# rotated(rotation) dreht diese Richtung.
	# * swim_speed bestimmt die Geschwindigkeit.
	var forward := Vector2.RIGHT.rotated(rotation) * swim_speed


	# Hier wird die Auf-und-ab-Bewegung berechnet.
	#
	# cos() erzeugt eine wellenförmige Bewegung.
	# bob_frequency bestimmt die Geschwindigkeit der Welle.
	# bob_amplitude bestimmt, wie stark die Bewegung ist.
	var bob := Vector2.UP * cos(time_passed * bob_frequency) * bob_amplitude


	# velocity speichert, wie schnell und in welche Richtung
	# sich der Fisch bewegen soll.
	velocity = forward + bob


	# Bewegt den Fisch im Spiel.
	move_and_slide()


	# Wenn der Fisch eine Wand berührt,
	# ändert er seine Schwimmrichtung.
	if get_slide_collision_count() > 0:

		# Speichert den Zusammenstoß mit der Wand.
		var collision := get_slide_collision(0)

		# Der Fisch dreht sich von der Wand weg.
		# bounce() berechnet die neue Richtung.
		# normalized() sorgt für eine normale Richtungslänge.
		target_direction = target_direction.bounce(collision.get_normal()).normalized()

		# Die Zeit bis zur nächsten Richtungsänderung
		# wird zufällig neu gewählt.
		timer = randf_range(min_change_time, max_change_time)


# Diese Funktion gibt dem Fisch eine zufällige Richtung.
func _pick_new_direction() -> void:

	# Wählt eine zufällige Wartezeit zwischen den beiden Werten.
	# randf_range() bedeutet: zufällige Zahl zwischen zwei Zahlen.
	timer = randf_range(min_change_time, max_change_time)

	# Hier wird eine zufällige Richtung erstellt.
	# Der erste Wert ist für links und rechts.
	# Der zweite Wert ist für oben und unten.
	#
	# Der Fisch bewegt sich dadurch mehr nach links und rechts
	# als nach oben und unten.
	target_direction = Vector2(
		randf_range(-1.0, 1.0),
		randf_range(-0.35, 0.35)
	).normalized()
