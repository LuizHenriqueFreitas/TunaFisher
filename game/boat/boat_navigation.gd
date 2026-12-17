class_name BoatNavigation
extends NavigationRegion3D
## The boat's navigation mesh, built on load from the static bodies of the boat_navigation group
## (hull, cabin, freezer, crates and generator). The enemies walk on it to the player, inside the
## cabin included (decision 0014).

signal baked


## One frame after entering the tree, builds the mesh from the boat's bodies and emits baked
## when done.
func _ready() -> void:
	bake_finished.connect(baked.emit)
	# The CSG shapes build their collision in a deferred call after entering the tree: waits one
	# frame before reading the geometry.
	await get_tree().process_frame
	bake_navigation_mesh(false)
