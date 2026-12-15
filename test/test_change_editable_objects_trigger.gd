extends BabyGodotTest

var trigger: ChangeEditableObjectsTriggerBehavior
var prefab: PackedScene

class MockEditableObjectIndicator extends Node2D:
	pass

func before_all():
	InGameQuestsBridge._enabled = false

func before_each():
	prefab = autofree(PackedScene.new())
	var indicator: MockEditableObjectIndicator = autofree(MockEditableObjectIndicator.new())
	prefab.pack(indicator)

	trigger = autofree(ChangeEditableObjectsTriggerBehavior.new())
	trigger.editable_object_indicator_prefab = prefab

func test_it_does_nothing_if_no_nodes_defined():
	trigger.run_trigger()

	assert_true(true, "Basic assertion to skip riskiness")

func test_it_adds_editable_object_indicators_to_newly_editable_objects_in_play_mode():
	var node: Node2D = autofree(Node2D.new())
	trigger.add_objects.push_back(node)

	trigger.run_trigger()

	assert_eq(node.get_child_count(), 1)
	assert_true(node.get_child(0) is MockEditableObjectIndicator)

func test_it_can_remove_editable_object_indicators_from_newly_uneditable_objects_in_play_mode():
	var node: Node2D = autofree(Node2D.new())
	var innocent_child: CharacterBody2D = autofree(CharacterBody2D.new())
	node.add_child(innocent_child)
	innocent_child.owner = node
	trigger.add_objects.push_back(node)

	trigger.run_trigger()

	trigger.add_objects.clear()
	trigger.remove_objects.push_back(node)

	trigger.run_trigger()

	assert_eq(node.get_child_count(), 2)
	assert_true(node.get_child(0) is CharacterBody2D)
	assert_false(node.get_child(0).is_queued_for_deletion())
	assert_true(node.get_child(1).is_queued_for_deletion())

