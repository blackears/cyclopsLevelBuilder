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
extends CyclopsSnappingSystem
class_name SnappingSystemGrid

enum GridSnapType { SNAP_TO_GRID, SNAP_INCREMENT }
#enum AngleSnapType { SNAP_TO_ANGLE, SNAP_INCREMENT }

@export var unit_size:float = 1

@export var use_subdivisions:bool = false
@export var grid_subdivisions:int = 10
@export var grid_snap_type:GridSnapType = GridSnapType.SNAP_TO_GRID

@export var power_of_two_scale:int = 0 #Scaling 2^n

#local transform matrix for grid
@export var grid_transform:Transform3D = Transform3D.IDENTITY:
	set(value):
		grid_transform = value
#		grid_transform_inv = grid_transform.affine_inverse()

@export var angle_increment_degrees:float = 5
#@export var angle_snap_type:AngleSnapType = AngleSnapType.SNAP_TO_ANGLE

const SNAPPING_TOOL_ID:String = "grid"
#var snap_to_grid_util:SnapToGridUtil = SnapToGridUtil.new()

#func calc_snap_to_grid_util():
	#var snap_to_grid_util:SnapToGridUtil = SnapToGridUtil.new()
	#snap_to_grid_util.unit_size = unit_size
	#snap_to_grid_util.power_of_two_scale = power_of_two_scale
	#snap_to_grid_util.use_subdivisions = use_subdivisions
	#snap_to_grid_util.grid_subdivisions = grid_subdivisions
	#snap_to_grid_util.grid_transform = grid_transform
	#return snap_to_grid_util
	
func _activate(plugin:CyclopsLevelBuilder):
	super._activate(plugin)
	
#	snap_to_grid_util = calc_snap_to_grid_util()

	var cache:Dictionary = plugin.get_snapping_cache(SNAPPING_TOOL_ID)
#	snap_to_grid_util.load_from_cache(cache)

	load_from_cache(cache)
		
func _deactivate():
	super._deactivate()

	flush_cache()

func flush_cache():
#	var cache:Dictionary = snap_to_grid_util.save_to_cache()
	var cache:Dictionary = save_to_cache()
	plugin.set_snapping_cache(SNAPPING_TOOL_ID, cache)

func load_from_cache(cache:Dictionary):
	grid_snap_type = cache.get("grid_snap_type", GridSnapType.SNAP_TO_GRID) as GridSnapType
	#unit_size = cache.get("unit_size", 1)
	#use_subdivisions = cache.get("use_subdivisions", false)
	#grid_subdivisions = cache.get("grid_subdivisions", 10)
	#power_of_two_scale = cache.get("power_of_two_scale", 0)
	#print("load grid_transform before")
	grid_transform = SerialUtil.load_cache_transform_3d(cache.get("grid_transform", ""), Transform3D.IDENTITY)
	#print("load grid_transform after ")
	
	if is_zero_approx(grid_transform.basis.determinant()):
		#print("replace")
		grid_transform = Transform3D.IDENTITY
	#grid_transform = cache.get("grid_transform", Transform3D.IDENTITY)
	
func save_to_cache():
	#print("save SnapToGridUtil")
	return {
		"grid_snap_type": grid_snap_type as int,
		#"unit_size": unit_size,
		#"use_subdivisions": use_subdivisions,
		#"grid_subdivisions": grid_subdivisions,
		#"power_of_two_scale": power_of_two_scale,
		"grid_transform": SerialUtil.save_cache_transform_3d(grid_transform),
	}


func _snap_point_to_grid(point:Vector3)->Vector3:
	var clip_space:Vector3 = grid_transform.affine_inverse() * point
	var clip_space_clipped:Vector3 = (clip_space + Vector3.ONE * .5).floor()
	var clipped_position:Vector3 = grid_transform * clip_space_clipped
	return clipped_position

## Snap point to grid.  Point is in world space.
func _snap_point(point:Vector3, query:SnappingQuery)->Vector3:
	match grid_snap_type:
		GridSnapType.SNAP_TO_GRID:
			#print("snapping to grid ", grid_transform)
			var clip_space:Vector3 = grid_transform.affine_inverse() * point
			var clip_space_clipped:Vector3 = (clip_space + Vector3.ONE * .5).floor()
			var clipped_position:Vector3 = grid_transform * clip_space_clipped
			return clipped_position
			#print("clip_space %s %s %s %s" % [str(clip_space), str(clip_space_clipped), str(clipped_position), str(result)])
		
		GridSnapType.SNAP_INCREMENT:
			#var offset = query.drag_to_point - query.starting_drag_point
			#var clip_space_offset:Vector3 = grid_transform.basis.inverse() * offset
			#var clip_space_offset_clipped:Vector3 = (clip_space_offset + Vector3.ONE * .5).floor()
			#var clipped_offset = grid_transform.basis * clip_space_offset_clipped
			
			return point
	
	return point

func _snap_drag_to(point:Vector3, drag_start_pos:Vector3, drag_to_pos:Vector3, query:SnappingQuery)->Vector3:
	match grid_snap_type:
		GridSnapType.SNAP_TO_GRID:
			#print("snapping to grid ", grid_transform)
			var clip_space:Vector3 = grid_transform.affine_inverse() * drag_to_pos
			var clip_space_clipped:Vector3 = (clip_space + Vector3.ONE * .5).floor()
			var clipped_position:Vector3 = grid_transform * clip_space_clipped
			return clipped_position
			#print("clip_space %s %s %s %s" % [str(clip_space), str(clip_space_clipped), str(clipped_position), str(result)])
		
		GridSnapType.SNAP_INCREMENT:
			var offset = drag_to_pos - drag_start_pos
			var clip_space_offset:Vector3 = grid_transform.basis.inverse() * offset
			var clip_space_offset_clipped:Vector3 = (clip_space_offset + Vector3.ONE * .5).floor()
			var clipped_offset = grid_transform.basis * clip_space_offset_clipped
			
			return point + clipped_offset
	
	return drag_to_pos

#func _snap_offset(point:Vector3, query:SnappingQuery)->Vector3:
	#match grid_snap_type:
		#GridSnapType.SNAP_TO_GRID:
			#print("snapping to grid ", grid_transform)
			#var clip_space:Vector3 = grid_transform.affine_inverse() * point
			#var clip_space_clipped:Vector3 = (clip_space + Vector3.ONE * .5).floor()
			#var clipped_position:Vector3 = grid_transform * clip_space_clipped
			#var result = clipped_position - query.starting_drag_point
			##print("clip_space %s %s %s %s" % [str(clip_space), str(clip_space_clipped), str(clipped_position), str(result)])
			#return result
		#
		#GridSnapType.SNAP_INCREMENT:
			#var offset = query.drag_to_point - query.starting_drag_point
			#var clip_space_offset:Vector3 = grid_transform.basis.inverse() * offset
			#var clip_space_offset_clipped:Vector3 = (clip_space_offset + Vector3.ONE * .5).floor()
			#var clipped_offset = grid_transform.basis * clip_space_offset_clipped
			#
			#return clipped_offset
#
	#return point - query.starting_drag_point
	
	
func _snap_angle_degrees(angle:float, query:SnappingQuery)->float:
	return floor(angle / angle_increment_degrees) * angle_increment_degrees
	

func _get_properties_editor()->Control:
	var ed:SnappingSystemGridPropertiesEditor = preload("res://addons/cyclops_level_builder/snapping/snapping_system_grid_properties_editor.tscn").instantiate()
	ed.tool = self
	
	return ed
	
