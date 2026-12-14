--!strict
--[[
	ColorSpace — pure colour-space conversions (no Instances, no state).

	Conventions:
	  - "sRGB" values are gamma-encoded 0..1 (what Color3 stores and displays).
	  - "linear" values are linear-light 0..1 (physically proportional to reflected light).
	  - XYZ uses the D65 white point with Y in 0..1. Lab is CIELAB (L 0..100) relative to D65.
]]

local ColorSpace = {}

export type Lab = { L: number, a: number, b: number }

-- D65 reference white (Y normalised to 1).
local WHITE_X, WHITE_Y, WHITE_Z = 0.95047, 1.0, 1.08883

local EPSILON = (6 / 29) ^ 3
local KAPPA_DIV = 3 * (6 / 29) ^ 2

-- Decodes one gamma-encoded sRGB channel (0..1) to linear light (0..1).
function ColorSpace.srgbToLinear(c: number): number
	if c <= 0.04045 then
		return c / 12.92
	end
	return ((c + 0.055) / 1.055) ^ 2.4
end

-- Encodes one linear-light channel (0..1) to gamma-encoded sRGB (0..1). Clamps out-of-range input.
function ColorSpace.linearToSrgb(c: number): number
	c = math.clamp(c, 0, 1)
	if c <= 0.0031308 then
		return c * 12.92
	end
	return 1.055 * c ^ (1 / 2.4) - 0.055
end

-- Color3 (sRGB) -> linear r, g, b.
function ColorSpace.color3ToLinear(color: Color3): (number, number, number)
	return ColorSpace.srgbToLinear(color.R), ColorSpace.srgbToLinear(color.G), ColorSpace.srgbToLinear(color.B)
end

-- Linear r, g, b -> Color3 (sRGB).
function ColorSpace.linearToColor3(r: number, g: number, b: number): Color3
	return Color3.new(ColorSpace.linearToSrgb(r), ColorSpace.linearToSrgb(g), ColorSpace.linearToSrgb(b))
end

local function labF(t: number): number
	if t > EPSILON then
		return t ^ (1 / 3)
	end
	return t / KAPPA_DIV + 4 / 29
end

-- Linear sRGB (D65) -> CIELAB.
function ColorSpace.linearToLab(r: number, g: number, b: number): Lab
	local x = 0.4124564 * r + 0.3575761 * g + 0.1804375 * b
	local y = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b
	local z = 0.0193339 * r + 0.1191920 * g + 0.9503041 * b

	local fx, fy, fz = labF(x / WHITE_X), labF(y / WHITE_Y), labF(z / WHITE_Z)
	return {
		L = 116 * fy - 16,
		a = 500 * (fx - fy),
		b = 200 * (fy - fz),
	}
end

-- Color3 (sRGB) -> CIELAB.
function ColorSpace.color3ToLab(color: Color3): Lab
	return ColorSpace.linearToLab(ColorSpace.color3ToLinear(color))
end

return ColorSpace
