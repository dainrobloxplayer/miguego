--!strict

-- La llegada deja el encuentro inactivo. El spec 03 lo iniciará desde su zona de activación.
local ENCOUNTER_ENABLED = false

if ENCOUNTER_ENABLED then
	local Enemies = require(script.Enemies)
	Enemies.start()
end
