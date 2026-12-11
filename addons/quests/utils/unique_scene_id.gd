extends Object
class_name UniqueSceneId
## Utility class for generating a "Unique Scene ID" for objects, allowing the continuity system to link an in-game object to its corresponding object in a scene file.

## What is used to separate the scene name from the object path
const delimeter := "%"

static func get_id(node: Node, force_owner: Node = null) -> String:
	var owner := _try_get_owner(node) if not force_owner else force_owner
	if not owner or not owner.scene_file_path:
		return node.name
	var scene_path := owner.scene_file_path
	var node_path := str(owner.get_path_to(node))
	return scene_path + delimeter + node_path

static func _try_get_owner(node: Node) -> Node:
	var owner := node.owner
	var parent := node.get_parent()
	if parent and not owner:
		owner = parent.owner
	return owner

static func find_by_id(scene: Node, unique_id: String) -> Node:
	var pieces := unique_id.split(delimeter)
	if pieces.size() < 2:
		return null
	var scene_path := pieces[0]
	var node_path := pieces[1]
	if scene.scene_file_path != scene_path:
		return null
	return scene.get_node_or_null(node_path)
