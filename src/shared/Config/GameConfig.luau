--!strict
--[[
	GameConfig — central tunable values. Change numbers here, not in gameplay code.
	Shared so the client can display the same values the server uses (the server still decides).
]]

local GameConfig = {}

GameConfig.Mixing = {
	-- Upper limit of units of a single tint in one can. The server rejects anything above this.
	MaxUnitsPerTint = 3000,
}

GameConfig.Scoring = {
	-- Accuracy % = 100 − AccuracyLossPerDeltaE × deltaE2000, clamped to 0..100.
	-- At 5: deltaE 1 (barely visible) = 95%, deltaE 4 (noticeable) = 80%, deltaE 20 (clearly
	-- different) = 0%.
	AccuracyLossPerDeltaE = 5,

	-- Payout multiplier by accuracy %. Linear interpolation between rows; rows ascend.
	-- Owner set the endpoints (0% → 0.2x, 100% → 1.5x); the middle rows are tunable.
	-- Steeper at the top so precise matching is clearly rewarded.
	AccuracyMultipliers = {
		{ accuracy = 0, multiplier = 0.2 },
		{ accuracy = 25, multiplier = 0.3 },
		{ accuracy = 50, multiplier = 0.5 },
		{ accuracy = 70, multiplier = 0.8 },
		{ accuracy = 80, multiplier = 1.0 },
		{ accuracy = 90, multiplier = 1.15 },
		{ accuracy = 95, multiplier = 1.3 },
		{ accuracy = 100, multiplier = 1.5 },
	},
}

return GameConfig
