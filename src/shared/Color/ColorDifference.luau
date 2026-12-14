--!strict
--[[
	ColorDifference — perceptual colour difference (CIEDE2000, "deltaE 2000").

	Rough meaning of deltaE: < 1 not noticeable · 1–2 noticeable on close inspection ·
	2–5 noticeable · 5–10 clearly different · > 10 a different colour.

	Turning deltaE into an accuracy % / payout is game design (GAME_DESIGN.md open question 4)
	and will live with the economy config, not here.

	Reference: Sharma, Wu, Dalal (2005), "The CIEDE2000 Color-Difference Formula".
]]

local ColorSpace = require(script.Parent.ColorSpace)

type Lab = ColorSpace.Lab

local ColorDifference = {}

local POW25_7 = 25 ^ 7

local function hueDegrees(b: number, aPrime: number): number
	if b == 0 and aPrime == 0 then
		return 0
	end
	local h = math.deg(math.atan2(b, aPrime))
	return if h < 0 then h + 360 else h
end

-- CIEDE2000 difference between two CIELAB colours (kL = kC = kH = 1). Symmetric, >= 0.
function ColorDifference.deltaE2000(lab1: Lab, lab2: Lab): number
	local L1, a1, b1 = lab1.L, lab1.a, lab1.b
	local L2, a2, b2 = lab2.L, lab2.a, lab2.b

	local C1 = math.sqrt(a1 * a1 + b1 * b1)
	local C2 = math.sqrt(a2 * a2 + b2 * b2)
	local CBar7 = ((C1 + C2) / 2) ^ 7
	local G = 0.5 * (1 - math.sqrt(CBar7 / (CBar7 + POW25_7)))

	local a1p, a2p = (1 + G) * a1, (1 + G) * a2
	local C1p = math.sqrt(a1p * a1p + b1 * b1)
	local C2p = math.sqrt(a2p * a2p + b2 * b2)
	local h1p, h2p = hueDegrees(b1, a1p), hueDegrees(b2, a2p)

	local dLp = L2 - L1
	local dCp = C2p - C1p
	local chromaProduct = C1p * C2p

	local dhp = 0
	if chromaProduct ~= 0 then
		dhp = h2p - h1p
		if dhp > 180 then
			dhp -= 360
		elseif dhp < -180 then
			dhp += 360
		end
	end
	local dHp = 2 * math.sqrt(chromaProduct) * math.sin(math.rad(dhp / 2))

	local LBarP = (L1 + L2) / 2
	local CBarP = (C1p + C2p) / 2

	local hBarP
	if chromaProduct == 0 then
		hBarP = h1p + h2p
	elseif math.abs(h1p - h2p) <= 180 then
		hBarP = (h1p + h2p) / 2
	elseif h1p + h2p < 360 then
		hBarP = (h1p + h2p + 360) / 2
	else
		hBarP = (h1p + h2p - 360) / 2
	end

	local T = 1
		- 0.17 * math.cos(math.rad(hBarP - 30))
		+ 0.24 * math.cos(math.rad(2 * hBarP))
		+ 0.32 * math.cos(math.rad(3 * hBarP + 6))
		- 0.20 * math.cos(math.rad(4 * hBarP - 63))

	local dTheta = 30 * math.exp(-(((hBarP - 275) / 25) ^ 2))
	local CBarP7 = CBarP ^ 7
	local RC = 2 * math.sqrt(CBarP7 / (CBarP7 + POW25_7))
	local LBarMinus50Sq = (LBarP - 50) ^ 2
	local SL = 1 + (0.015 * LBarMinus50Sq) / math.sqrt(20 + LBarMinus50Sq)
	local SC = 1 + 0.045 * CBarP
	local SH = 1 + 0.015 * CBarP * T
	local RT = -math.sin(math.rad(2 * dTheta)) * RC

	local lTerm, cTerm, hTerm = dLp / SL, dCp / SC, dHp / SH
	return math.sqrt(lTerm * lTerm + cTerm * cTerm + hTerm * hTerm + RT * cTerm * hTerm)
end

-- Convenience: CIEDE2000 between two Color3 (sRGB) values.
function ColorDifference.betweenColor3(c1: Color3, c2: Color3): number
	return ColorDifference.deltaE2000(ColorSpace.color3ToLab(c1), ColorSpace.color3ToLab(c2))
end

return ColorDifference
