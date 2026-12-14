# Architecture — Paint Simulator

## 1. Roblox client–server model (primer)

- **Server** (`ServerScriptService`, `ServerStorage`): one authoritative copy of the game. Only
  the server can safely change money, inventory, orders and saved data. Clients cannot see these
  two containers.
- **Client** (`StarterPlayerScripts`, `StarterGui`): runs on each player's device; handles input,
  UI, camera and visual effects. **Exploiters fully control their client**, so nothing the client
  says can be trusted.
- **ReplicatedStorage**: replicated to everyone. Holds shared ModuleScripts (pure logic, config,
  definitions) and the RemoteEvents/RemoteFunctions both sides use to talk.
- **Script / LocalScript / ModuleScript**: a Script runs on the server, a LocalScript runs on the
  client, and a ModuleScript is a library that runs only when `require`d. It runs on whichever
  side requires it.
- **RemoteEvent** (fire-and-forget) and **RemoteFunction** (request/response) are the only
  client↔server channels. Prefer RemoteEvents; a server→client RemoteFunction can hang the server,
  so never use one that way.
- **Replication of state**: the server can expose read-only state to clients via Instance
  attributes, `leaderstats`, or RemoteEvents carrying updates.

## 2. Repository → DataModel mapping (Rojo)

| Repo path                     | Studio location                                 | Kind        |
|-------------------------------|-------------------------------------------------|-------------|
| `src/shared/`                 | `ReplicatedStorage.Shared`                      | Folder      |
| `src/server/init.server.luau` | `ServerScriptService.Server`                    | Script      |
| `src/server/<children>`       | children of `ServerScriptService.Server`        | Modules     |
| `src/client/init.client.luau` | `StarterPlayer.StarterPlayerScripts.Client`     | LocalScript |
| `src/client/<children>`       | children of `Client`                            | Modules     |
| `tests/`                      | `ServerStorage.UnitTest` (runner + `Cases/`)    | Modules     |
| (project.json, planned)       | `ReplicatedStorage.Remotes`                     | Remotes     |

World geometry, visually built UI and lighting stay in the Studio place (not Rojo-managed) unless
we decide otherwise.

## 3. Target folder structure

Created **incrementally**: a folder/module is added only when the feature that needs it is built.
Items marked *(later)* aren't part of the first prototype.

```
src/
  shared/                       -> ReplicatedStorage.Shared
    Config/
      GameConfig.luau           tunables: reward rates, accuracy thresholds, limits
    Definitions/
      Pigments.luau             tint/base pigment data (id, name, KM coefficients, strength)
      Paints.luau               paint types (v1: one)                      (later if trivial)
    Color/
      ColorSpace.luau           sRGB <-> linear <-> XYZ <-> CIELAB conversions
      PaintMixer.luau           recipe -> mixed colour (Kubelka-Munk model)
      ColorDifference.luau      CIEDE2000 deltaE + accuracy score
    Scoring.luau                deltaE -> accuracy % -> payout multiplier (uses GameConfig)
    Types.luau                  shared type definitions, once more than one module needs them
  server/                       -> ServerScriptService.Server
    init.server.luau            bootstrap: requires and starts services in order
    Services/
      OrderService.luau         customer queue, current order per player, target colours
      MixingService.luau        validates tint/mix/submit requests, holds per-player recipe
      EconomyService.luau       money, payouts from accuracy
      DataService.luau          persistence (session-locked DataStore)       (later)
      ProgressionService.luau   (later)   InventoryService.luau (later)
      UpgradeService.luau       (later)   PatienceService (or part of OrderService, later)
  client/                       -> StarterPlayerScripts.Client
    init.client.luau            bootstrap: requires and starts controllers
    Controllers/
      MixingController.luau     paint-mixing UI + local preview using shared PaintMixer
      CustomerController.luau   shows current order / target swatch
      HUDController.luau        money, notifications
      TestPatchController.luau  (when test patch visuals exist)
      StationController.luau    paint station interactions (ProximityPrompt)  (when needed)
      InventoryController / UpgradeController / StoreCustomizationController  (later)
```

## 4. Module responsibilities and boundaries

- **Shared/Color**: pure functions with no Instances, no remotes and no state. Both sides use the
  *same* code: the client for instant previews, the server for authoritative results.
- **Shared/Definitions & Config**: static data only. Pigment IDs here are the only valid IDs the
  server accepts.
- **Server Services**: own all mutable gameplay state, keyed by player. Each service owns its
  remote handlers and validates them. Services may call each other through their public functions
  (e.g. MixingService → EconomyService.Award). No service writes another service's state directly.
- **Client Controllers**: present state and send intent. They hold no authoritative state.

## 5. Communication (prototype flow)

