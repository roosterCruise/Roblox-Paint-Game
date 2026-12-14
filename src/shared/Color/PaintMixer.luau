--!strict
--[[
	PaintMixer — turns a recipe (one can of base + whole units of tints) into a colour,
	using a two-constant Kubelka-Munk model (DECISIONS.md D-007).

	For each band (currently linear R, G, B):
	    K_mix = K_base + Σ units_i · K_i
	    S_mix = S_base + Σ units_i · S_i
	    q     = K_mix / S_mix
	    R     = 1 + q − sqrt(q² + 2q)            -- reflectance of an opaque paint film
	Each pigment's K/S comes from its masstone: K/S = (1 − R)² / (2R).
	The base has S = 1. A tint has S = strength and K = strength · K/S(masstone).

	The same module runs on the client (preview) and the server (authoritative result).
	It validates recipe shape and IDs; whether the player is allowed to use a tint
	(unlocks) is checked by the server systems that call it.
]]

local ColorSpace = require(script.Parent.ColorSpace)
local Pigments = require(script.Parent.Parent.Definitions.Pigments)

export type Recipe = {
	base: string,
	tints: { [string]: number }, -- tintId -> whole units (>= 0)
}

local BANDS = 3
-- Keep reflectance away from 0 and 1 so K/S stays finite and non-zero.
local MIN_REFLECTANCE, MAX_REFLECTANCE = 0.001, 0.999

local PaintMixer = {}

local function ksFromReflectance(r: number): number
	r = math.clamp(r, MIN_REFLECTANCE, MAX_REFLECTANCE)
	return (1 - r) ^ 2 / (2 * r)
end

local function reflectanceFromKs(q: number): number
	return 1 + q - math.sqrt(q * q + 2 * q)
end

local function masstoneKs(color: Color3): { number }
	local r, g, b = ColorSpace.color3ToLinear(color)
	return { ksFromReflectance(r), ksFromReflectance(g), ksFromReflectance(b) }
end

-- Precompute per-unit K and S for every pigment once at load.
type Coefficients = { K: { number }, S: number }

local baseCoefficients: { [string]: Coefficients } = {}
for id, def in Pigments.Bases do
	baseCoefficients[id] = { K = masstoneKs(def.masstone), S = 1 }
end

local tintCoefficients: { [string]: Coefficients } = {}
for id, def in Pigments.Tints do
	local ks = masstoneKs(def.masstone)
	local K = table.create(BANDS, 0)
	for band = 1, BANDS do
		K[band] = ks[band] * def.strength
	end
	tintCoefficients[id] = { K = K, S = def.strength }
end

local function isWholeNonNegative(n: any): boolean
	return type(n) == "number" and n >= 0 and n == math.floor(n) and n < math.huge
end

-- Mixes a recipe and returns linear reflectance per band ({r, g, b}, each 0..1).
-- Errors on an unknown base/tint ID or a tint amount that isn't a whole number >= 0.
function PaintMixer.mixReflectance(recipe: Recipe): { number }
	local base = baseCoefficients[recipe.base]
	if not base then
		error(`PaintMixer: unknown base '{tostring(recipe.base)}'`, 2)
	end
	if type(recipe.tints) ~= "table" then
		error("PaintMixer: recipe.tints must be a table", 2)
	end

	local K = table.clone(base.K)
	local S = base.S

	for tintId, units in recipe.tints do
		local tint = tintCoefficients[tintId]
		if not tint then
			error(`PaintMixer: unknown tint '{tostring(tintId)}'`, 2)
		end
		if not isWholeNonNegative(units) then
			error(`PaintMixer: tint '{tintId}' units must be a whole number >= 0, got {tostring(units)}`, 2)
		end
		for band = 1, BANDS do
			K[band] += units * tint.K[band]
		end
		S += units * tint.S
	end

	local reflectance = table.create(BANDS, 0)
	for band = 1, BANDS do
		reflectance[band] = reflectanceFromKs(K[band] / S)
	end
	return reflectance
end

-- Mixes a recipe and returns the displayable colour (sRGB Color3). Same errors as mixReflectance.
function PaintMixer.mix(recipe: Recipe): Color3
	local r = PaintMixer.mixReflectance(recipe)
	return ColorSpace.linearToColor3(r[1], r[2], r[3])
end

return PaintMixer
