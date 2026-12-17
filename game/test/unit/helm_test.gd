extends GdUnitTestSuite
## The cabin's helm: only offers the return to port with the order complete.

const MACKEREL: FishData = preload("res://fish/data/mackerel.tres")


func test_has_no_action_without_an_order() -> void:
	var helm: Helm = auto_free(Helm.new()) as Helm

	assert_str(helm.get_prompt(null)).is_empty()


func test_has_no_action_with_the_order_incomplete() -> void:
	var helm: Helm = _helm_with_order(1)

	assert_str(helm.get_prompt(null)).is_empty()


func test_offers_the_way_back_with_the_order_complete() -> void:
	var helm: Helm = _helm_with_order(2)

	assert_str(helm.get_prompt(null)).is_not_empty()
	assert_float(helm.get_hold_seconds(null)).is_greater(0.0)


func test_steers_only_with_the_order_complete() -> void:
	var incomplete: Helm = _helm_with_order(1)
	var complete: Helm = _helm_with_order(2)
	var steered: Array[int] = [0, 0]
	incomplete.steered.connect(func() -> void: steered[0] += 1)
	complete.steered.connect(func() -> void: steered[1] += 1)

	incomplete.interact(null)
	complete.interact(null)

	assert_array(steered).is_equal([0, 1])


## A helm with an order of 2 Mackerel, of which [param delivered] have already been delivered.
func _helm_with_order(delivered: int) -> Helm:
	var required: Dictionary[FishData, int] = {MACKEREL: 2}
	var order: NightOrder = NightOrder.new(required)
	order.deliver(MACKEREL, delivered)
	var helm: Helm = auto_free(Helm.new()) as Helm
	helm.order = order
	return helm
