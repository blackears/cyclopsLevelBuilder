# MIT License
#
# Copyright (c) 2023 Mark McKay
# https://github.com/blackears/cyclopsLevelBuilder
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

@tool
extends CyclopsTool
class_name ToolEditBase

var mouse_hover_pos:Vector2

var drag_select_start_pos:Vector2
var drag_select_to_pos:Vector2

func _can_handle_object(node:Node)->bool:
	return node is CyclopsBlock

func _gui_input(viewport_camera:Camera3D, event:InputEvent)->bool:	
	
	if event is InputEventKey:
		var e:InputEventKey = event
		
		if e.keycode == KEY_Q && e.alt_pressed:
			select_block_under_cursor(viewport_camera, mouse_hover_pos)
				
			return true
	
	
	elif event is InputEventMouseButton:
		var e:InputEventMouseButton = event
		mouse_hover_pos = e.position
		return false
		
	elif event is InputEventMouseMotion:
		var e:InputEventMouseMotion = event
		mouse_hover_pos = e.position
		return false
		
	return false

func pick_material(global_scene:CyclopsGlobalScene, selected:bool = false, active = false)->Material:
	if active:
		return global_scene.tool_edit_active_material
	if selected:
		return global_scene.tool_edit_selected_material
	return global_scene.tool_edit_unselected_material

func pick_vertex_material(global_scene:CyclopsGlobalScene, selected:bool = false, active = false)->Material:
	if active:
		return global_scene.vertex_active_material
	if selected:
		return global_scene.vertex_selected_material
	return global_scene.vertex_unselected_material
	
	
func calc_gizmo_basis(average_normal:Vector3, active_block:Node3D, viewport_camera:Camera3D, orientation:TransformSpace.Type)->Basis:
	var result:Basis
	
	match orientation:
		TransformSpace.Type.GLOBAL:
			result = Basis.IDENTITY
		TransformSpace.Type.LOCAL:
			result = active_block.global_basis
			
			#var xform:Transform3D = active_block.global_transform
			#gizmo_translate.global_transform = xform
			#gizmo_translate.global_position = origin
		TransformSpace.Type.NORMAL:
			var up:Vector3 = Vector3.UP
			var x:Vector3 = up.cross(average_normal).normalized()
			var y:Vector3 = average_normal.cross(x)
			#gizmo_translate.global_basis = Basis(x, y, average_normal)
			#gizmo_translate.global_position = origin
			result = Basis(x, y, average_normal)
		TransformSpace.Type.VIEW:
			#gizmo_translate.global_basis = viewport_camera.global_basis
			#gizmo_translate.global_position = origin
			
			result = viewport_camera.global_basis
		TransformSpace.Type.PARENT:
			result = active_block.get_parent_node_3d().global_basis
			#var xform:Transform3D = active_block.get_parent_node_3d().global_transform
			#gizmo_translate.global_transform = xform

	return result

func constrain_point(move_constraint:MoveConstraint.Type, point:Vector3, gizmo_origin:Vector3, xform_basis:Basis, viewport_camera:Camera3D)->Vector3:
#	print("constrain_point ", move_constraint, point, gizmo_origin, xform_basis.y)
	match move_constraint:
		MoveConstraint.Type.AXIS_X:
			return MathUtil.closest_point_on_line_to_point(point, gizmo_origin, xform_basis.x)
		MoveConstraint.Type.AXIS_Y:
			return MathUtil.closest_point_on_line_to_point(point, gizmo_origin, xform_basis.y)
		MoveConstraint.Type.AXIS_Z:
			#print("closest_point_on_line_to_point(point, gizmo_origin, xform_basis.z) ", point, gizmo_origin, xform_basis.z)
			return MathUtil.closest_point_on_line_to_point(point, gizmo_origin, xform_basis.z)
		MoveConstraint.Type.PLANE_XY:
			return MathUtil.closest_point_on_plane(point, gizmo_origin, xform_basis.z)
		MoveConstraint.Type.PLANE_XZ:
			return MathUtil.closest_point_on_plane(point, gizmo_origin, xform_basis.y)
		MoveConstraint.Type.PLANE_YZ:
			return MathUtil.closest_point_on_plane(point, gizmo_origin, xform_basis.x)
		MoveConstraint.Type.PLANE_VIEWPORT:
			return MathUtil.closest_point_on_plane(point, gizmo_origin, viewport_camera.global_transform.basis.z)

	return point

