# Order

## Purpose
Define which fish the player needs to deliver each night and track the deliveries.

## Components
- `fish/fish_data.gd`: `FishData` (Resource), a fish species with `id` and `display_name`.
- `fish/data/*.tres`: the species. In the MVP there are two: `mackerel` (Mackerel) and `swordfish` (Swordfish), provisional names.
- `night/order_rules.gd`: `OrderRules`, pure rules for the order's size and draw.
- `night/night_order.gd`: `NightOrder` (`RefCounted`), a night's order and the deliveries.
- `player/journal.gd`: `Journal`, child of the player's `Head`. Opens and closes with a short animation when `Hands` says so (Tab; see `docs/systems/hands.md`). `display(night_number, order)` is called by the `Night` at the start of the night.
- `player/journal_text.gd`: `JournalText`, a pure function that builds the journal's text.

## Rules
- The order has 3 fish on night 1 and 1 more on each following night (`OrderRules.BASE_FISH_COUNT` and `FISH_PER_NIGHT`). A night lower than 1 counts as night 1.
- Each fish's species is drawn among the available species, so the order may come out all of a single species.
- A delivery is a fish stored in the freezer (M2). Extra fish, or of a species outside the order, are recorded, but do not reduce what is missing.
- `missing_total()` sums what is missing of each species. M3 uses this value to decide the lost life and the free pass ("exactly 1 missing").
- A zero or negative quantity is ignored.
- Journal:
  - shows "NIGHT n", "ORDER" and one `Name delivered/ordered` line per species, in alphabetical order. It does not show the time;
  - is tied to the `Head`'s horizontal turn, not to the camera's tilt. Open, it sits about 53° below the gaze and 25 cm from the eye, inside the capsule, so it does not go through walls. Looking ahead, only its top shows; to read, the player looks down;
  - page and text get no shading, so they are readable in the dark;
  - the `Label3D` ignores blank lines, which is why the text has no spacing between blocks;
  - the player can walk with the journal open, but not fish or carry anything.

## Signals
- `NightOrder.changed` → `Journal._refresh`: the journal rewrites the text on each delivery.

## Tests
- `test/unit/order_rules_test.gd`: size per night, total drawn, species used, fixed seed and empty list.
- `test/unit/night_order_test.gd`: missing items, extra deliveries, species outside the order, complete order, invalid quantity, `changed` and `species()`.
- `test/unit/journal_text_test.gd`: night number, alphabetical order and delivered fish.
- The journal's readability at 576×324 was checked with a screenshot.
