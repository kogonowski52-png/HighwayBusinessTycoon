extends RefCounted
## Analytic two-link arms. Contact points are world coordinates, so a change
## of camera or framerate cannot twist the tray or detach a hand.
const Actor = preload("res://scripts/customers/customer_manager.gd")
const Clips = preload("res://scripts/art/character_clips.gd")

static func animate(actor: Actor, clip: String, phase: float, lean := 0.0, gaze := 0.0, nod := 0.0) -> void:
	# Report the sampled cycle just like Actor.play for animated clips.
	actor.cycles = clip
	var skeleton := actor.skeleton
	var pose := Clips.pose(clip,phase)
	pose.spine.x += lean
	pose.head.y += gaze
	pose.head.x += nod
	for bone in skeleton.get_bone_count():
		var name := skeleton.get_bone_name(bone)
		var rest := skeleton.get_bone_rest(bone)
		var rotation: Vector3 = pose.get(name,Vector3.ZERO)
		skeleton.set_bone_pose_rotation(bone,rest.basis.get_rotation_quaternion() * Quaternion.from_euler(rotation * PI/180.0))
		if name == "pelvis":
			skeleton.set_bone_pose_position(bone,rest.origin + Vector3(pose.get("balance",0),pose.get("bounce",0),0))

static func centre(left: bool) -> Vector3:
	return Vector3(.325 if left else -.325,.951,.063)

static func palm(actor: Actor, left: bool) -> Vector3:
	var rig := actor.skeleton
	var hand := rig.find_bone("hand_l" if left else "hand_r")
	return rig.to_global(rig.get_bone_global_pose(hand) * (rig.get_bone_global_rest(hand).affine_inverse() * centre(left)))

static func rotate(rig: Skeleton3D, joint: int, from: Vector3, to: Vector3) -> void:
	var parent := rig.get_bone_global_pose(rig.get_bone_parent(joint)).basis
	var axis := Basis(Quaternion(from.normalized(),to.normalized())) * rig.get_bone_global_rest(joint).basis
	rig.set_bone_pose_rotation(joint,(parent.inverse()*axis).orthonormalized().get_rotation_quaternion())

static func reach(actor: Actor, left: bool, point: Vector3, weight := 1.0) -> void:
	if weight <= 0.0:
		return
	var rig := actor.skeleton
	var arm := rig.find_bone("arm_l" if left else "arm_r")
	var elbow := rig.find_bone("elbow_l" if left else "elbow_r")
	var shoulder := rig.get_bone_global_pose(arm).origin
	var upper := rig.get_bone_global_rest(elbow).origin - rig.get_bone_global_rest(arm).origin
	var lower := centre(left) - rig.get_bone_global_rest(elbow).origin
	var target := rig.to_local(palm(actor,left).lerp(point,weight)) - shoulder
	var direction := target.normalized()
	var distance := clampf(target.length(),.055,upper.length()+lower.length()-.001)
	var projection := (upper.length_squared()-lower.length_squared()+distance*distance)/(2*distance)
	var bend := Vector3(.56 if left else -.56,-1,-.38).slide(direction).normalized()
	var joint := direction*projection + bend*sqrt(maxf(0,upper.length_squared()-projection*projection))
	rotate(rig,arm,upper,joint)
	rotate(rig,elbow,lower,direction*distance-joint)
