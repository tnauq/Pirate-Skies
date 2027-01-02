extends Node3D
## Palette shared across the island watch. Local -Z faces the player.
var brain: SailorBrain
var legs: Array[Node3D] = []
var arm := Node3D.new()
var blade: Node3D
var pistol: Node3D
var flash: Node3D
var timer := 0.0
var phase := 0.0

static func block(parent: Node3D,p: Vector3,size: Vector3,color: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color*0.38
	mesh.material = mat
	var item := MeshInstance3D.new()
	item.mesh = mesh
	parent.add_child(item)
	item.position = p
	return item

func outfit(coat: String) -> void:
	for side: int in [-1,1]:
		var leg := Node3D.new()
		add_child(leg)
		legs.append(leg)
		leg.position = Vector3(0.13*side,0.8,0)
		block(leg,Vector3(0,-0.24,0),Vector3(.21,.48,.23),"364259")
		block(leg,Vector3(0,-.59,-.02),Vector3(.22,.39,.28),"312338")
		block(leg,Vector3(0,-.72,-.09),Vector3(.23,.16,.35),"241b2d")
	block(self,Vector3(0,1.08,0),Vector3(.54,.66,.36),coat)
	block(self,Vector3(0,1.19,-.2),Vector3(.1,.54,.07),"ebb574").rotation.z = -.55
	block(self,Vector3(0,.94,0),Vector3(.58,.12,.41),"352438")
	block(self,Vector3(0,.94,-.22),Vector3(.14,.1,.06),"ffbc5c")
	block(self,Vector3(0,1.56,0),Vector3(.36,.38,.34),"bd744b")
	block(self,Vector3(0,1.45,-.14),Vector3(.38,.17,.19),"452537")
	block(self,Vector3(0,1.61,-.18),Vector3(.37,.06,.04),"241c31")
	block(self,Vector3(0,1.71,0),Vector3(.65,.08,.52),"26213b")
	block(self,Vector3(0,1.81,0),Vector3(.4,.17,.36),"423251")
	block(self,Vector3(0,1.77,0),Vector3(.42,.06,.38),"efae43")
	block(self,Vector3(.34,1.13,0),Vector3(.18,.56,.2),coat)
	add_child(arm)
	arm.position = Vector3(-.34,1.32,0)
	block(arm,Vector3(0,0,-.24),Vector3(.18,.19,.5),coat)
	block(arm,Vector3(0,0,-.53),Vector3(.16,.16,.16),"b57148")
	pistol = block(arm,Vector3(0,.1,-.67),Vector3(.1,.13,.42),"362c38")
	flash = block(arm,Vector3(0,.1,-.93),Vector3(.2,.2,.24),"ffdd69")
	blade = block(arm,Vector3(0,.3,-.72),Vector3(.06,.8,.11),"b6efff")
	blade.rotation.x = -.5

func animate(dt: float,travel: float,attack: String) -> void:
	position = brain.world(Transform3D.IDENTITY)
	rotation.y = atan2(-brain.facing.x,-brain.facing.y)
	phase += travel*5
	legs[0].rotation.x = sin(phase)*0.54 if travel>0 else 0.0
	legs[1].rotation.x = -legs[0].rotation.x
	timer = 0.32 if attack!="" else maxf(timer-dt,0)
	blade.visible = brain.weapon=="cutlass"
	pistol.visible = not blade.visible
	flash.visible = pistol.visible and timer>0.22
	arm.rotation.x = (-0.9 if not brain.alert else -0.1)+timer*1.2
	arm.rotation.y = (timer*6-0.8) if blade.visible else 0.0