```
Server OrderService ──OrderAssigned(orderId, targetColor)──▶ Client CustomerController
Client MixingController ──AddTint(pigmentId, units)──▶ Server MixingService (validate, update recipe)
Client MixingController ──MixPaint()──▶ Server MixingService (mark mixed)
Client  (test patch: local preview via shared PaintMixer; server-confirmed if it ever costs anything)
Client MixingController ──SubmitPaint()──▶ Server MixingService
      └─ server: PaintMixer(recipe) → ColorDifference(target, result) → EconomyService.Award
Server ──OrderResult(accuracy, payout)──▶ Client; OrderService assigns the next customer
```

Validation on each handler: types and ranges, pigment ID exists, the player has an active order,
total units within a cap, sensible state transitions (can't submit an unmixed or empty can), and a
simple rate limit.

## 6. Where important calculations happen

| Calculation                 | Where                                   | Notes                                       |
|-----------------------------|-----------------------------------------|---------------------------------------------|
| Mixed colour from recipe    | Shared `PaintMixer`; **server is authoritative** | Client copy is for preview only     |
| Colour accuracy (ΔE)        | Server (shared `ColorDifference`)       | Client may show an estimate                 |
| Payout                      | Server `EconomyService`                 | From accuracy plus config                   |
| Target colour generation    | Server `OrderService`                   | Picked from reachable recipes (see below)   |
| Persistence                 | Server `DataService`                    | Keys by `UserId`                            |

## 7. Paint-mixing model (recommended — not yet implemented)

### Options compared

| Approach | How it works | Realism | Cost | Verdict |
|---|---|---|---|---|
| RGB averaging | weighted mean of sRGB | Poor: blue+yellow → grey, tints don't behave like pigment | Trivial | Reject |
| Multiplicative "subtractive" RGB | multiply reflectances per channel | Better hue, but darkens too fast; no concept of tint strength or white base | Trivial | Too crude |
| **Kubelka-Munk, per channel (3 bands)** | each pigment has absorption K and scattering S per band; mix K and S linearly by amount; convert K/S back to reflectance | Good for tint-into-white-base; blue+yellow → green; strong tints dominate naturally | ~20 flops per band per pigment | **Recommended v1** |
| Kubelka-Munk, spectral (8–38 bands) | same maths over wavelength bands, then CIE matching functions → XYZ → sRGB | Best (spectral.js-style); handles tricky hues | Still cheap (<1k flops), more data authoring | Upgrade path |
| Mixbox (latent KM) | proprietary pigment model | Excellent | Cheap | Licence is non-commercial: unsuitable for a monetised game |

### Recommendation: two-constant Kubelka-Munk over N bands, starting with N = 3

This matches how a real paint store works: a white base (high scattering) plus small amounts of
strongly absorbing tints.

For each band λ (start with linear R, G, B):

```
K_mix = Σ amount_i · K_i(λ)          S_mix = Σ amount_i · S_i(λ)
q     = K_mix / S_mix
R(λ)  = 1 + q − sqrt(q² + 2q)        -- reflectance of an opaque film, 0..1 linear
```
Then linear → sRGB → `Color3` for display.

- **Cheap**: a few multiply-adds and one sqrt per band. Trivial on server and client.
- **Intuitive**: tiny amounts of black darken a lot, white lightens, blue + yellow → green, and
  tints have a natural "strength".
- **Multi-pigment**: sums over any number of pigments.
- **Expandable**: pigment data is `{K = {...}, S = {...}}` arrays of length N. Moving to 8–16
  spectral bands later changes data and the final conversion step, not the interface
  `PaintMixer.Mix(recipe) -> Color3`. Finishes (gloss etc.) can later be a rendering layer on top.
- **Server-validatable**: the server recomputes from the recipe (integer units), so the client
  never supplies a colour.
- **Authoring pigments**: K and S per band can be derived from a pigment's masstone colour plus a
  "tint strength" knob, then tuned by eye in Studio.

### Colour accuracy and rewards

- Convert target and result to **CIELAB** and measure **CIEDE2000 (ΔE00)**. This is the industry
  standard for "how different do these look to a human". Around 60 lines of Luau, and cheap.
- Rough perceptual meaning: ΔE < 1 not noticeable · 1–2 only on close inspection · 2–5 noticeable
  · 5–10 clearly different · > 10 a different colour.
- **Proposed** (needs owner approval): accuracy % = `clamp(100 − ΔE · k)`, with tiers such as
  Perfect / Excellent / Good / Poor / Rejected driving the payout multiplier. Base payout and
  tiers live in `GameConfig`. The future "colour matching bonuses" hook into these tiers.
- **Fairness**: targets should be generated from recipes that are actually reachable with the
  player's unlocked tints (pick a random valid recipe, mix it, use that as the target), so a
  perfect match is always possible.

## 8. Adding new features

1. Check GAME_DESIGN.md (is the feature confirmed?) and DECISIONS.md.
2. Put pure rules and data in `shared/`, authoritative state and remote handlers in a server
   Service, and presentation in a client Controller.
3. Declare any new remotes in `default.project.json` under `ReplicatedStorage.Remotes`.
4. Register the service/controller in the relevant bootstrap (`init.*.luau`).
5. Add tunables to `GameConfig`. Record significant choices in DECISIONS.md and update TASKS.md.
