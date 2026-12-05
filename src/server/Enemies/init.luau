--!strict

-- Servicio del enemigo: un unico dueno del ciclo de vida, spawn y respawn.
-- Crea/valida el RemoteEvent y reinicia la IA con proteccion ante errores.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)
local EnemyFactory = require(script.EnemyFactory)
local EnemyController = require(script.EnemyController)

local Enemies = {}

local started = false
local spawning = false
local activeModel: Model? = nil

local function ensureRemote(): RemoteEvent
	local remotesInstance = ReplicatedStorage:FindFirstChild("Remotes")
	if remotesInstance and not remotesInstance:IsA("Folder") then
		remotesInstance:Destroy()
		remotesInstance = nil
	end

	local remotes: Folder
	if remotesInstance then
		remotes = remotesInstance :: Folder
	else
		remotes = Instance.new("Folder")
		remotes.Name = "Remotes"
		remotes.Parent = ReplicatedStorage
	end

	local remoteInstance = remotes:FindFirstChild("EnemyHit")
	if remoteInstance and not remoteInstance:IsA("RemoteEvent") then
		remoteInstance:Destroy()
		remoteInstance = nil
	end

	if not remoteInstance then
		local remote = Instance.new("RemoteEvent")
		remote.Name = "EnemyHit"
		remote.Parent = remotes
		remoteInstance = remote
	end

	return remoteInstance :: RemoteEvent
end

local function trySpawn(origin: CFrame, attempt: number)
	if spawning or activeModel then
		return
	end

	spawning = true

	local remoteOk, remoteOrError = pcall(ensureRemote)
	if not remoteOk then
		spawning = false
		warn("[Enemies] No se pudo preparar el RemoteEvent: " .. tostring(remoteOrError))
		task.delay(math.min(1 + attempt, 5), function()
			trySpawn(origin, attempt + 1)
		end)
		return
	end
	local remote = remoteOrError :: RemoteEvent

	local ok, result = pcall(EnemyFactory.create, Workspace, origin)
	if not ok then
		spawning = false
		warn("[Enemies] No se pudo crear el enemigo: " .. tostring(result))
		task.delay(math.min(1 + attempt, 5), function()
			trySpawn(origin, attempt + 1)
		end)
		return
	end

	local model = result :: Model
	activeModel = model
	model:SetAttribute("State", "Idle")
	model:SetAttribute("Stamina", EnemyConfig.MAX_STAMINA)
	model:SetAttribute("Target", "")

	local humanoid = model:WaitForChild("Humanoid", 5) :: Humanoid?
	if not humanoid then
		warn("[Enemies] El modelo creado no tiene Humanoid.")
		activeModel = nil
		model:Destroy()
		spawning = false
		task.delay(1, function()
			trySpawn(origin, attempt + 1)
		end)
		return
	end

	local handled = false
	local stopController: (() -> ())? = nil

	local function finalize()
		if handled then
			return
		end
		handled = true

		if stopController then
			stopController()
		end
		if activeModel == model then
			activeModel = nil
		end

		task.delay(EnemyConfig.RESPAWN_TIME, function()
			trySpawn(origin, 0)
		end)
	end

	humanoid.Died:Once(function()
		finalize()
		if model.Parent then
			model:Destroy()
		end
	end)

	model.Destroying:Once(finalize)

	local startOk, startResult = pcall(EnemyController.start, model, remote, origin.Position)
	if startOk then
		stopController = startResult :: () -> ()
	else
		warn("[Enemies] No se pudo iniciar la IA: " .. tostring(startResult))
		if humanoid.Health > 0 then
			humanoid.Health = 0
		end
	end

	spawning = false
end

function Enemies.start(origin: CFrame)
	if started then
		return
	end
	started = true
	trySpawn(origin, 0)
end

return Enemies
