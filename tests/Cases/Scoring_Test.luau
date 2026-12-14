-- Tests for ReplicatedStorage.Shared.Scoring.
-- Contract (owner, 2026-12-14): 100% accuracy pays 1.5x, 0% pays 0.2x; a perfect colour match
-- (deltaE 0) is 100%; accuracy and multiplier never get worse as the match gets better.
return function(t)
	local Shared = game:GetService("ReplicatedStorage").Shared
	local Scoring = require(Shared.Scoring)
	local GameConfig = require(Shared.Config.GameConfig)
	local expect = t.expect

	-- A perfect match is 100% accurate.
	t.test("deltaE 0 is 100% accuracy", function()
		expect.equal(Scoring.accuracyFromDeltaE(0), 100)
	end)

	-- A very different colour bottoms out at 0%, never negative.
	t.test("large deltaE clamps to 0% accuracy", function()
		expect.equal(Scoring.accuracyFromDeltaE(1000), 0)
	end)

	-- Accuracy never increases as the colour gets further away.
	t.test("accuracy is non-increasing in deltaE", function()
		local previous = Scoring.accuracyFromDeltaE(0)
		for i = 1, 300 do
			local a = Scoring.accuracyFromDeltaE(i / 10)
			expect.truthy(a <= previous)
			previous = a
		end
	end)

	-- Invalid deltaE is rejected.
	t.test("rejects negative, NaN and non-number deltaE", function()
		expect.throws(function()
			Scoring.accuracyFromDeltaE(-1)
		end)
		expect.throws(function()
			Scoring.accuracyFromDeltaE(0 / 0)
		end)
		expect.throws(function()
			Scoring.accuracyFromDeltaE("1" :: any)
		end)
	end)

	-- Owner-specified endpoints.
	t.test("100% accuracy pays 1.5x", function()
		expect.near(Scoring.multiplierFromAccuracy(100), 1.5, 1e-9)
	end)

	t.test("0% accuracy pays 0.2x", function()
		expect.near(Scoring.multiplierFromAccuracy(0), 0.2, 1e-9)
	end)

	-- Out-of-range accuracy is clamped to the endpoints.
	t.test("clamps accuracy outside 0..100", function()
		expect.near(Scoring.multiplierFromAccuracy(150), 1.5, 1e-9)
		expect.near(Scoring.multiplierFromAccuracy(-10), 0.2, 1e-9)
	end)

	-- Every configured row is hit exactly.
	t.test("returns each configured row's multiplier", function()
		for _, row in GameConfig.Scoring.AccuracyMultipliers do
			expect.near(Scoring.multiplierFromAccuracy(row.accuracy), row.multiplier, 1e-9)
		end
	end)

	-- A better match never pays less.
	t.test("multiplier is non-decreasing in accuracy", function()
		local previous = Scoring.multiplierFromAccuracy(0)
		for a = 1, 100 do
			local m = Scoring.multiplierFromAccuracy(a)
			expect.truthy(m >= previous)
			previous = m
		end
	end)

	t.test("rejects NaN and non-number accuracy", function()
		expect.throws(function()
			Scoring.multiplierFromAccuracy(0 / 0)
		end)
		expect.throws(function()
			Scoring.multiplierFromAccuracy(nil :: any)
		end)
	end)
end
