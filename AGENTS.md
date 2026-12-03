# Project instructions

## Purpose and scope
Reusable local-first starter with one removable practice demo. No Magnet the
Drain content, persistence, shops, inventories, catalogs, or unrelated systems.
Read global Roblox rules first. Local source and default.project.json are authoritative.

## Actual runtime ownership
- src/server/ -> ServerScriptService.Server (Script from init.server.luau).
  CurrencyService owns private balances; GameplayConfig owns initial/reward/cooldown
  values; Demo/PracticeStation owns the demo prompt lifecycle and cooldowns.
- src/client/ -> StarterPlayer.StarterPlayerScripts.Client (LocalScript from init.client.luau).
  CoinHud owns the code-authored UI and attribute listener.
- src/shared/ -> ReplicatedStorage.Shared. StateNames is only a display contract.
- assets/maps/Demo.rbxmx -> Workspace.Demo, complete persistent static demo map.
- assets/models/ and assets/ui/ are export destinations, currently unmapped.
  Add explicit mappings before using new exports at runtime.
- art-source/, tools/, docs/, build/ never enter runtime mappings.
- Keep --!strict, small modules, explicit bootstrap order, guarded Start/Stop, and
  event cleanup. Server-owned balances and cooldowns must not yield mid-transaction.
- Do not introduce remotes when ProximityPrompt and Player attributes suffice.

## Tools and commands
Rokit pins rojo-rbx/rojo@7.7.1. Run from this project folder:

```powershell
rojo build default.project.json -o build/Roblox-Starter-Blueprint.rbxlx
rojo serve default.project.json --address 127.0.0.1 --port 34872
rojo sourcemap default.project.json --output build/sourcemap.json
python tools/check_project.py
```

When PATH lacks Rojo, use C:\Users\ASUS VivoBook\.rokit\bin\rojo.exe.
Open build/Roblox-Starter-Blueprint.rbxlx, not the preserved base.rbxl.
Do not publish. Do not change cloud bindings without explicit user instruction.

## Studio and export policy
Confirm intended Studio instance and Edit mode before editor operations.
Never edit Rojo-managed Source via MCP. Never run Script Sync on mapped scripts.
Preserve local snapshots before migration/export; never replace working code with
empty scaffolds. The pre-migration base and config are in docs/preserved/.
Use targeted reads and bounded edits with ChangeHistoryService recordings where supported.
Export exactly Workspace.Demo as XML model to assets/maps/Demo.rbxmx after editor
changes. Export reusable models/UI to their matching asset folders, map explicitly,
rebuild, and verify files exist. Record external dependencies if any are introduced.
Do not leave persistent editor content only in Studio or generated build files.
Use rebuild/reopen for content/property changes that Rojo cannot live-sync.
Syncback only in an isolated clean branch/worktree; preview with --dry-run --list,
review every diff, and avoid overwriting newer local code from old snapshots.
The optional tools/generate_demo_map.py overwrites the map; do not run it over
hand-authored changes without first preserving them.

## Validation and handoff
The user performs gameplay and visual tests. Do not start Play mode, automated
gameplay tests, screenshots, or visual review loops unless explicitly requested.
Run available static checks and Rojo build. Report unavailable type/lint tools and
never label syntax compilation or structural checks as gameplay tests.
Report exact paths for permission blocks; continue independent work.
Finish with changes, project/build paths, checks, remaining setup, and the manual
spawn/interact/reward/HUD/cooldown/two-player balance checklist.
New copies need fresh Git history and no inherited cloud place bindings. Never
reset or delete history in this existing repository as part of template setup.
