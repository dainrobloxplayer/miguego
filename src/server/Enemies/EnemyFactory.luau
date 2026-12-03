--!strict

-- Construye el rig R6 del enemigo por codigo, sin depender de modelos externos.

local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)

local BODY_COLOR = Color3.fromRGB(122, 28, 28)
local LIMB_COLOR = Color3.fromRGB(84, 18, 18)
local EYE_COLOR = Color3.fromRGB(255, 64, 64)
local COLLISION_GROUP = "Enemies"

local EnemyFactory = {}

local function ensureCollisionGroup()
	pcall(function()
		PhysicsService:RegisterCollisionGroup(COLLISION_GROUP)
	end)
	pcall(function()
		PhysicsService:CollisionGroupSetCollidable(COLLISION_GROUP, COLLISION_GROUP, false)
	end)
end

ensureCollisionGroup()

local function createPart(name: string, size: Vector3, color: Color3, canCollide: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = false
	part.CanCollide = canCollide
	part.CanTouch = canCollide
	part.Massless = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	pcall(function()
		part.CollisionGroup = COLLISION_GROUP
	end)
	return part
end

local function weld(part0: BasePart, part1: BasePart)
	local constraint = Instance.new("WeldConstraint")
	constraint.Part0 = part0
	constraint.Part1 = part1
	constraint.Parent = part0
end

-- R6 estandar: el Humanoid espera un Motor6D RootJoint entre root y torso.
local function rootJoint(part0: BasePart, part1: BasePart)
	local joint = Instance.new("Motor6D")
	joint.Name = "RootJoint"
	joint.Part0 = part0
	joint.Part1 = part1
	joint.Parent = part0
end

-- Crea un enemigo en `position` (centro del HumanoidRootPart) y lo parenta a `parent`.
function EnemyFactory.create(parent: Instance, position: Vector3): Model
	local model = Instance.new("Model")
	model.Name = "Enemy"

	local root = createPart("HumanoidRootPart", Vector3.new(2, 2, 1), BODY_COLOR, false)
	root.Transparency = 1
	root.Massless = true
	root.CFrame = CFrame.new(position)
	root.Parent = model

	local torso = createPart("Torso", Vector3.new(2, 2, 1), BODY_COLOR, true)
	torso.CFrame = root.CFrame
	torso.Parent = model
	rootJoint(root, torso)

	local head = createPart("Head", Vector3.new(1.2, 1.2, 1.2), BODY_COLOR, false)
	head.CFrame = root.CFrame * CFrame.new(0, 1.6, 0)
	head.Parent = model
	weld(head, torso)

	local leftArm = createPart("Left Arm", Vector3.new(1, 2, 1), LIMB_COLOR, false)
	leftArm.CFrame = root.CFrame * CFrame.new(-1.5, 0, 0)
	leftArm.Parent = model
	weld(leftArm, torso)

	local rightArm = createPart("Right Arm", Vector3.new(1, 2, 1), LIMB_COLOR, false)
	rightArm.CFrame = root.CFrame * CFrame.new(1.5, 0, 0)
	rightArm.Parent = model
	weld(rightArm, torso)

	local leftLeg = createPart("Left Leg", Vector3.new(1, 2, 1), LIMB_COLOR, true)
	leftLeg.CFrame = root.CFrame * CFrame.new(-0.5, -2, 0)
	leftLeg.Parent = model
	weld(leftLeg, torso)

	local rightLeg = createPart("Right Leg", Vector3.new(1, 2, 1), LIMB_COLOR, true)
	rightLeg.CFrame = root.CFrame * CFrame.new(0.5, -2, 0)
	rightLeg.Parent = model
	weld(rightLeg, torso)

	for _, side in { -1, 1 } do
		local eye = createPart("Eye", Vector3.new(0.2, 0.2, 0.1), EYE_COLOR, false)
		eye.Material = Enum.Material.Neon
		eye.CanTouch = false
		eye.CFrame = head.CFrame * CFrame.new(side * 0.28, 0.15, -0.61)
		eye.Parent = model
		weld(eye, head)
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = EnemyConfig.HEALTH
	humanoid.Health = EnemyConfig.HEALTH
	humanoid.WalkSpeed = EnemyConfig.WALK_SPEED
	humanoid.JumpPower = 55
	humanoid.AutoRotate = true
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = model

	model.PrimaryPart = root
	model.Parent = parent

	for _, child in model:GetChildren() do
		if child:IsA("BasePart") then
			pcall(function()
				child:SetNetworkOwner(nil)
			end)
		end
	end

	return model
end

return EnemyFactory
