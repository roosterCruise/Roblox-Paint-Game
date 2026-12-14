--!strict
--[[
	Scoring — turns a colour difference into accuracy % and a payout multiplier.
	Pure functions; values come from GameConfig.Scoring. The server is authoritative; the client
	may use this only to display results the server sent.
]]

local GameConfig = require(script.Parent.Config.GameConfig)

local Scoring = {}

-- deltaE2000 (>= 0) -> accuracy % in 0..100. Errors on negative, NaN or non-number input.
function Scoring.accuracyFromDeltaE(deltaE: number): number
	if type(deltaE) ~= "number" or deltaE ~= deltaE or deltaE < 0 then
		error(`Scoring: deltaE must be a number >= 0, got {tostring(deltaE)}`, 2)
	end
	return math.clamp(100 - GameConfig.Scoring.AccuracyLossPerDeltaE * deltaE, 0, 100)
end

-- accuracy % -> payout multiplier, interpolating GameConfig.Scoring.AccuracyMultipliers.
-- Out-of-range accuracy is clamped to 0..100. Errors on NaN or non-number input.
function Scoring.multiplierFromAccuracy(accuracy: number): number
	if type(accuracy) ~= "number" or accuracy ~= accuracy then
		error(`Scoring: accuracy must be a number, got {tostring(accuracy)}`, 2)
	end
	local rows = GameConfig.Scoring.AccuracyMultipliers
	accuracy = math.clamp(accuracy, rows[1].accuracy, rows[#rows].accuracy)

	for i = 2, #rows do
		local lo, hi = rows[i - 1], rows[i]
		if accuracy <= hi.accuracy then
			local t = (accuracy - lo.accuracy) / (hi.accuracy - lo.accuracy)
			return lo.multiplier + t * (hi.multiplier - lo.multiplier)
		end
	end
	return rows[#rows].multiplier
end

return Scoring
