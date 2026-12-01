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
class_name SnappingSystemVertex



const SNAPPING_TOOL_ID:String = "vertex"

@export var snap_radius_pixels:float = 20

#var snap_to_grid_util:SnapToGridUtil = SnapToGridUtil.new()

#var settings:SnappingSystemVertexSettings = SnappingSystemVertexSettings.new()

func _activate(plugin:CyclopsLevelBuilder):
	super._activate(plugin)

	var cache:Dictionary = plugin.get_snapping_cache(SNAPPING_TOOL_ID)
	_load_from_cache(cache)

func _deactivate():
	super._deactivate()

	flush_cache()

func flush_cache():
	var cache:Dictionary = _save_to_cache()
	plugin.set_snapping_cache(SNAPPING_TOOL_ID, cache)


func _load_from_cache(cache:Dictionary):
	snap_radius_pixels = cache.get("snap_radius_pixels", 20)

func _save_to_cache()->Dictionary:
	return {
		"snap_radius_pixels": snap_radius_pixels
	}


## @return Point is in world space
func _snap_point(point:Vector3, query:SnappingQuery)->Vector3:
	
	var screen_point:Vector2 = query.viewport_camera.unproject_position(point)
		
	var blocks:Array[CyclopsBlock] = plugin.get_blocks()
	
	var best_vertex:Vector3 = Vector3.INF
	var best_dist:float = INF
	
	#print("Exclude blocks ", query.exclude_blocks)
	for block in blocks:
		if query.exclude_blocks.has(block.get_path()):
			continue
		
		#print("check block ", block.name)
		var ctrl_mesh:ConvexVolume = block.control_mesh
		if !ctrl_mesh:
			continue
		var bounds_local:AABB = ctrl_mesh.bounds
		
		var viewport_camera:Camera3D = query.viewport_camera
		
		# Bounding sphere test
		var bounds_center:Vector3 = block.global_transform * bounds_local.get_center()
		var bounds_radius_offset:Vector3 = block.global_transform * bounds_local.position
		var bounds_radius:float = bounds_radius_offset.distance_to(bounds_center)

		var bounds_center_screen_space:Vector2 = viewport_camera.unproject_position(bounds_center)
		var bounds_offset := bounds_center - viewport_camera.global_position
		var bounds_tangent := bounds_offset.cross(viewport_camera.global_basis.y)
		var bounds_radius_screen_space:float = viewport_camera.unproject_position(bounds_center + bounds_tangent.normalized() * bounds_radius).length()
		
		if screen_point.distance_to(bounds_center_screen_space) > bounds_radius_screen_space + snap_radius_pixels:
			# Bounding test failed
			continue
		
		# Scan mesh vertices
		#print("snap block ", block.name)
		for v_idx in ctrl_mesh.vertices.size():
			var v:ConvexVolume.VertexInfo = ctrl_mesh.vertices[v_idx]
			var v_point_world:Vector3 = block.global_transform * v.point
			var v_point_screen:Vector2 = query.viewport_camera.unproject_position(v_point_world)
		
			var dist:float = v_point_screen.distance_to(screen_point)
			#print("dist ", dist, " settings.snap_radius ", settings.snap_radius)
			if dist > snap_radius_pixels:
				continue
		
			#print("try vertex ", v_point_world)
			if dist < best_dist:
				best_vertex = v_point_world
				best_dist = dist
	
	return best_vertex if is_finite(best_dist) else point


func _snap_drag_to(point:Vector3, drag_start_pos:Vector3, drag_to_pos:Vector3, query:SnappingQuery)->Vector3:
	return _snap_point(drag_to_pos, query)

## @return offset from starting point of snapped point
#func _snap_offset(point:Vector3, query:SnappingQuery)->Vector3:
	#var clipped_point:Vector3 = _snap_point(point, query)
	#return clipped_point - query.starting_drag_point


func _get_properties_editor()->Control:
	var ed:SnappingSystemVertexPropertiesEditor = preload("res://addons/cyclops_level_builder/snapping/snapping_system_vertex_properties_editor.tscn").instantiate()
	ed.snap_tool = self
	
	return ed
	
