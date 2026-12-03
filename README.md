# Roblox Starter Blueprint

A reusable local-first Rojo + Studio MCP foundation with a removable practice demo.
The source of truth is this folder, not a cloud place or the generated build.

## Start here

Required: Roblox Studio, Rojo 7.7.1 CLI, and the matching Rojo Studio plugin.
Rokit is recommended; `rokit.toml` pins the verified Rojo version. Python 3 is
optional for the asset generator and structural checks, not for building/playing.

Run these commands in PowerShell:

```powershell
Set-Location 'D:\Kode\RobloxGame\Roblox-Starter-Blueprint'
rokit install
rojo build default.project.json -o build/Roblox-Starter-Blueprint.rbxlx
rojo serve default.project.json --address 127.0.0.1 --port 34872
```

On this machine Rokit's bin directory is not on the agent shell PATH. These exact
commands also work without changing PATH:

```powershell
& 'C:\Users\ASUS VivoBook\.rokit\bin\rojo.exe' build default.project.json -o build/Roblox-Starter-Blueprint.rbxlx
& 'C:\Users\ASUS VivoBook\.rokit\bin\rojo.exe' serve default.project.json --address 127.0.0.1 --port 34872
```

Open `D:\Kode\RobloxGame\Roblox-Starter-Blueprint\build\Roblox-Starter-Blueprint.rbxlx`
in Studio using File > Open from File. The original `base.rbxl` is preserved and
is no longer the working place. Save any unsaved work before switching tabs.
In Studio's Rojo plugin, connect to `localhost`, port `34872`, review the proposed
sync, and accept it. Leave the serve terminal open; Ctrl+C stops it. Install the
plugin with `rojo plugin install` if it is missing. A local Rojo plugin was found
on this machine; an active connection to the new build has not been verified.

Before connecting, disable/disconnect Script Sync for all mapped scripts. Never
let both systems write the same code. Script Sync's current UI state has not been
verified. Rojo serves only on loopback by default; no publishing is required.
Enable Studio's MCP server if using assistant editor operations, then select the
Studio instance whose file is the generated blueprint. Recheck identity when
multiple Studio tabs/instances are open.

## Folder ownership

| Local path | Ownership / destination |
| --- | --- |
| `src/server/` | `ServerScriptService.Server`; server bootstrap and private modules |
| `src/client/` | `StarterPlayer.StarterPlayerScripts.Client`; client bootstrap and HUD |
| `src/shared/` | `ReplicatedStorage.Shared`; shared display contract |
| `assets/maps/Demo.rbxmx` | `Workspace.Demo`; complete static practice area |
| `assets/models/` | Reusable exported models; add explicit mappings when needed |
| `assets/ui/` | Studio-authored UI exports; currently empty because HUD is code-authored |
| `art-source/` | Original art files; never runtime-mapped |
| `tools/` | Local/editor automation; never runtime-mapped |
| `docs/` | Technical notes and preserved pre-migration files |
| `build/` | Disposable generated places, sourcemaps, logs; ignored by Git |

The existing `init.server.luau` and `init.client.luau` convention is retained:
`Server` and `Client` are scripts, with their modules as children. This matters
for `require(script.CurrencyService)` and similar paths. There are no external
runtime dependencies or cloud asset dependencies in the demo. The default Roblox
character is supplied by the engine.

## Example flow

1. Server bootstrap starts `CurrencyService`, then `Demo.PracticeStation`.
2. CurrencyService initializes each player's private session balance to zero.
   It exposes `GetBalance(player): number?` and `Award(player, amount): boolean`.
   Awards must be positive finite integers within the maximum balance. Missing
   sessions, leaving players, fractions, negative values, NaN, infinity, and
   overflowing totals are rejected. Rejected calls return false without mutation.
3. The standard ProximityPrompt handles E on keyboard, tap/click on touch, or
   controller ButtonX. The prompt is disabled in the asset until server setup.
4. On Triggered, the server checks membership, a live character in Workspace,
   living Humanoid, HumanoidRootPart, station/prompt validity, distance, and the
   player's cooldown. It reserves the cooldown and awards without yielding.
   Duplicate/overlapping events within that interval cannot award again.
5. The server writes a `Coins` Player attribute as a display mirror. Clients
   read it, never authorize rewards. Client-local attribute tampering cannot
   change the private server balance. No custom remotes or DataStores exist.
6. The client subscribes before its initial read, displays the current balance,
   and shows brief +coins feedback for later increases. The HUD survives respawn.
   Missing initial replication shows `Coins: ...` until the attribute arrives.

`Start()` guards prevent duplicate connections. `Stop()` disconnects listeners,
clears state/timers, and removes HUD instances. PlayerRemoving clears balances
and cooldowns; leaving/rejoining starts a fresh session. The server validates the
observed character position; this tiny example is not a general movement anticheat.

