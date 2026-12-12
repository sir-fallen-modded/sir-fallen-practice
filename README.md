# Practice

Practice tools for Sir Fallen: practice mode, teleport mode and two speed
readouts.

A mod for the [Sir Fallen Mod Manager](../../sf-mod-manager/README.md).
Repo: `https://github.com/<org>/practice` (TODO: org name).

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

Practice uses the ` key, so it can't run with another mod that also claims it.

## Leaderboards

A run with practice or teleport mode on is left off leaderboards.

## Requirements

- Sir Fallen on Steam, run through the Sir Fallen Mod Manager.
- Sir Fallen Core 1.0.0 or newer (built into the manager).
- Works with TAS, Uncapped FPS and the Level Editor.

## Build and test

From `../../sf-sdk` (see its README for setup):

```powershell
.\sfmod.ps1 check practice
.\sfmod.ps1 build practice      # dist\practice-1.0.0.zip
```

To try a change in the game, add this folder in the manager with **Add mod
folder**. Modded play has its own save (see "Testing in the game safely" in
[sf-sdk/CONTRIBUTING.md](../../sf-sdk/CONTRIBUTING.md)).

Some files come from Frogorian's level editor fork (`sfmod sync practice`,
`sync.json`). Change them there, or tell Frogorian, or `sync` will overwrite your
change.

## Status

Moving to the SF API (sf_api 2) for the public version. Until then it runs on
Core's bridge for old mods. Version stays `1.0.0` until the public release.

## Contributing and rules

[CONTRIBUTING.md](CONTRIBUTING.md). Every listed mod follows the
[mod rules](../../sf-mods-index/MOD_RULES.md).

## Licence

MIT. See [LICENSE](LICENSE).
