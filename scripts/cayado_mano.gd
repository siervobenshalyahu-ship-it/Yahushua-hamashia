class_name CayadoMano
extends Node3D
## Vara o cayado sujeto de verdad por la mano derecha: cada cuadro sigue la posición del hueso de la mano,
## así que la vara se mueve con el brazo al caminar o golpear y nunca queda flotando al costado.

var esqueleto: Skeleton3D
var hueso: int = -1
var cuerpo: Node3D


static func crear(padre: Node3D, largo: float, con_gancho: bool, color: Color) -> CayadoMano:
	var c := CayadoMano.new()
	padre.add_child(c)
	c.cuerpo = padre
	c.esqueleto = padre.find_child("Skeleton3D", true, false) as Skeleton3D
	if c.esqueleto != null:
		c.hueso = c.esqueleto.find_bone("hand_r")
	var mt := StandardMaterial3D.new()
	mt.albedo_color = color
	var vara := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.026
	cm.bottom_radius = 0.03
	cm.height = largo
	cm.radial_segments = 8
	vara.mesh = cm
	vara.material_override = mt
	vara.position = Vector3(0, largo * 0.5 - 0.9, 0)
	vara.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(vara)
	if con_gancho:
		var g := MeshInstance3D.new()
		var cg := CylinderMesh.new()
		cg.top_radius = 0.022
		cg.bottom_radius = 0.022
		cg.height = 0.3
		cg.radial_segments = 8
		g.mesh = cg
		g.material_override = mt
		g.position = Vector3(-0.1, largo - 0.9, 0)
		g.rotation_degrees.z = 70.0
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.add_child(g)
	c._seguir()
	return c


func _seguir() -> void:
	if esqueleto == null or hueso < 0 or cuerpo == null or not is_instance_valid(esqueleto):
		return
	var mano: Vector3 = esqueleto.global_transform * esqueleto.get_bone_global_pose(hueso).origin
	position = cuerpo.global_transform.affine_inverse() * mano


func _process(_delta: float) -> void:
	_seguir()
