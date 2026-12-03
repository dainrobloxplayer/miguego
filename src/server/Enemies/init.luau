--!strict

-- Gestiona la aparicion del enemigo y su reaparicion al morir.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)
local EnemyFactory = require(script.EnemyFactory)
local EnemyController = require(script.EnemyController)

local started = false

local function spawnEnemy()
	local model = EnemyFactory.create(Workspace, EnemyConfig.SPAWN_POSITION)
	local humanoid = model:WaitForChild("Humanoid") :: Humanoid
	local stopController = EnemyController.start(model)

	humanoid.Died:Once(function()
		stopController()
		model:Destroy()
		task.delay(EnemyConfig.RESPAWN_TIME, spawnEnemy)
	end)
end

local function start()
	if started then
		return
	end

	started = true
	spawnEnemy()
end

return {
	start = start,
}
