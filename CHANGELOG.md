# Practice

## 1.0.0
- The speed readouts and the practice/dev mode labels hide while the pause menu is open (they sat on its Gold counter).
- Practice mode, dev mode and the speed readouts from the level editor build, as their own mod.
- The FPS counter moved to the Uncapped FPS mod (Settings > Display > Show FPS).
- Public version (still 1.0.0): manifest 2. Practice tells Mod API what it does
  through the SF API: a mode (runs are assisted, it owns the keyboard) and the
  respawn handler for the practice checkpoint. It claims the ` key
  (`dev_console_key`) and reserves the `countdown` keys (C) itself, instead of
  the old `practice_keys` / `tas_keys` flags. It spots the TAS through the SF
  API instead of naming its autoload, and stands down while the level editor
  is open (it used to be switched off by the level editor).
- `sync.json` (the friends-test copy rules from the level editor fork) is gone:
  this repo is the source now. It is in the git history.
