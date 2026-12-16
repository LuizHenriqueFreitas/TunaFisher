class_name RunState
extends RefCounted
## State of a run: current night, failed orders, free pass, last night's result, the player's death,
## cards (remaining pool, equipped and rerolls) and what is worth points at the end. It belongs to
## the Run scene, which is recreated for each new run (decision 0013).

## Failures that end the run. They do not need to be on consecutive nights.
const MAX_FAILURES: int = 3
const CARD_SLOTS: int = 3
const REROLLS_PER_RUN: int = 3

var night_number: int = 1
var failures: int = 0
var free_pass_used: bool = false
var last_outcome: RunRules.Outcome = RunRules.Outcome.NONE
var died: bool = false
## Cards that can still show up in the selections. A chosen card leaves and does not come back.
var card_pool: Array[CardData] = []
var equipped: Array[CardData] = []
var rerolls_left: int = REROLLS_PER_RUN
## Completed nights (with free pass) and delivered fish: they become points at the end of the run.
var nights_completed: int = 0
var fish_delivered: int = 0


## The run ends on the third failure or with the player's death.
func is_over() -> bool:
	return failures >= MAX_FAILURES or died


## How many failures still fit before the run ends.
func lives_left() -> int:
	return maxi(MAX_FAILURES - failures, 0)


## Closes the night with what was left to deliver. If the run goes on, moves to the next night.
func finish_night(missing_fish: int) -> RunRules.Outcome:
	var outcome: RunRules.Outcome = RunRules.evaluate_night(missing_fish, not free_pass_used)
	if outcome == RunRules.Outcome.FREE_PASS:
		free_pass_used = true
	elif outcome == RunRules.Outcome.FAILED:
		failures += 1
	if outcome != RunRules.Outcome.FAILED:
		nights_completed += 1
	last_outcome = outcome
	if not is_over():
		night_number += 1
	return outcome


## The player died during the night: the run ends without evaluating the order.
func die() -> void:
	died = true


## Starts the run with a copy of the pool's cards.
func start_card_pool(cards: Array[CardData]) -> void:
	card_pool = cards.duplicate()


## The card slots are all occupied.
func slots_full() -> bool:
	return equipped.size() >= CARD_SLOTS


## Equips the card in a free slot and takes it out of the pool. Returns false with the slots full or
## if the card is not in the pool.
func choose(card: CardData) -> bool:
	if slots_full() or not card_pool.has(card):
		return false
	equipped.append(card)
	card_pool.erase(card)
	return true


## Swaps an equipped card for the new one. The new one leaves the pool and the old one does not go
## back.
func replace(old_card: CardData, new_card: CardData) -> bool:
	var slot: int = equipped.find(old_card)
	if slot == -1 or not card_pool.has(new_card):
		return false
	equipped[slot] = new_card
	card_pool.erase(new_card)
	return true


## Refusing the selection only applies with the slots full. The refused card stays in the pool.
func can_refuse() -> bool:
	return slots_full()


## Spends a reroll. Returns false when they have run out.
func use_reroll() -> bool:
	if rerolls_left <= 0:
		return false
	rerolls_left -= 1
	return true


## Fish stored in the freezer during a night, including the night on which the run ended.
func add_delivered_fish(count: int) -> void:
	fish_delivered += maxi(count, 0)


## Meta progress points earned so far.
func points() -> int:
	return MetaRules.run_points(nights_completed, fish_delivered)


## Bonuses of the equipped cards summed with those of the permanent upgrades, for the next night.
func player_stats(upgrade_percents: Dictionary[StatModifier.Stat, float] = {}) -> PlayerStats:
	return PlayerStats.from_sources(equipped, upgrade_percents)
