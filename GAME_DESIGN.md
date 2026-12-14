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
2. **Starting palette.** Which tints ship in the first version? (Suggested starting point, which
   needs approval: white base + ~4–5 tints, e.g. black, red, yellow, blue, maybe green/oxide.)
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
