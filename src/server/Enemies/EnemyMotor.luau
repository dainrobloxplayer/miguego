--!strict

-- Seguimiento de rutas: reutiliza una sola Path, detecta bloqueos y atascos.
-- No decide estados ni ataca; solo mueve al Humanoid hacia un objetivo.

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)

local PATH_AGENT_PARAMS = {
	AgentRadius = 2,
	AgentHeight = 5.5,
	AgentCanJump = true,
	AgentCanClimb = false,
	WaypointSpacing = 4,
}

local JUMP_RANGE = 4
local MOVE_REISSUE_INTERVAL = 0.25
local PROGRESS_EPSILON = 0.5
local BLOCKED_REPATH_INTERVAL = 0.5

export type Motor = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	path: Path,
	waypoints: { PathWaypoint },
	waypointIndex: number,
	lastPathTime: number,
	lastGoal: Vector3?,
	lastProgressTime: number,
	lastProgressDistance: number,
	lastJumpTime: number,
	lastMoveTime: number,
	lastMoveWaypoint: number,
	needsRepath: boolean,
	blockedConnection: RBXScriptConnection?,
}

local EnemyMotor = {}

-- Los puntos de la ruta están sobre el piso y la raíz del rig está por encima.
local function horizontalDistance(from: Vector3, to: Vector3): number
	return Vector2.new(to.X - from.X, to.Z - from.Z).Magnitude
end

local function isAlive(self: Motor): boolean
	return self.model.Parent ~= nil
		and self.humanoid.Parent ~= nil
		and self.humanoid.Health > 0
		and self.root.Parent ~= nil
end

function EnemyMotor.new(model: Model): Motor
	local humanoid = model:WaitForChild("Humanoid") :: Humanoid
	local root = model:WaitForChild("HumanoidRootPart") :: BasePart

	local self: Motor = {
		model = model,
		humanoid = humanoid,
		root = root,
		path = PathfindingService:CreatePath(PATH_AGENT_PARAMS),
		waypoints = {},
		waypointIndex = 1,
		lastPathTime = 0,
		lastGoal = nil,
		lastProgressTime = 0,
		lastProgressDistance = math.huge,
		lastJumpTime = 0,
		lastMoveTime = 0,
		lastMoveWaypoint = 0,
		needsRepath = true,
		blockedConnection = nil,
	}

	self.blockedConnection = self.path.Blocked:Connect(function()
		self.needsRepath = true
	end)

	return self
end

function EnemyMotor.setSpeed(self: Motor, speed: number)
	if self.humanoid.WalkSpeed ~= speed then
		self.humanoid.WalkSpeed = speed
	end
end

function EnemyMotor.stop(self: Motor)
	if not isAlive(self) then
		return
	end
	self.humanoid:MoveTo(self.root.Position)
end

function EnemyMotor.reset(self: Motor)
	if not isAlive(self) then
		return
	end

	self.waypoints = {}
	self.waypointIndex = 1
	self.lastGoal = nil
	self.lastPathTime = 0
	self.lastProgressTime = 0
	self.lastProgressDistance = math.huge
	self.needsRepath = true
	self.lastMoveWaypoint = 0
	EnemyMotor.stop(self)
end

function EnemyMotor.destroy(self: Motor)
	if self.blockedConnection then
		self.blockedConnection:Disconnect()
		self.blockedConnection = nil
	end
	self.waypoints = {}
end

local function computePath(self: Motor, goal: Vector3, now: number): boolean
	if not isAlive(self) then
		return false
	end

	local success = pcall(function()
		self.path:ComputeAsync(self.root.Position, goal)
	end)

	self.lastPathTime = now
	self.lastGoal = goal
	self.needsRepath = false
	self.waypointIndex = 1
	self.lastProgressTime = now
	self.lastProgressDistance = math.huge
	self.lastMoveWaypoint = 0

	if not success or self.path.Status ~= Enum.PathStatus.Success then
		self.waypoints = {}
		return false
	end

	self.waypoints = self.path:GetWaypoints()
	if #self.waypoints == 0 then
		return false
	end

	local first = self.waypoints[1]
	self.lastProgressDistance = horizontalDistance(self.root.Position, first.Position)
	return true
end

function EnemyMotor.moveTo(self: Motor, goal: Vector3, now: number): boolean
	if not isAlive(self) then
		return false
	end

	local lastGoal = self.lastGoal
	local goalMoved = lastGoal == nil or (goal - lastGoal).Magnitude >= EnemyConfig.REPATH_DISTANCE
	local shouldRepath = self.lastGoal == nil
		or now - self.lastPathTime >= EnemyConfig.PATH_RECALC_INTERVAL
		or goalMoved
		or (self.needsRepath and now - self.lastPathTime >= BLOCKED_REPATH_INTERVAL)

	if shouldRepath then
		if not computePath(self, goal, now) then
			return false
		end
	elseif #self.waypoints == 0 then
		return false
	end

	if not isAlive(self) then
		return false
	end

	local advanced = false
	while self.waypointIndex < #self.waypoints do
		local current = self.waypoints[self.waypointIndex]
		if horizontalDistance(self.root.Position, current.Position) >= EnemyConfig.WAYPOINT_REACHED_DISTANCE then
			break
		end
		self.waypointIndex += 1
		advanced = true
	end

	if self.waypointIndex > #self.waypoints then
		self.waypointIndex = #self.waypoints
	end

	local waypoint = self.waypoints[self.waypointIndex]
	if not waypoint then
		return false
	end

	local distance = horizontalDistance(self.root.Position, waypoint.Position)

	if advanced then
		self.lastProgressTime = now
		self.lastProgressDistance = distance
	elseif distance < self.lastProgressDistance - PROGRESS_EPSILON then
		self.lastProgressDistance = distance
		self.lastProgressTime = now
	elseif now - self.lastProgressTime >= EnemyConfig.STUCK_TIME then
		self.needsRepath = true
		self.lastProgressTime = now
		self.lastProgressDistance = math.huge
		if self.humanoid.FloorMaterial ~= Enum.Material.Air then
			self.humanoid.Jump = true
		end
		return false
	end

	if waypoint.Action == Enum.PathWaypointAction.Jump and distance < JUMP_RANGE then
		if now - self.lastJumpTime >= EnemyConfig.JUMP_COOLDOWN and self.humanoid.FloorMaterial ~= Enum.Material.Air then
			self.humanoid.Jump = true
			self.lastJumpTime = now
		end
	end

	if self.waypointIndex ~= self.lastMoveWaypoint or now - self.lastMoveTime >= MOVE_REISSUE_INTERVAL then
		self.humanoid:MoveTo(waypoint.Position)
		self.lastMoveWaypoint = self.waypointIndex
		self.lastMoveTime = now
	end

	return true
end

function EnemyMotor.getPathStatus(self: Motor): Enum.PathStatus
	return self.path.Status
end

return EnemyMotor
