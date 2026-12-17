# Run

## Purpose
Chain the nights of a run, evaluate each order at dawn, count the lives and end the run on the third failure or with the player's death.

## Components
- `run/run.tscn` / `run.gd`: `Run`, owner of the `RunState` (decision 0013). Creates each `Night` in the `SubViewport`, drives the transitions and shows the run over. Children: `Hud`, `LowResView` → `SubViewport`, `TransitionOverlay` and `RunOverScreen`. `current_night()` returns the night in progress.
- `run/run_rules.gd`: `RunRules`, pure rules. Enums `Outcome` (`NONE`, `COMPLETED`, `FREE_PASS`, `FAILED`), `NoteKind` (`INTRO`, `COMPLETED`, `FREE_PASS`, `FIRST_WARNING`, `LAST_WARNING`) and `Pin` (`BLUE`, `YELLOW`, `RED`).
- `run/run_state.gd`: `RunState` (`RefCounted`), the state of a run: `night_number`, `failures`, `free_pass_used`, `last_outcome` and `died`.
- `run/note_lines.gd` + `run/note_lines.tres`: `NoteLines` (Resource), the clients' lines, one per situation.
- `night/table_note.tscn` / `table_note.gd`: `TableNote` (`Interactable`), a note on the cabin table, placed by the `Night` with `show_note(text, pin)`.
  - An unshaded pin in the result's color, with "!" or "!!" floating above it (a `Label3D` turned to the camera).
  - E reads ("Read note") and puts it away ("Put down note"). The text shows in the HUD's `NotePanel`, through the `HudEvents` channel, and closes on its own when the crosshair leaves the note.
  - An empty text leaves the table without a note, as when the `Night` runs outside a run.
- `ui/run_over/run_over_screen.tscn` / `.gd`: `RunOverScreen` (`CanvasLayer`, layer 2), with the title ("THE DEAL IS OFF" or "YOU DIED"), the final line, the nights survived and the "Start a new run" button.

## Rules
- 3 lives per run (`RunState.MAX_FAILURES`). Each unfulfilled order costs 1 life, and the game goes on to the next night. The failures do not need to be consecutive; on the third, the run ends and the night does not advance.
- Secret free pass: on the first night on which **exactly 1** fish is missing, the night counts as completed (`FREE_PASS`) and costs no life. It only applies once per run.
- Note at the start of the night, from the previous night's result:
  - night 1: opening, blue pin;
  - completed: blue;
  - free pass: blue, with its own line;
  - failed, with 1 failure in total: yellow "!";
  - failed, with 2 failures in total: red "!!".
- If the last night was completed, the pin is blue even with old failures.
- Death: the player without health ends the run at once, without evaluating the order. The `Night` freezes `Actors` and the `Lighting`, stops the clock (dawn no longer comes) and emits `player_died`. A lock makes only the night's first ending count, dawn or death.
- Nights survived (`RunRules.nights_survived`): when the deal is off, the current night counts; on death, it does not. Zero shows "You didn't survive a single night.".
- Flow:
  0. Before night 1 and between nights: card selection (see `docs/systems/cards.md`).
  1. Start of each night: the `Run` creates the `Night` with `night_number` and the note, clears the HUD (`Hud.reset()`) and shows "NIGHT N" over the black screen, which then fades away.
  2. Dawn: hides the HUD, plays `play_dawn()` and waits `dawn_hold_seconds` (3 s).
  3. Evaluates the order with `state.finish_night(order.missing_total())`.
  4. If the run is over, pays the run's points (`docs/systems/meta.md`) and shows the `RunOverScreen` with "THE DEAL IS OFF" and the `run_over` line, and emits `run_over`.
  5. Otherwise, covers the screen in black, frees the old night, shows the card selection and starts the next night.
- On death: hides the HUD, marks `state.die()`, covers the screen in black and shows the `RunOverScreen` with "YOU DIED" and the `death` line.
- New run: the button emits `new_run_requested`, and `Main` swaps the whole `Run` for a new one.

## Signals
- `Night.night_finished(order)` → `Run._on_night_night_finished`.
- `Player.health.died` → `Night._on_player_health_died` → `Night.player_died` → `Run._on_night_player_died`.
- `Run.run_over` → `Main._on_run_run_over`: frees the mouse and prevents the click from recapturing it.
- `RunOverScreen.new_run_requested` → `Run.new_run_requested` → `Main._on_run_new_run_requested`.
- Through the `HudEvents` channel: `note_opened(text)` and `note_closed`, emitted by the `TableNote`.

## Tests
- `test/unit/run_rules_test.gd`: evaluation with 0, 1 and 2 fish missing, with and without the pass; note and pin of each situation; `NoteLines.text_for`; nights survived when the deal is off and on death.
- `test/unit/run_state_test.gd`: start, completed night, single free pass at no cost, 3 non-consecutive failures end the run, the night does not advance at the end, last result kept and death ending the run on the current night.
- `test/scenes/run_loop_test.gd`: with a short night and short transitions, an undelivered order becomes 1 failure and night 2 starts with a 4-fish order and a yellow pin.
- `test/scenes/player_death_test.gd`: zeroing the player's health ends the run with the "YOU DIED" screen and emits `run_over` once.
- Checked with a screenshot: the note with the yellow pin, the open panel, the "NIGHT 1" title, the run over screen, the new run button going back to night 1 and the death screen.
