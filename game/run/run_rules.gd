class_name RunRules
extends RefCounted
## Pure rules of the run: the result of each night and which note shows up on the table.

enum Outcome { NONE, COMPLETED, FREE_PASS, FAILED }
enum NoteKind { INTRO, COMPLETED, FREE_PASS, FIRST_WARNING, LAST_WARNING }
enum Pin { BLUE, YELLOW, RED }


## Evaluates the order at dawn. With exactly 1 fish missing, the secret free pass saves the
## night, if it is still available.
static func evaluate_night(missing_fish: int, free_pass_available: bool) -> Outcome:
	if missing_fish <= 0:
		return Outcome.COMPLETED
	if missing_fish == 1 and free_pass_available:
		return Outcome.FREE_PASS
	return Outcome.FAILED


## Note at the start of the night, from the previous night's result and the failures in total.
static func note_kind(last_outcome: Outcome, failures: int) -> NoteKind:
	match last_outcome:
		Outcome.COMPLETED:
			return NoteKind.COMPLETED
		Outcome.FREE_PASS:
			return NoteKind.FREE_PASS
		Outcome.FAILED:
			return NoteKind.FIRST_WARNING if failures <= 1 else NoteKind.LAST_WARNING
	return NoteKind.INTRO


## The pin shows the previous night's result: blue when no life was lost.
static func pin_for(kind: NoteKind) -> Pin:
	match kind:
		NoteKind.FIRST_WARNING:
			return Pin.YELLOW
		NoteKind.LAST_WARNING:
			return Pin.RED
	return Pin.BLUE


## Nights the player survived. On death, the night on which they died does not count.
static func nights_survived(night_number: int, died: bool) -> int:
	return maxi(night_number - 1, 0) if died else night_number
