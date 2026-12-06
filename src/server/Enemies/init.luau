--!strict

local Workspace = game:GetService("Workspace")
local Config = require(game:GetService("ReplicatedStorage").Shared.EnemyConfig)
local Factory = require(script.EnemyFactory)
local Controller = require(script.EnemyController)

local Enemies = {}
local generation = 0
local active: Model? = nil
local stopController: (() -> ())? = nil

function Enemies.stop()
	generation += 1
	if stopController then
		stopController()
		stopController = nil
	end
	local model = active
	active = nil
	if model then model:Destroy() end
end

function Enemies.isResting(): boolean
	local model = active
	return model ~= nil and model.Parent ~= nil and model:GetAttribute("State") == "Tired"
end

function Enemies.start(origin: CFrame, onCapture: (Player) -> ())
	Enemies.stop()
	local attempt = generation
	local function spawnEnemy()
		if attempt ~= generation then return end
		local model = Factory.create(Workspace, origin)
		active = model
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		assert(humanoid)
		stopController = Controller.start(model, function(player)
			if generation == attempt and active == model then onCapture(player) end
		end, origin.Position)
		humanoid.Died:Once(function() model:Destroy() end)
		model.Destroying:Once(function()
			if generation ~= attempt or active ~= model then return end
			active = nil
			if stopController then stopController() end
			stopController = nil
			task.delay(Config.RESPAWN_TIME, spawnEnemy)
		end)
	end
	spawnEnemy()
end

return Enemies
