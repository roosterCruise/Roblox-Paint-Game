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

