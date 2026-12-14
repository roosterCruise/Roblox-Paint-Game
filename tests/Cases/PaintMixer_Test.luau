-- Tests for ReplicatedStorage.Shared.Color.PaintMixer.
-- Contract: recipe (base + whole tint units) -> colour that behaves like physical tinting,
-- and invalid recipes are rejected with an error.
return function(t)
	local Shared = game:GetService("ReplicatedStorage").Shared
	local PaintMixer = require(Shared.Color.PaintMixer)
	local ColorSpace = require(Shared.Color.ColorSpace)
	local Pigments = require(Shared.Definitions.Pigments)
	local expect = t.expect

	local function recipe(tints)
		return { base = "White", tints = tints or {} }
	end

	local function lightness(color)
		return ColorSpace.color3ToLab(color).L
	end

	-- With no tints the result is the base's own colour.
	t.test("untinted base returns the base masstone", function()
		local c = PaintMixer.mix(recipe())
		local m = Pigments.Bases.White.masstone
		expect.near(c.R, m.R, 1e-4)
		expect.near(c.G, m.G, 1e-4)
		expect.near(c.B, m.B, 1e-4)
	end)

	-- Zero units of a tint are the same as not adding it.
	t.test("zero units has no effect", function()
		local a, b = PaintMixer.mix(recipe()), PaintMixer.mix(recipe({ Black = 0 }))
		expect.near(a.R, b.R, 1e-9)
		expect.near(a.G, b.G, 1e-9)
		expect.near(a.B, b.B, 1e-9)
	end)

	-- Each extra unit of black makes the paint darker.
	t.test("more black is monotonically darker", function()
		local previous = lightness(PaintMixer.mix(recipe()))
		for units = 1, 20 do
			local L = lightness(PaintMixer.mix(recipe({ Black = units })))
			expect.truthy(L < previous)
			previous = L
		end
	end)

	-- Fine control (owner requirement): one unit of any tint is a small change, at most a
	-- noticeable nudge (0 < deltaE < 5), never a big jump.
	t.test("a single unit of each tint is a small change", function()
		local ColorDifference = require(Shared.Color.ColorDifference)
		local plain = PaintMixer.mix(recipe())
		for id in Pigments.Tints do
			local dE = ColorDifference.betweenColor3(plain, PaintMixer.mix(recipe({ [id] = 1 })))
			expect.truthy(dE > 0 and dE < 5)
		end
	end)

	-- Physical paint behaviour: yellow + blue make green (not grey as with RGB averaging).
	t.test("yellow + blue makes green", function()
		local c = PaintMixer.mix(recipe({ Yellow = 500, Blue = 500 }))
		expect.truthy(c.G > c.R and c.G > c.B)
	end)

	-- Red + yellow make orange: red channel highest, blue lowest.
	t.test("red + yellow makes orange", function()
		local c = PaintMixer.mix(recipe({ Red = 1000, Yellow = 1000 }))
		expect.truthy(c.R > c.G and c.G > c.B)
	end)

	-- With an overwhelming amount of tint the result approaches the tint's masstone.
	t.test("huge tint amount approaches the masstone", function()
		local c = PaintMixer.mix(recipe({ Red = 1e9 }))
		local m = Pigments.Tints.Red.masstone
		expect.near(c.R, m.R, 0.01)
		expect.near(c.G, m.G, 0.01)
		expect.near(c.B, m.B, 0.01)
	end)

	-- Output is always a displayable colour.
	t.test("output channels stay within 0..1", function()
		local c = PaintMixer.mix(recipe({ Black = 500, Red = 3, Yellow = 999, Blue = 1 }))
		for _, v in { c.R, c.G, c.B } do
			expect.truthy(v >= 0 and v <= 1)
		end
	end)

	-- Invalid recipes are rejected.
	t.test("rejects an unknown tint", function()
		expect.throws(function()
			PaintMixer.mix(recipe({ Purple = 1 }))
		end)
	end)

	t.test("rejects an unknown base", function()
		expect.throws(function()
			PaintMixer.mix({ base = "Glitter", tints = {} })
		end)
	end)

	t.test("rejects negative units", function()
		expect.throws(function()
			PaintMixer.mix(recipe({ Red = -1 }))
		end)
	end)

	t.test("rejects fractional units", function()
		expect.throws(function()
			PaintMixer.mix(recipe({ Red = 1.5 }))
		end)
	end)

	t.test("rejects NaN and infinite units", function()
		expect.throws(function()
			PaintMixer.mix(recipe({ Red = 0 / 0 }))
		end)
		expect.throws(function()
			PaintMixer.mix(recipe({ Red = math.huge }))
		end)
	end)

	t.test("rejects non-number units", function()
		expect.throws(function()
			PaintMixer.mix(recipe({ Red = "3" }))
		end)
	end)
end
