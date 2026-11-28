extends Node2D
class_name ProjectileWeapon

@export var attackDamage: float
@export var initialSpeed: float
@export var shootFrom: Node
@export var projectile: PackedScene
@export var projectileGravity: float
@export var maxLifetime: float
@export var CD: float

var direction: Vector2

var canShoot: bool
var isShot:bool

var shootWhere: Vector2
var startPos: Vector2
var activeProjectiles: Array[Dictionary] = []
var xDisplacement: float
var yDisplacement: float
var time: float

var activeShots: Array[Dictionary] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	startPos = shootFrom.position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	for i in range(activeProjectiles.size() - 1, -1, -1):
		var shot: Dictionary = activeProjectiles[i]
		var p: Node2D = shot["projectile"]

		if not is_instance_valid(p):
			activeProjectiles.remove_at(i)
			continue

		shot["elapsed"] += delta
		moveProjectile(p, shot["start"], shot["direction"], shot["elapsed"])

		if shot["elapsed"] >= maxLifetime:
			p.queue_free()
			activeProjectiles.remove_at(i)



func shoot(where: Vector2) -> void:
	var p := projectile.instantiate() as Node2D
	add_child(p)

	var start: Vector2 = shootFrom.global_position
	var direction := (where - start).normalized()
	p.global_position = start

	activeProjectiles.append({
		"projectile": p,
		"start": start,
		"direction": direction,
		"elapsed": 0.0
	})


func moveProjectile(
	p: Node2D,
	start: Vector2,
	direction: Vector2,
	elapsed: float
) -> void:
	
	var velocity := direction * initialSpeed \
		+ Vector2(0.0, projectileGravity * elapsed)

	p.global_position = start \
		+ direction * initialSpeed * elapsed \
		+ Vector2(0.0, 0.5 * projectileGravity * elapsed * elapsed)

	# Rotate the projectile to face its current direction of travel.
	p.global_rotation = velocity.angle()


func onCDTimeout() -> void:
	canShoot = true
