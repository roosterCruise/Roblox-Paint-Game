-- Tests for ReplicatedStorage.Shared.Color.ColorSpace.
-- Contract: standard sRGB transfer functions and sRGB(D65) -> CIELAB.
return function(t)
	local ColorSpace = require(game:GetService("ReplicatedStorage").Shared.Color.ColorSpace)
	local expect = t.expect

	-- Mid-grey sRGB 0.5 decodes to the standard linear value ~0.21404.
	t.test("decodes sRGB 0.5 to linear 0.21404", function()
		expect.near(ColorSpace.srgbToLinear(0.5), 0.21404, 1e-4)
	end)

	-- Encoding then decoding returns the original value across the range.
	t.test("sRGB <-> linear round trip", function()
		for i = 0, 20 do
			local v = i / 20
			expect.near(ColorSpace.srgbToLinear(ColorSpace.linearToSrgb(v)), v, 1e-9)
		end
	end)

	-- Out-of-range linear input is clamped to the displayable range.
	t.test("linearToSrgb clamps out-of-range input", function()
		expect.equal(ColorSpace.linearToSrgb(-0.5), 0)
		expect.near(ColorSpace.linearToSrgb(1.5), 1, 1e-9)
	end)

	-- White is L=100, a=b=0 under D65.
	t.test("white maps to Lab (100, 0, 0)", function()
		local lab = ColorSpace.color3ToLab(Color3.new(1, 1, 1))
		expect.near(lab.L, 100, 0.01)
		expect.near(lab.a, 0, 0.01)
		expect.near(lab.b, 0, 0.01)
	end)

	-- Black is L=0, a=b=0.
	t.test("black maps to Lab (0, 0, 0)", function()
		local lab = ColorSpace.color3ToLab(Color3.new(0, 0, 0))
		expect.near(lab.L, 0, 1e-9)
		expect.near(lab.a, 0, 1e-9)
		expect.near(lab.b, 0, 1e-9)
	end)

	-- Pure sRGB red has the well-known Lab value ~(53.24, 80.09, 67.20).
	t.test("pure red maps to Lab (53.24, 80.09, 67.20)", function()
		local lab = ColorSpace.color3ToLab(Color3.new(1, 0, 0))
		expect.near(lab.L, 53.24, 0.05)
		expect.near(lab.a, 80.09, 0.05)
		expect.near(lab.b, 67.20, 0.05)
	end)
end
