-- Tests for ReplicatedStorage.Shared.Color.ColorDifference.
-- Contract: CIEDE2000 as published by Sharma, Wu & Dalal (2005), including their test pairs.
return function(t)
	local ColorDifference = require(game:GetService("ReplicatedStorage").Shared.Color.ColorDifference)
	local expect = t.expect

	local function lab(L, a, b)
		return { L = L, a = a, b = b }
	end

	-- Published reference pairs (pair number from the Sharma paper's test data).
	local pairs_ = {
		{ 1, lab(50.0000, 2.6772, -79.7751), lab(50.0000, 0.0000, -82.7485), 2.0425 },
		{ 7, lab(50.0000, 0.0000, 0.0000), lab(50.0000, -1.0000, 2.0000), 2.3669 },
		{ 17, lab(50.0000, 2.5000, 0.0000), lab(73.0000, 25.0000, -18.0000), 27.1492 },
		{ 25, lab(60.2574, -34.0099, 36.2677), lab(60.4626, -34.1751, 39.4387), 1.2644 },
	}

	-- Matches each published reference value to 4 decimal places.
	for _, p in pairs_ do
		t.test(`matches Sharma reference pair {p[1]}`, function()
			expect.near(ColorDifference.deltaE2000(p[2], p[3]), p[4], 1e-4)
		end)
	end

	-- A colour has zero difference from itself.
	t.test("identical colours have deltaE 0", function()
		expect.near(ColorDifference.deltaE2000(lab(42, 10, -5), lab(42, 10, -5)), 0, 1e-9)
	end)

	-- Order of arguments doesn't matter.
	t.test("is symmetric", function()
		local x, y = lab(60.2574, -34.0099, 36.2677), lab(60.4626, -34.1751, 39.4387)
		expect.near(ColorDifference.deltaE2000(x, y), ColorDifference.deltaE2000(y, x), 1e-9)
	end)

	-- The Color3 convenience wrapper agrees: black vs white is a very large difference.
	t.test("betweenColor3 reports black vs white as a large difference", function()
		expect.truthy(ColorDifference.betweenColor3(Color3.new(0, 0, 0), Color3.new(1, 1, 1)) > 90)
	end)
end
