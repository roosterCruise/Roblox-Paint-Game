# Tasks — Paint Simulator

## Milestone 0 — Environment & foundation

- [x] Verify repo root, Git config, remote, Rojo project, rokit.toml, source layout
- [x] Verify Studio MCP connection, Explorer hierarchy, Rojo sync, playtest runs
- [x] Add .gitignore
- [x] Write CLAUDE.md, GAME_DESIGN.md, ARCHITECTURE.md, TASKS.md, DECISIONS.md
- [x] Owner: install Git for Windows (C:\apps\Misc\Git; restart Claude Code to pick up PATH)
- [x] Remove template `Hello.luau`, clean template Lighting/SoundService properties
- [ ] First commit + push to `origin/main`
- [ ] Owner: answer the open questions in GAME_DESIGN.md needed for the prototype (1, 2, 3, 4, 5, 6, 8)
- [x] Owner: approve the colour model (D-007)
- [ ] (Optional) Add StyLua + Selene via Rokit for formatting/linting

## Milestone 1 — Colour core (pure shared modules, no gameplay)

- [x] `Shared/Color/ColorSpace.luau`: sRGB ↔ linear ↔ XYZ ↔ Lab
- [x] `Shared/Color/ColorDifference.luau`: CIEDE2000 (verified against published test pairs); accuracy score deferred (D-015)
- [x] `Shared/Definitions/Pigments.luau`: white base + starter tints Black/Red/Yellow/Blue
- [x] `Shared/Color/PaintMixer.luau`: recipe → Color3 (KM, N = 3)
- [x] Unit tests (`tests/`, 27 passing)
- [x] Remove `src/shared/.gitkeep`
- [x] Fine tint units: strength ×0.01, cap 3000/tint (D-016)
- [x] `Shared/Config/GameConfig.luau` + `Shared/Scoring.luau`: accuracy and multiplier (D-017), tested (37 passing)

## Milestone 2 — First playable prototype

- [ ] `default.project.json`: `ReplicatedStorage.Remotes` (OrderAssigned, AddTint, MixPaint, SubmitPaint, OrderResult)
- [ ] Owner: base payout per order; pick from the tint-amount helper ideas (GAME_DESIGN.md Q10)
- [ ] Server `OrderService`: one customer at a time per player; reachable target colour
- [ ] Server `MixingService`: per-player recipe, validated AddTint/Mix/Submit, compute accuracy
- [ ] Server `EconomyService`: in-session money (leaderstats), payout on submit
- [ ] Client `CustomerController`: target swatch
- [ ] Client `MixingController`: tint buttons, mix button, live preview / test patch swatch, submit
- [ ] Client `HUDController`: money + result notification
- [ ] Minimal paint station in Studio (world geometry, ProximityPrompt to open mixing UI)
- [ ] Playtest end-to-end: order → mix → submit → paid → next order

## Milestone 3+ — Later (each needs design approval first)

- [ ] Data persistence (decide D-011)
- [ ] Tint unlocks (server-owned unlock state; orders already respect it via D-012)
- [ ] Sheens (design questions in GAME_DESIGN.md #9; D-013)
- [ ] Customer patience · VIP orders · colour-matching bonuses
- [ ] Shaking / mixing quality · test patch visuals · spills and cleanup
- [ ] Store painting and upgrades · finishes · gallery
- [ ] Production, line capacity and customer frequency upgrades · unlockable paints and colours
