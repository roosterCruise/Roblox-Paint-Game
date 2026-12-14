# Tasks — Paint Simulator

## Milestone 0 — Environment & foundation

- [x] Verify repo root, Git config, remote, Rojo project, rokit.toml, source layout
- [x] Verify Studio MCP connection, Explorer hierarchy, Rojo sync, playtest runs
- [x] Add .gitignore
- [x] Write CLAUDE.md, GAME_DESIGN.md, ARCHITECTURE.md, TASKS.md, DECISIONS.md
- [ ] Owner: make Git usable from the terminal (install Git for Windows, or add GitHub Desktop's git to PATH)
- [ ] Owner approval: remove template `Hello.luau`, clean template properties from `default.project.json`
- [ ] First commit + push to `origin/main`
- [ ] Owner: answer the open questions in GAME_DESIGN.md needed for the prototype (1, 2, 3, 4, 5, 6, 8)
- [ ] Owner: approve the colour model (D-007)
- [ ] (Optional) Add StyLua + Selene via Rokit for formatting/linting

## Milestone 1 — Colour core (pure shared modules, no gameplay)

- [ ] `Shared/Color/ColorSpace.luau`: sRGB ↔ linear ↔ XYZ ↔ Lab
- [ ] `Shared/Color/ColorDifference.luau`: CIEDE2000 + accuracy score (check against published test pairs)
- [ ] `Shared/Definitions/Pigments.luau`: white base + approved starter tints
- [ ] `Shared/Color/PaintMixer.luau`: recipe → Color3 (KM, N = 3)
- [ ] Unit tests for the above. Tune pigment values by eye in Studio (swatch preview).

## Milestone 2 — First playable prototype

- [ ] `default.project.json`: `ReplicatedStorage.Remotes` (OrderAssigned, AddTint, MixPaint, SubmitPaint, OrderResult)
- [ ] `Shared/Config/GameConfig.luau`: payout and accuracy thresholds (approved values)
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
- [ ] Customer patience · VIP orders · colour-matching bonuses
- [ ] Shaking / mixing quality · test patch visuals · spills and cleanup
- [ ] Store painting and upgrades · finishes · gallery
- [ ] Production, line capacity and customer frequency upgrades · unlockable paints and colours
