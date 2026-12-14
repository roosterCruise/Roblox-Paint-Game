--!strict
--[[
	Pigments — static definitions of base paints and tints (colourants).

	Authoring (see ARCHITECTURE.md §7 and PaintMixer):
	  masstone  The colour of the pure pigment (sRGB Color3). This is what you'd get with "infinite" tint.
	  strength  (tints only) How much one unit of tint contributes, relative to one can of base.
	            Higher = a single unit shifts the colour more. Units are deliberately fine (1 unit is about
            deltaE 1-3 from plain base) so colours can be matched precisely; deep colours need
            thousands of units, so the UI maps slider position to units non-linearly.

	These IDs are the only ones the server will accept. Which tints a player may use
	(unlocks) is decided by server systems, not here.
]]

export type BaseDef = {
	id: string,
	displayName: string,
	masstone: Color3,
}

export type TintDef = {
	id: string,
	displayName: string,
	masstone: Color3,
	strength: number,
	displayOrder: number,
}

local Pigments = {}

Pigments.Bases = {
	White = {
		id = "White",
		displayName = "White Base",
		masstone = Color3.fromRGB(245, 245, 242),
	},
} :: { [string]: BaseDef }

Pigments.Tints = {
	Black = {
		id = "Black",
		displayName = "Black",
		masstone = Color3.fromRGB(20, 20, 22),
		strength = 0.00005,
		displayOrder = 1,
	},
	Red = {
		id = "Red",
		displayName = "Red",
		masstone = Color3.fromRGB(200, 35, 40),
		strength = 0.0001,
		displayOrder = 2,
	},
	Yellow = {
		id = "Yellow",
		displayName = "Yellow",
		masstone = Color3.fromRGB(240, 200, 20),
		strength = 0.0001,
		displayOrder = 3,
	},
	Blue = {
		id = "Blue",
		displayName = "Blue",
		masstone = Color3.fromRGB(15, 55, 150),
		strength = 0.0001,
		displayOrder = 4,
	},
} :: { [string]: TintDef }

-- Tints every new player starts with (GAME_DESIGN.md, confirmed 2026-12-14).
Pigments.StarterTintIds = { "Black", "Red", "Yellow", "Blue" } :: { string }

return Pigments