## @deprecated
func constrained_pick_target(move_constraint:MoveConstraint.Type, pick_ray_origin:Vector3, pick_ray_dir:Vector3, gizmo_origin:Vector3, xform_basis:Basis, viewport_camera:Camera3D):
	var drag_to:Vector3
	match move_constraint:
		MoveConstraint.Type.AXIS_X:
			drag_to = MathUtil.closest_point_on_line(pick_ray_origin, pick_ray_dir, gizmo_origin, xform_basis.x)
		MoveConstraint.Type.AXIS_Y:
			drag_to = MathUtil.closest_point_on_line(pick_ray_origin, pick_ray_dir, gizmo_origin, xform_basis.y)
		MoveConstraint.Type.AXIS_Z:
			drag_to = MathUtil.closest_point_on_line(pick_ray_origin, pick_ray_dir, gizmo_origin, xform_basis.z)
		MoveConstraint.Type.PLANE_XY:
			drag_to = MathUtil.intersect_plane(pick_ray_origin, pick_ray_dir, gizmo_origin, xform_basis.z)
		MoveConstraint.Type.PLANE_XZ:
			drag_to = MathUtil.intersect_plane(pick_ray_origin, pick_ray_dir, gizmo_origin, xform_basis.y)
		MoveConstraint.Type.PLANE_YZ:
			drag_to = MathUtil.intersect_plane(pick_ray_origin, pick_ray_dir, gizmo_origin, xform_basis.x)
		MoveConstraint.Type.PLANE_VIEWPORT:
			drag_to = MathUtil.intersect_plane(pick_ray_origin, pick_ray_dir, gizmo_origin, viewport_camera.global_transform.basis.z)
		MoveConstraint.Type.NONE:
			# If point not constrained, move parallel to viewport
			drag_to = MathUtil.intersect_plane(pick_ray_origin, pick_ray_dir, gizmo_origin, viewport_camera.global_transform.basis.z)

	return drag_to

## @deprecated
#func constrain_cursor(move_constraint:MoveConstraint.Type, pick_origin:Vector3, pick_dir:Vector3, drag_start_pos:Vector3, xform_basis:Basis, viewport_camera:Camera3D):
	#var drag_to:Vector3
	#match move_constraint:
		#MoveConstraint.Type.AXIS_X:
			#drag_to = MathUtil.closest_point_on_line(pick_origin, pick_dir, drag_start_pos, xform_basis.x)
		#MoveConstraint.Type.AXIS_Y:
			#drag_to = MathUtil.closest_point_on_line(pick_origin, pick_dir, drag_start_pos, xform_basis.y)
		#MoveConstraint.Type.AXIS_Z:
			#drag_to = MathUtil.closest_point_on_line(pick_origin, pick_dir, drag_start_pos, xform_basis.z)
		#MoveConstraint.Type.PLANE_XY:
			#drag_to = MathUtil.intersect_plane(pick_origin, pick_dir, drag_start_pos, xform_basis.z)
		#MoveConstraint.Type.PLANE_XZ:
			#drag_to = MathUtil.intersect_plane(pick_origin, pick_dir, drag_start_pos, xform_basis.y)
		#MoveConstraint.Type.PLANE_YZ:
			#drag_to = MathUtil.intersect_plane(pick_origin, pick_dir, drag_start_pos, xform_basis.x)
		#MoveConstraint.Type.PLANE_VIEWPORT:
			#drag_to = MathUtil.intersect_plane(pick_origin, pick_dir, drag_start_pos, viewport_camera.global_transform.basis.z)
#
	## Apply snap
	#if builder.snapping_enabled && builder.snapping_system:
		#drag_to = builder.snapping_system._snap_drag_to(drag_start_pos, drag_start_pos, drag_to, SnappingQuery.new(viewport_camera))
		#
		## Apply constraint again
		#match move_constraint:
			#MoveConstraint.Type.AXIS_X:
				#drag_to = MathUtil.closest_point_on_line_to_point(drag_to, drag_start_pos, xform_basis.x)
			#MoveConstraint.Type.AXIS_Y:
				#drag_to = MathUtil.closest_point_on_line_to_point(drag_to, drag_start_pos, xform_basis.y)
			#MoveConstraint.Type.AXIS_Z:
				#drag_to = MathUtil.closest_point_on_line_to_point(drag_to, drag_start_pos, xform_basis.z)
			#MoveConstraint.Type.PLANE_XY:
				#drag_to = MathUtil.closest_point_on_plane(drag_to, drag_start_pos, xform_basis.z)
			#MoveConstraint.Type.PLANE_XZ:
				#drag_to = MathUtil.closest_point_on_plane(drag_to, drag_start_pos, xform_basis.y)
			#MoveConstraint.Type.PLANE_YZ:
				#drag_to = MathUtil.closest_point_on_plane(drag_to, drag_start_pos, xform_basis.x)
			#MoveConstraint.Type.PLANE_VIEWPORT:
				#drag_to = MathUtil.closest_point_on_plane(drag_to, drag_start_pos, viewport_camera.global_transform.basis.z)
		#
	#return drag_to
