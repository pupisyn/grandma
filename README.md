# grandma
Grandma's Been Weird Lately Roblox Horror Game
yo

## Development

Scripts live in this repository and sync into Roblox Studio with [Rojo](https://rojo.space).
The map, models and lighting stay in Studio.

| Folder | Live location in Studio | Also synced to |
|---|---|---|
| `src/server` | ServerScriptService | ServerStorage > GrandmaV4 > Server |
| `src/shared` | ReplicatedStorage | ServerStorage > GrandmaV4 > Shared |
| `src/client` | StarterPlayer > StarterPlayerScripts | ServerStorage > GrandmaV4 > Client |
| `src/tools` | ServerStorage > GrandmaV4 > Tools (map building, edit only) | |

The live scripts and the GrandmaV4 copies come from the same files, so `GrandmaInstall.sync()`
is no longer needed. Don't run `GrandmaInstall.uninstall()` while Rojo is connected. Don't delete
`GrandmaV4`: the game loads its characters from `GrandmaV4.Characters`.

File names set the script type: `Name.server.luau` is a Script, `Name.client.luau` is a
LocalScript, and `Name.luau` is a ModuleScript.

### Before you connect Rojo

Rojo makes Studio match this folder. If Studio has newer scripts, connecting replaces them with
the older ones here. Every time:

1. Pull the latest changes from GitHub.
2. Make sure any script edits made in Studio (by a person or an AI tool) are in this folder first.
3. Read the list of changes in the Rojo plugin. If you see changes you didn't expect, cancel.

### Setup

1. Install [Rokit](https://github.com/rojo-rbx/rokit), then run `rokit install` in this folder.
2. Run `rojo plugin install` and restart Studio.
3. Run `rojo serve`, open the game in Studio, and click Connect in the Rojo plugin.

Edit synced scripts in the files, not in Studio, because Rojo can overwrite Studio changes.
