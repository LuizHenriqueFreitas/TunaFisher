class_name NoteLines
extends Resource
## The clients' lines on the table note and at the end of the run. In the MVP there is one line per
## situation; the pool of varied lines is left for later.

@export_multiline var intro: String
@export_multiline var completed: String
@export_multiline var free_pass: String
@export_multiline var first_warning: String
@export_multiline var last_warning: String
@export_multiline var run_over: String
## Run over line when the player dies.
@export_multiline var death: String


## The note's line for the situation. Any other situation uses the introduction.
func text_for(kind: RunRules.NoteKind) -> String:
	match kind:
		RunRules.NoteKind.COMPLETED:
			return completed
		RunRules.NoteKind.FREE_PASS:
			return free_pass
		RunRules.NoteKind.FIRST_WARNING:
			return first_warning
		RunRules.NoteKind.LAST_WARNING:
			return last_warning
	return intro
