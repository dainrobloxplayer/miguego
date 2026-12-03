--!strict

-- IA del enemigo: elige al jugador mas cercano, lo persigue con PathfindingService
-- y le aplica dano por proximidad con un cooldown.

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)

local EnemyController = {}

local PATH_AGENT_PARAMS = {
	AgentRadius = 2,
	AgentHeight = 5,
	AgentCanJump = true,
	AgentCanClimb = false,
	WaypointSpacing = 4,
}

type Target = {
	player: Player,
	character: Model,
	root: BasePart,
	humanoid: Humanoid,
	distance: number,
}

type Waypoint = {
	position: Vector3,
	action: Enum.PathWaypointAction,
}

local JUMP_RANGE = 4

local function computeWaypoints(startPosition: Vector3, endPosition: Vector3): { Waypoint }
	local path = PathfindingService:CreatePath(PATH_AGENT_PARAMS)
	local success = pcall(function()
		path:ComputeAsync(startPosition, endPosition)
	end)

	if not success or path.Status ~= Enum.PathStatus.Success then
		return {}
	end

	local waypoints: { Waypoint } = {}
	for _, waypoint in path:GetWaypoints() do
		table.insert(waypoints, {
			position = waypoint.Position,
			action = waypoint.Action,
		})
	end
	return waypoints
end

local function findNearestTarget(position: Vector3): Target?
	local nearest: Target? = nil

	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid?
			local targetRoot = character:FindFirstChild("HumanoidRootPart")
			if humanoid and targetRoot and targetRoot:IsA("BasePart") and humanoid.Health > 0 then
				local distance = (targetRoot.Position - position).Magnitude
				if distance <= EnemyConfig.AGGRO_RANGE and (nearest == nil or distance < nearest.distance) then
					nearest = {
						player = player,
						character = character,
						root = targetRoot,
						humanoid = humanoid,
						distance = distance,
					}
				end
			end
		end
	end

	return nearest
end

local function applyHit(target: Target, attackerRoot: BasePart, hitRemote: RemoteEvent, now: number, lastAttack: number): number
	if now - lastAttack < EnemyConfig.DAMAGE_COOLDOWN then
		return lastAttack
	end

	local offset = target.root.Position - attackerRoot.Position
	if offset.Magnitude > EnemyConfig.ATTACK_RANGE then
		return lastAttack
	end

	if target.character:FindFirstChildOfClass("ForceField") then
		return lastAttack
	end

	lastAttack = now
	target.humanoid:TakeDamage(EnemyConfig.DAMAGE)

	local direction = Vector3.new(offset.X, 0, offset.Z)
	if direction.Magnitude < 0.01 then
		direction = attackerRoot.CFrame.LookVector
	end

	-- El empuje se aplica en el cliente: el personaje del jugador es de su propiedad de red.
	hitRemote:FireClient(target.player, direction.Unit)

	return lastAttack
end

-- Arranca la IA del enemigo. Devuelve una funcion para detenerla.
function EnemyController.start(model: Model): () -> ()
	local humanoid = model:WaitForChild("Humanoid") :: Humanoid
	local root = model:WaitForChild("HumanoidRootPart") :: BasePart
	local hitRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("EnemyHit") :: RemoteEvent

	local running = true
	local lastAttack = -math.huge
	local lastTargetCharacter: Model? = nil
	local lastPathTime = 0
	local waypoints: { Waypoint } = {}
	local waypointIndex = 1

	task.spawn(function()
		while running do
			if not model.Parent or humanoid.Health <= 0 then
				break
			end

			-- Si se cae fuera del mapa, muere para que el spawner lo recree.
			if root.Position.Y < -100 and humanoid.Health > 0 then
				humanoid.Health = 0
				break
			end

			local now = os.clock()
			local target = findNearestTarget(root.Position)

			if target then
				if target.character ~= lastTargetCharacter or now - lastPathTime >= EnemyConfig.PATH_RECALC_INTERVAL then
					lastTargetCharacter = target.character
					lastPathTime = now
					waypoints = computeWaypoints(root.Position, target.root.Position)
					waypointIndex = 1
				end

				while waypointIndex < #waypoints and (waypoints[waypointIndex].position - root.Position).Magnitude < 3 do
					waypointIndex += 1
				end

				if #waypoints > 0 then
					local waypoint = waypoints[waypointIndex]
					if
						waypoint.action == Enum.PathWaypointAction.Jump
						and (waypoint.position - root.Position).Magnitude < JUMP_RANGE
					then
						humanoid.Jump = true
					end
					humanoid:MoveTo(waypoint.position)
				else
					-- Sin ruta valida: ir directo al objetivo.
					humanoid:MoveTo(target.root.Position)
				end

				lastAttack = applyHit(target, root, hitRemote, now, lastAttack)
			else
				lastTargetCharacter = nil
				waypoints = {}
				humanoid:MoveTo(root.Position)
			end

			task.wait(0.1)
		end
	end)

	return function()
		running = false
	end
end

return EnemyController
