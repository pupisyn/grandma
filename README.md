# grandma
Grandma's Been Weird Lately Roblox Horror Game
yo

## Development

Scripts live in this repository and sync into Roblox Studio with [Rojo](https://rojo.space).
The map, models and lighting stay in Studio.

| Folder | Location in Studio |
|---|---|
| `src/server` | ServerScriptService |
| `src/shared` | ReplicatedStorage |
| `src/client` | StarterPlayer > StarterPlayerScripts |
| `src/gui` | StarterGui |

File names set the script type: `Name.server.luau` is a Script, `Name.client.luau` is a
LocalScript, and `Name.luau` is a ModuleScript.

### Setup

1. Install [Rokit](https://github.com/rojo-rbx/rokit), then run `rokit install` in this folder.
2. Run `rojo plugin install` and restart Studio.
3. Run `rojo serve`, open the game in Studio, and click Connect in the Rojo plugin.

Edit synced scripts in the files, not in Studio, because Rojo can overwrite Studio changes.
