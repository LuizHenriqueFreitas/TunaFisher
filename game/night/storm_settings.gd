class_name StormSettings
extends Resource
## Settings of the storm's draw and pace. The difficulty per night (M7) will change these
## values.

## First night of the run on which there can be a storm.
@export var first_night: int = 2
## Chance from 0 to 1 of a storm on an allowed night.
@export var chance: float = 0.5
## Window, in fractions of the night, in which the storm can start.
@export var start_window_min: float = 0.15
@export var start_window_max: float = 0.7
@export var min_duration_seconds: float = 60.0
@export var max_duration_seconds: float = 90.0
## Time for the storm to grow to the peak and to fade at the end.
@export var ramp_seconds: float = 8.0
## Fraction of the night by which the storm must have ended.
@export var latest_end_fraction: float = 0.95
