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

1. **Tint units.** Are tints added in discrete units (e.g. "shots"/drops, as real tinting machines
   do) or a continuous amount? (Technical recommendation: discrete units. See DECISIONS.md D-008.)
2. **Starting palette and unlock order.** Which tints does a new player start with, and which are
   unlocked later? Real tinting systems use roughly 12–16 colourants (e.g. black, white, red oxide,
   yellow oxide, organic yellow, organic red, magenta, phthalo blue, phthalo green, violet,
   orange, raw umber). Which subset, and how they're unlocked (money? progression?), is undecided.
3. **Base paint.** Is the base always white, or are there tinted bases (as in real stores)?
4. **Accuracy → reward curve.** The thresholds and the payout shape (see ARCHITECTURE.md
   "Colour accuracy and rewards").
5. **What "mixing" does in v1.** Is it just a step that must happen before submitting, or does it
   affect the result (e.g. under-mixing gives streaks/inaccuracy)? "Mixing quality" is listed as a
   future feature, so v1 likely treats it as a required step only.
6. **Test patch in v1.** Is it a free preview of the true colour, or something with a cost/delay?
7. **Single-player vs shared shops.** Does each player have their own shop/plot on a shared server,
   or is it one shop per server?
8. **Mistakes.** Can a player undo a tint addition, or must they start over or dispose of the paint?
9. **Sheens in gameplay.** Does the customer request a sheen as well as a colour (e.g. "satin, this
   blue")? Is the sheen chosen by picking a base product (as in real stores) or applied separately?
   Are sheens unlockable? Does the wrong sheen fail the order or only reduce the payout?
