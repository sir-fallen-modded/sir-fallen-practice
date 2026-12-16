> **Merged into [sf-sdk/TEST_PLAN.md](https://github.com/sir-fallen-modded/sf-sdk/blob/main/TEST_PLAN.md) (Wave 3, 2026-12-12). Follow that one; this file is kept for reference.**

# Test plan: Practice on the SF API (area B, 2026-12-11) — ALL UNTESTED

Nothing here has run in the game. The agent never starts the game or Godot.

What changed: Practice registers with Mod API itself: a mode (SPEC 3.5) and a
respawn handler (3.6, `place_on_respawn`), instead of Mod API reading the
`PracticeMode` stub. It claims `dev_console_key` (the ` key) and reserves
`countdown` / `controller_countdown` (the C key) in its manifest instead of the
`practice_keys` / `tas_keys` flags. It no longer reserves `ghost_online` (the
TAS does). The TAS is spotted with `ModAPI.input_active()`. While the level
editor is open (`ModAPI.exclusive_owner()`), Practice ignores its keys and
the scroll wheel, and is not counted as on.

Use the next-edition manager with the new Mod API.

### P1. It loads and registers (UNTESTED)
- [ ] Turn on Practice only. Play. The game reaches a level.
- [ ] `sf_report.json`: `registrations.practice` has `mode` and
      `respawn_handler`; `claims.dev_console_key` is `practice`;
      `reserved_actions` has `countdown` and `controller_countdown`.

### P2. Practice mode (UNTESTED)
- [ ] ` turns practice mode on (the panel shows top right). The game's dev
      console does not open.
- [ ] C places a checkpoint (flag). Die: you respawn on it with its max speed
      and max fall speed, and the double jump you had.
- [ ] Ctrl respawns at once. M removes the checkpoint. V and the scroll wheel
      change the speed caps by 0.5.
- [ ] Alt: teleport mode, Left / Right go through the level's checkpoints.
- [ ] Finish a level with practice or teleport mode on: no leaderboard submit.
- [ ] Ctrl+R (the game's shortcut) does nothing while practice mode is on.
- [ ] Turn practice mode off: dying respawns at the game's checkpoint again.

### P3. With the other mods (UNTESTED)
- [ ] Practice + TAS: turn practice mode on, then pick a TAS movie. Practice
      and teleport mode turn off, the practice panel is empty.
- [ ] Practice + Level Editor: turn practice mode on, then open the level
      editor from the pause menu. In the editor, the scroll wheel zooms (no
      speed change), ` is quick Play and does not toggle practice mode, Alt
      doesn't toggle teleport mode, and no yellow flag appears. Quick Play:
      dying respawns at the level's own spawn, not the practice checkpoint.
      Leave the editor: practice mode is still on, as before.
- [ ] Practice + Uncapped FPS with Show FPS: the FPS counter sits under the two
      speed readouts.

Fails? Send `sf_report.json` and `%APPDATA%\SirFallenModdedNext\logs\godot.log`.
