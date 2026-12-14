# CLAUDE.md — Paint Simulator

Persistent instructions for Claude Code working in this repository. Read this first, then
`ARCHITECTURE.md`, `DECISIONS.md` and `TASKS.md` as needed. `GAME_DESIGN.md` is the source of
truth for what the game *is*; never add mechanics that are not marked **Confirmed** there
without asking the owner.

## What the game is

Paint Simulator is a Roblox paint-mixing simulator. The paint-mixing mechanic is the
highest priority; everything else supports it.

Core loop:
1. A customer requests a colour → the player receives the colour target.
2. The player manually adds tint amounts to a base paint.
3. The player mixes the paint, optionally does a test patch.
4. The player submits; the **server** calculates colour accuracy and pays money.
5. The next customer arrives.

## Environment

- Windows, Roblox Studio, Luau, Rojo 7.7.1 (via Rokit, `rokit.toml`), GitHub
  (`origin` = github.com/roosterCruise/Roblox-Paint-Game, branch `main`).
- Git for Windows is installed at `C:\apps\Misc\Git\cmd\git.exe` (on the user PATH). If `git`
  isn't recognized, the shell has a stale PATH: call it by that full path.
- Studio place: "Paint Store Simulator", placeId 89926826845197.
- The owner has a limited API budget: avoid broad re-analysis, repeated file dumps, and
  unnecessary subagents. Read only what a task needs.

## Rojo — how source is managed

- `default.project.json` maps the repo into the DataModel:
  - `src/shared` → `ReplicatedStorage.Shared` (Folder; code both sides can require)
  - `src/server` → `ServerScriptService.Server` (Script, from `init.server.luau`)
  - `src/client` → `StarterPlayer.StarterPlayerScripts.Client` (LocalScript, from `init.client.luau`)
- File naming: `*.server.luau` = Script, `*.client.luau` = LocalScript, `*.luau` = ModuleScript,
  `init.*.luau` makes the containing folder become that script.
- **The repo is the source of truth for all code.** Edit files here; Rojo syncs them into Studio.
  Never create or edit Rojo-managed scripts directly in Studio (Rojo will overwrite them, or
  you'll create competing copies).
- Things Rojo does *not* manage (built world geometry, UI built visually, lighting tweaks) live in
  the Studio place file. If such an asset needs to become code-managed, discuss first.
- `rojo serve` must be running and the Studio Rojo plugin connected for sync.

## Architecture rules (summary — details in ARCHITECTURE.md)

- One server entry point (`src/server/init.server.luau`) and one client entry point
  (`src/client/init.client.luau`). They require and start modules; no other Scripts/LocalScripts
  unless there is a specific reason (record it in DECISIONS.md).
- Server systems are ModuleScripts in `src/server/Services/`, client systems in
  `src/client/Controllers/`, pure shared logic in `src/shared/`.
- Colour maths lives in **one** shared implementation (`src/shared/Color/`) used by both the
  client (preview) and server (authoritative result). Never duplicate it.
- Tunable numbers go in `src/shared/Config/` or definition modules, not scattered literals.
- RemoteEvents/RemoteFunctions are declared in `default.project.json` under
  `ReplicatedStorage.Remotes` so names are fixed and visible in one place.
- Create folders/modules only when a real feature needs them. No placeholder files.

## Security rules (non-negotiable)

- The server is authoritative for: orders, mix results, accuracy, money, inventory, upgrades,
  progression and saved data.
- Clients send **intent** (e.g. "add 2 units of tint X", "submit mix"), never results
  (never "my colour is RGB(...)" or "give me 50 money").
- Every remote handler validates: argument types, ranges, that the referenced IDs exist,
  that the player is in a valid state for the action (e.g. has an active order), and rate.
- Treat anything from a client as hostile. Don't trust `Instance` arguments without checks.
- Data store keys use `Player.UserId`.

## Coding conventions

- Luau with `--!strict` at the top of new modules where practical; type exported interfaces.
- Modules return a table; services expose `Init()` (wire-up, no yielding) and `Start()`
  (may yield/connect) if they need lifecycle; keep it that simple.
- Names: `PascalCase` modules/types/public functions, `camelCase` locals,
  `UPPER_SNAKE_CASE` constants.
- Use `game:GetService(...)`. Use `task.*` (not `wait`/`spawn`/`delay`).
- Small focused modules; avoid giant scripts and avoid abstraction layers with one user.
- Document public functions of shared modules with a short comment describing inputs/outputs.
- Before using an engine API you're unsure about, call the Studio MCP `get_best_practices`
  tool; prefer current APIs (e.g. Input Action System over ContextActionService).

## Scope discipline

- Only change files relevant to the current task. Don't refactor unrelated systems.
- Don't move, delete or overwrite existing files without explaining and getting approval.
- Record significant technical/design decisions in DECISIONS.md; check it before deciding
  something that may contradict an earlier decision.
- Update TASKS.md checkboxes when finishing milestone items.

## Testing changes

1. Pure modules: unit tests in `tests/Cases/<Module>_Test.luau` (synced to
   `ServerStorage.UnitTest`). Start a playtest, then `execute_luau` on the **Server** DataModel:
   `return require(game:GetService("ServerStorage").UnitTest.RunUnitTest)(filterOrNil, 5)`.
   Write tests against the intended contract, not the current output. Note: adding new top-level
   paths to `default.project.json` requires restarting `rojo serve`.
2. Gameplay: start a playtest with MCP `start_stop_play`, read `get_console_output`, inspect
   with `search_game_tree` / `execute_luau` on the Server or Client DataModel, then stop the
   playtest.
3. Always stop playtests you start. Report test results honestly, including failures.

## Using Roblox Studio MCP

- Call `list_roblox_studios` to get the `studio_id`; confirm it's the Paint Store Simulator place.
- Use MCP for **inspection, testing and appropriate Studio-only operations** (world building,
  UI layout, properties Rojo doesn't manage). Don't use it to write Rojo-managed scripts.
- Don't create test objects in the Edit DataModel; if something temporary is unavoidable, remove
  it afterwards. Don't save/publish the place without the owner's approval.
- `execute_luau` blocks Studio until it yields; keep snippets small.

## Owner context

The owner has programming experience but is new to Roblox. Briefly explain Roblox-specific
concepts when they come up; don't explain general programming. Ask rather than invent
requirements.
