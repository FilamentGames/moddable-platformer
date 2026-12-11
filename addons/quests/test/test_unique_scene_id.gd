extends BabyGodotTest

const scene_path := "res://addons/quests/test/scenes/unique_scene_id_test.tscn"
var packed_scene := preload("res://addons/quests/test/scenes/unique_scene_id_test.tscn")
var scene: Node2D

func before_each():
	scene = autofree(packed_scene.instantiate())

func test_it_can_get_the_id_of_the_scroll_object():
	var scroll = scene.find_child("Scroll")

	assert_eq(UniqueSceneId.get_id(scroll), scene_path + "%Scroll")

func test_it_can_get_the_id_of_a_coin_object():
	var coin = scene.find_child("Coin2")
	
	assert_eq(UniqueSceneId.get_id(coin), scene_path + "%Coins/Coin2")

func test_it_can_get_the_scroll_object_from_id():
	var scroll = scene.find_child("Scroll")

	assert_eq(UniqueSceneId.find_by_id(scene, UniqueSceneId.get_id(scroll)), scroll)

func test_it_returns_null_when_finding_an_object_with_no_delimeter():
	assert_null(UniqueSceneId.find_by_id(scene, "Scroll"))

func test_it_returns_null_if_finding_an_object_in_another_scene():
	assert_null(UniqueSceneId.find_by_id(scene, "res://not_a_real_file.tscn%Scroll"))

func test_it_returns_null_if_object_cannot_be_found():
	assert_null(UniqueSceneId.find_by_id(scene, scene_path + "%Potato"))

func test_it_can_get_all_coin_objects_in_scene():
	var coins := scene.find_children("Coin*")

	for child in coins:
		assert_eq(UniqueSceneId.find_by_id(scene, UniqueSceneId.get_id(child)), child)

func test_it_tries_its_best_on_objects_not_in_a_scene():
	var node = autofree(Node2D.new())
	node.name = "NotInScene"

	assert_eq(UniqueSceneId.get_id(node), "NotInScene")

func test_it_handles_a_situation_where_owner_is_null_but_parent_is_not_null():
	var coin_8 := scene.find_child("Coin8")
	coin_8.owner = null

	assert_eq(UniqueSceneId.get_id(coin_8), scene_path + "%Coins/Coin8")

func test_it_can_specify_an_owner():
	var coin = scene.find_child("Coin2")
	var sprite = coin.get_node("AnimatedSprite2D")

	assert_eq(UniqueSceneId.get_id(sprite, scene), scene_path + "%Coins/Coin2/AnimatedSprite2D")
