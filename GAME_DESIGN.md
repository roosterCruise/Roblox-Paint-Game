# Game Design — Paint Simulator

Status markers:
- **Confirmed** — approved by the owner; may be implemented.
- **Planned (details TBD)** — the owner has named it as a future feature; specifics need approval
  before implementation.
- **Open question** — needs an owner decision.

Do not add mechanics that aren't listed here. Proposals go under "Open questions" until approved.

## Concept — Confirmed

A Roblox simulator in which the player runs a paint shop and mixes paint to match customers'
requested colours. Paint should behave approximately like physical paint (subtractive mixing,
not RGB averaging). **The paint-mixing mechanic is the top priority.**

## Core gameplay loop — Confirmed

1. A customer requests a particular colour.
2. The player receives the colour target.
3. The player manually adds different tint amounts to a base paint.
4. The player mixes the paint.
5. The player can perform a test patch.
6. The player submits the finished paint.
7. The game calculates colour accuracy.
8. The player receives money based on the result.
9. The next customer arrives.

## Initial version scope — Confirmed

- One paint type.
- Limited colour (tint) options.
- Basic manual mixing tools.

## Tinting system — Confirmed (2026-12-14)

- Mixing works like real-life paint tinting: a base paint plus a set of individual **tints**
  (colourants) that combine to make different colours.
- **Individual tints are unlockable.** The player starts with a subset and unlocks more over time.
- **Customer colour requests reflect the tints the player has unlocked**, so every request can be
  made with what the player owns. More tints mean a wider range of possible orders.
- Tints are added in **whole units** (like a tinting machine's "shots").
- **Tinting is fine-tuned** so colours can be matched accurately: one unit is a small nudge, and
  deep colours take many units.
- **Starting tints:** Black, Red, Yellow, Blue (on a White base).
- **First unlock:** a magenta or violet tint (which one is TBD).
- **Undo** (removing tint you've added) is an **unlockable** ability, not available from the start.

## Mixing controls — Starting idea (owner, 2026-12-14; expected to change)

Each tint has a **bar/slider** (side or middle of the screen); sliding or clicking it sets how
much of that tint goes in. Helping the player judge amounts is an open problem; see question 10.

## Accuracy and payout — Confirmed (2026-12-14)

- Accuracy (0–100%) sets a **payout multiplier from 0.2x (0%) to 1.5x (100%)**.
- The owner set the endpoints; the in-between table was filled in by Claude and lives in
  `src/shared/Config/GameConfig.luau`:

  | Colour difference (ΔE) | Accuracy | Multiplier |
  |---|---|---|
  | 0 (exact) | 100% | 1.50x |
  | 0.5 | 97.5% | 1.40x |
  | 1 (barely visible) | 95% | 1.30x |
  | 2 | 90% | 1.15x |
  | 4 (noticeable) | 80% | 1.00x |
  | 6 | 70% | 0.80x |
  | 10 | 50% | 0.50x |
  | 15 | 25% | 0.30x |
  | 20+ (clearly different) | 0% | 0.20x |

## Test patch — Clarified (2026-12-14)

For now, the test patch is a **developer tool** for testing mixes before the game is polished.
It isn't a player-facing mechanic yet.

## Sheens — Planned (owner likes the idea; details TBD)

Paint sheens / finishes (in real stores, e.g. flat/matte, eggshell, satin, semi-gloss, gloss).
How they enter gameplay is undecided; see Open questions.

## Future features — Planned (details TBD)

- Colour-matching bonuses.
- Paint shaking and mixing quality.
- Test patches (in the core loop; how detailed the visualization is, TBD).
- Customer patience.
- VIP orders.
- Paint spills and cleanup.
- Painting and upgrading the player's store.
- Different paint finishes.
- A gallery for rare and exceptional paints.
- Production upgrades.
- Maximum customer line capacity.
- Customer frequency upgrades.
- Unlockable paint types and colours.

## Open questions

These need owner decisions before the related work starts.

1. ~~Tint units~~ — **Answered 2026-12-14: whole units.**
2. **Unlock order and method.** Starting tints are answered (Black, Red, Yellow, Blue). Which tints
   unlock later, and how (money? progression?), is undecided. Real systems have roughly 12–16
   colourants (e.g. magenta, violet, phthalo green, orange, red/yellow oxide, raw umber). Note: the
   starter set can't make clean purples, because red + blue gives a muted slate/grey (as with real
   pigments). A magenta or violet tint would be a natural early unlock.
3. **Base paint.** Is the base always white, or are there tinted bases (as in real stores)?
4. ~~Accuracy → reward curve~~ — **Answered 2026-12-14** (see "Accuracy and payout"). Still open:
   the base payout per order, before the multiplier.
5. **What "mixing" does in v1.** Is it just a step that must happen before submitting, or does it
   affect the result (e.g. under-mixing gives streaks/inaccuracy)? "Mixing quality" is listed as a
   future feature, so v1 likely treats it as a required step only.
6. ~~Test patch in v1~~ — **Answered 2026-12-14:** a developer testing tool for now.
7. **Single-player vs shared shops.** Does each player have their own shop/plot on a shared server,
   or is it one shop per server?
8. **Mistakes.** Partly answered 2026-12-14: undo is unlockable. Still open: what a player can do
   before unlocking it (start over with a new can? does that cost anything?), and whether moving a
   slider back down counts as an "undo".
9. **Sheens in gameplay.** Does the customer request a sheen as well as a colour (e.g. "satin, this
   blue")? Is the sheen chosen by picking a base product (as in real stores) or applied separately?
   Are sheens unlockable? Does the wrong sheen fail the order or only reduce the payout?
10. **Helping players judge tint amounts.** Candidate ideas (none approved):
    a. Non-linear slider: fine 1-unit control at low amounts, big range near the top.
    b. Each slider's track shows its own gradient (white → that tint's pure colour), so the player
       sees what the tint does on its own without seeing the mixed result.
    c. −/+ buttons beside each slider for single-unit nudges.
    d. Live preview of the current mix next to the target (easiest, but may make matching trivial).
    e. Unlockable "colour analyser" that gives hints after mixing: "a bit too dark", "needs more
       yellow" (computed from the Lab difference).
    f. Order difficulty ramps up: early customers want pale colours from 1–2 tints, later ones need
       3+ tints and deeper shades.
