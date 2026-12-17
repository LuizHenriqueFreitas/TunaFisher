extends SceneTree
## Parse step of the check (docs/decisions/*-single-parse-with-autoloads.md). Compiles each
## script given after "--", with the autoloads already registered, and exits with 1 if any of
## them fails to compile. It lives in scripts/ (ignored by Godot) because it is not part of the
## game.


## Compiles the scripts given on the command line, lists the ones that fail and exits with the
## result's code.
func _initialize() -> void:
	var paths: PackedStringArray = OS.get_cmdline_user_args()
	var failed: PackedStringArray = []
	for path: String in paths:
		# Ignores the cache: each script is compiled again, even if it was already loaded.
		var script: Script = (
			ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as Script
		)
		if script == null or not script.can_instantiate():
			failed.append(path)
	for path: String in failed:
		printerr("Did not compile: %s" % path)
	print("Scripts compiled: %d of %d" % [paths.size() - failed.size(), paths.size()])
	quit(1 if not failed.is_empty() else 0)
