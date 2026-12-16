extends GdUnitTestSuite
## Main behavior of the bonuses: a night created with equipped cards applies the effects
## to the player and the boat (health, cylinder, maintenance time).

const NIGHT_SCENE: String = "res://night/night.tscn"
const TOUGH_SKIN: CardData = preload("res://cards/data/tough_skin.tres")
const EXTENDED_CYLINDER: CardData = preload("res://cards/data/extended_cylinder.tres")
const QUICK_FIX: CardData = preload("res://cards/data/quick_fix.tres")


func test_equipped_cards_change_the_player_and_the_boat() -> void:
	# Created by hand to receive the bonuses before _ready; auto_free frees it at the end of the
	# test.
	var night: Night = auto_free((load(NIGHT_SCENE) as PackedScene).instantiate()) as Night
	night.player_stats = PlayerStats.from_cards([TOUGH_SKIN, EXTENDED_CYLINDER, QUICK_FIX])
	var runner: GdUnitSceneRunner = scene_runner(night)
	var player: Player = runner.find_child("Player") as Player
	var revolver: Revolver = runner.find_child("Revolver") as Revolver
	var generator: Generator = runner.find_child("Generator") as Generator
	var bulb: Bulb = runner.find_child("CabinBulb") as Bulb
	await await_millis(50)

	assert_float(player.health.max_health).is_equal_approx(120.0, 0.001)
	assert_float(player.health.state.current).is_equal_approx(120.0, 0.001)
	assert_int(revolver.state.capacity).is_equal(9)
	assert_int(revolver.state.loaded).is_equal(9)
	# Free hands: the generator offers the repair, 4 s halved.
	assert_float(generator.get_hold_seconds(player.hands)).is_equal_approx(2.0, 0.001)
	assert_float(bulb.get_hold_seconds(player.hands)).is_equal_approx(1.0, 0.001)
