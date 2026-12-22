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

@abstract
@tool
extends Node
class_name CyclopsAction

@export var hotkey:ActionKeypress
@export_multiline var tooltip:String

func _get_action_id():
	return ""

func invoke(context:CyclopsOperatorContext, event:InputEvent):
	#_execute()
	pass
	
func _execute(event:CyclopsActionEvent):
	pass


func snap_point(plugin:CyclopsLevelBuilder, point:Vector3, viewport_camera:Camera3D = null, exclude_blocks:Array[NodePath] = [])->Vector3:
	if !plugin.snapping_enabled:
		return point
	
	var snap_query:SnappingQuery = SnappingQuery.new(viewport_camera, exclude_blocks)
	if plugin.snapping_system:
		return plugin.snapping_system._snap_point(point, snap_query)
		
	return point
	
	
func snap_drag_to(plugin:CyclopsLevelBuilder, point:Vector3, drag_start_pos:Vector3, drag_to_pos:Vector3, viewport_camera:Camera3D = null, exclude_blocks:Array[NodePath] = [])->Vector3:
	if !plugin.snapping_enabled:
		return drag_to_pos
	
	var snap_query:SnappingQuery = SnappingQuery.new(viewport_camera, exclude_blocks)
	if plugin.snapping_system:
		return plugin.snapping_system._snap_drag_to(point, drag_start_pos, drag_to_pos, snap_query)
	return drag_to_pos


func calc_pivot_of_blocks(blocks:Array[CyclopsBlock], plugin:CyclopsLevelBuilder)->Vector3:
	var bounds:AABB = blocks[0].control_mesh.bounds
	for idx in range(1, blocks.size()):
		var block:CyclopsBlock = blocks[idx]
		bounds = bounds.merge(block.control_mesh.bounds)
	
	var center:Vector3 = bounds.get_center()
	#center = snap_point(plugin, center)
	
	return center
	