Change `InitialCoins`, `PracticeReward`, `PracticeCooldownSeconds`, and
`PracticeDistance` in **src/server/GameplayConfig.luau**. Defaults are 0 coins,
5 coins per interaction, 1.5 seconds, and 10 studs. Rebuild/reconnect or sync code,
then start a fresh manual play session to reload modules. No server restart or
cloud update workflow is automated by this template.

## Assets and editor changes

`assets/maps/Demo.rbxmx` is the persistent source map: a 100 x 100 baseplate,
spawn point, labeled station, and prompt, all under `Workspace.Demo`.
No runtime script constructs the map. The HUD is intentionally created on the
client from local source; its UI export directory remains available for later use.

Use MCP for targeted Edit-mode inspection/operations; edit managed Luau only on
disk. Before an editor asset change, save a separate local place snapshot.
After changing the demo, select exactly `Workspace.Demo`, use Studio's Save to
File action, choose XML model format (`.rbxmx`), and save it to
`assets/maps/Demo.rbxmx`. Do not export the whole Workspace into this file.
For reusable models or UI, export to their owning folders and add explicit Rojo
mappings. Avoid embedded runtime scripts in asset exports; put logic in src.

Rebuild after exports and inspect the source diff before accepting a Rojo sync.
For topology, terrain, or other properties that don't live-sync reliably, rebuild
and reopen the local place. Never regard a Studio-only edit or a build/ snapshot
as persisted source. A full-place File > Save does not update the source assets.

The optional deterministic map generator can reset the demo asset:

```powershell
python tools/generate_demo_map.py
```

It overwrites Demo.rbxmx, so preserve any hand-edited asset first. It is not run by
normal builds or at runtime. For broader migrations use Syncback only in an
isolated clean branch/worktree, after saving a snapshot, and preview first:

```powershell
rojo syncback default.project.json --input build/editor-snapshot.rbxlx --dry-run --list
```

Review additions/removals and script differences before applying there without
`--dry-run`; transfer only intentional changes. Never sync an old Studio snapshot
back over newer code. Direct scoped model exports are the preferred daily path.

## Remove the demo

- Remove the PracticeStation require, Start, and Stop calls from the server bootstrap.
- Delete `src/server/Demo/` and remove `Workspace.Demo` from default.project.json.
- Remove `assets/maps/Demo.rbxmx` and `tools/generate_demo_map.py` if no longer useful.
- Add your new game's map/spawn mapping before playing.
- Replace the instruction passed to CoinHud.Start in the client bootstrap.
- Remove the PracticeReward/PracticeCooldownSeconds/PracticeDistance config fields.
- Keep CurrencyService, CoinHud, StateNames, and initial/max balance fields if useful.
  To remove currency too, remove their bootstrap calls, modules, and shared contract.
- Update the demo-specific structural checks in tools/check_project.py for the new map.

There is no hidden demo startup outside the two bootstraps.

## Copy for a new game

Copy this project folder to a new folder **outside the current parent Git repo**.
Exclude build outputs, lock files, `base.rbxl`, and docs/preserved/ from a fresh
project. Copy source, assets, tools, instructions, rokit.toml, and .gitignore.
Do not copy a `.git` directory. Do not delete the original repository's history.
Run `git init` inside the new folder, then make a fresh initial commit. Confirm
`git rev-parse --show-toplevel` points at the new folder before committing.

Rename `name` in default.project.json and update README/build filenames. Use a
new serve port if running multiple games concurrently. The template's project
has no placeId, gameId, placeIds, or universe binding. For any later copied
project, remove inherited placeIds/servePlaceIds configuration and inspect other
cloud/deployment settings. Build a fresh place from source and open that build;
do not reuse a published place snapshot as the new game's working file. Verify
Studio reports PlaceId/GameId 0 before intentionally publishing as a new game.
Never reuse old cloud IDs, credentials, deployment targets, or publish commands.
No cloud binding or publishing is performed by this template.

## Validation and manual handoff

Static commands (use the full Rojo executable path above if needed):

```powershell
rojo build default.project.json -o build/Roblox-Starter-Blueprint.rbxlx
rojo sourcemap default.project.json --output build/sourcemap.json
python tools/check_project.py
```

See docs/VALIDATION.md for this migration's results and limitations.
Gameplay and visuals are tested by the user. Agents must not start Play mode,
automated gameplay tests, screenshots, or repeated visual review unless explicitly
requested. Syntax compilation in Edit mode does not run the code or prove gameplay.

Manual checklist:
- Spawn on the clear baseplate; HUD starts at Coins: 0.
- Approach the station and use E, touch, or controller prompt.
- One accepted interaction grants 5 coins; HUD and brief +5 feedback update.
- Repeated inputs inside 1.5 seconds grant nothing extra; interaction works again afterward.
- Walk out of range/dead characters cannot earn coins.
- In a manual two-player session, each balance and cooldown remain independent.
- Respawn retains the session balance; leave/rejoin resets it.
"# RobloxStarterTamplateROJO" 
