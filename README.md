# Practice

Practice tools for Sir Fallen: practice mode, teleport mode and two speed
readouts.

A mod for the [Sir Fallen Mod Manager](https://github.com/sir-fallen-modded/sf-mod-manager/blob/main/README.md).
Repo: https://github.com/sir-fallen-modded/sir-fallen-practice

## What it does

- **Practice mode:** place a checkpoint anywhere and respawn at it with the max
  horizontal speed and max fall speed you had. Use the scroll wheel to change
  those speeds.
- **Teleport mode:** move between the level's own checkpoints.
- **Speed readouts** at the top right: max horizontal speed (blue) and max fall
  speed (orange).

Neither mode works while the TAS is on, or in a public level.

## Keys

Practice mode:

| Key | What it does |
|---|---|
| ` (backtick) | Turn practice mode on or off |
| C | Place a checkpoint where you are |
| M | Remove the checkpoint |
| Ctrl | Respawn at the checkpoint straight away |
| Scroll wheel | Raise or lower the max horizontal speed or max fall speed by 0.5 |
| V | Switch the scroll wheel between max horizontal speed and max fall speed |

Teleport mode:

| Key | What it does |
|---|---|
| Alt | Turn teleport mode on or off |
| Left and Right | Go to the previous or next checkpoint |

HUD:

| Key | What it does |
|---|---|
| H | Toggles the modded HUD |

Practice uses the ` key (the claim `dev_console_key`), so it can't run with
another mod that also claims it. It also takes the C key from the game's
countdown action while the mod is on. Its keys do nothing while the level
editor is open.

## Leaderboards

A run with practice or teleport mode on is left off leaderboards.

## Requirements

- Sir Fallen on Steam, run through the Sir Fallen Mod Manager.
- Sir Fallen Mod API 1.0.0 or newer (built into the manager).
- Works with TAS, Uncapped FPS and the Level Editor.

## Build and test

From `../../sf-sdk` (see its README for setup):

```powershell
.\sfmod.ps1 check practice
.\sfmod.ps1 build practice      # dist\practice-1.0.0.zip
```

To try a change in the game, add this folder in the manager with **Add mod
folder**. Modded play has its own save (see "Testing in the game safely" in
[sf-sdk/CONTRIBUTING.md](https://github.com/sir-fallen-modded/sf-sdk/blob/main/CONTRIBUTING.md)).

This repo is the source of the mod: change the files here. (In the friends
test some were copied from Frogorian's level editor fork with `sfmod sync`; that
`sync.json` is gone, it is in the git history.)

## Status

On the SF API (manifest 2, sf_api 2): a mode and a respawn handler. Not yet
tested in the game: see [TEST_PLAN_practice.md](TEST_PLAN_practice.md).
Version stays `1.0.0` until the public release.

## Contributing and rules

[CONTRIBUTING.md](CONTRIBUTING.md). Every listed mod follows the
[mod rules](https://github.com/sir-fallen-modded/sf-mod-manager/blob/main/index/MOD_RULES.md).

## Licence

MIT. See [LICENSE](LICENSE).
