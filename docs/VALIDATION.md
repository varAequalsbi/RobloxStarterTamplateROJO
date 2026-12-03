# Migration validation

Validated on 2026-12-04 (user local date).

- Inspected global C:\Users\ASUS VivoBook\.codex\AGENTS.md and project instructions.
- Studio instance fba84247-a1ba-4b47-83c0-b5f3136be0e4 was named
  Roblox-Starter-Blueprint, open on base.rbxl in Edit mode. PlaceId and GameId
  were both 0. Its three scaffold sources matched local files. No existing
  gameplay systems were found. The original Studio place was not mutated.
- Preserved base.rbxl as docs/preserved/base-before-migration.rbxl before edits.
  SHA-256 for both: 8844D1A8AF186F7B2AD6E2D2AA80EA7931E637BFB527382E30315AFBBB20208C.
  Preserved original mapping in docs/preserved/default-before-migration.project.json.
- Installed CLI reports Rojo 7.7.1, now pinned in rokit.toml. A local
  RojoManagedPlugin.rbxm was found. No running Rojo process was found at inspection.
- Rojo build and sourcemap generation passed. The map is a local XML model at
  assets/maps/Demo.rbxmx; no visual content from this task remains only in Studio.
- All seven new/updated Luau files passed loadstring syntax compilation in the
  confirmed Studio's Edit context. Compiled functions were never called; no script
  Source was modified via MCP. This does not perform Luau type analysis.
- tools/check_project.py checks mapping paths, absence of cloud bindings, source
  map objects, generated script/source integrity, strict headers, bootstrap classes,
  no custom remotes, and the preserved original's hash.
- Selene, StyLua, and luau-analyze were not available on PATH; no full static type
  analysis or lint pass is claimed. Python 3.12 is available for structural checks.

Manual setup remains: open the generated place, ensure Script Sync is disconnected
for the managed scripts, run the documented Rojo serve command, and connect the
Rojo plugin. The new plugin connection is not yet verified. All implementation
and assets are local and the generated place can be opened without a live server.

No Play mode, gameplay tests, screenshots, visual review loop, or publishing was
performed. The README manual checklist is the user's runtime acceptance pass.
