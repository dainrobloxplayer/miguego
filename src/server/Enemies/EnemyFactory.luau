--!strict

-- Conserva el rig de movimiento y construye el aspecto del gusano por código.

local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)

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

local function createPart(name: string, size: Vector3, canCollide: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Transparency = 1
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

-- El cuerpo visible se suelda al rig y no interviene en las colisiones.
local function addAppearance(model: Model, torso: BasePart)
	local olive = Color3.fromRGB(120, 134, 73)
	local darkOlive = Color3.fromRGB(79, 91, 48)
	local belly = Color3.fromRGB(188, 181, 120)
	local ivory = Color3.fromRGB(235, 225, 194)
	local black = Color3.fromRGB(34, 30, 23)

	local function detail(name: string, size: Vector3, offset: CFrame, color: Color3, shape: Enum.PartType): Part
		local part = createPart(name, size, false)
		part.Transparency = 0
		part.Color = color
		part.Shape = shape
		part.CanQuery = false
		part.Massless = true
		part.CFrame = torso.CFrame * offset
		part.Parent = model
		weld(part, torso)
		return part
	end

	local function oval(name: string, size: Vector3, position: Vector3, color: Color3)
		return detail(name, size, CFrame.new(position), color, Enum.PartType.Ball)
	end

	local segments = {
		{ offset = Vector3.new(0, -1.9, 1.55), size = Vector3.new(0.75, 0.65, 0.82) },
		{ offset = Vector3.new(0, -1.65, 1.03), size = Vector3.new(1.16, 1.04, 1.05) },
		{ offset = Vector3.new(0, -1.25, 0.46), size = Vector3.new(1.53, 1.33, 1.27) },
		{ offset = Vector3.new(0, -0.68, 0.02), size = Vector3.new(1.76, 1.47, 1.42) },
		{ offset = Vector3.new(0, 0.13, -0.16), size = Vector3.new(1.65, 1.34, 1.35) },
		{ offset = Vector3.new(0, 0.83, -0.22), size = Vector3.new(1.5, 1.26, 1.27) },
	}
	for index, segment in segments do
		oval("Segmento" .. index, segment.size, segment.offset, if index % 2 == 0 then olive else darkOlive)
		if index >= 3 then
			oval("Vientre" .. index, segment.size * Vector3.new(0.72, 0.76, 0.35),
				segment.offset - Vector3.new(0, 0, segment.size.Z * 0.38), belly)
		end
	end

	oval("CabezaGusano", Vector3.new(1.95, 1.55, 1.55), Vector3.new(0, 1.67, -0.26), olive)
	oval("Hocico", Vector3.new(1.35, 0.53, 0.66), Vector3.new(0, 1.31, -0.86), belly)
	oval("Boca", Vector3.new(0.64, 0.085, 0.13), Vector3.new(0.08, 1.33, -1.17), black)

	for _, side in { -1, 1 } do
		oval("Ojo", Vector3.new(0.59, 0.55, 0.33), Vector3.new(side * 0.42, 1.89, -0.89), ivory)
		oval("Pupila", Vector3.new(0.22, 0.3, 0.14), Vector3.new(side * 0.35, 1.86, -1.05), black)
		detail("Ceja", Vector3.new(0.68, 0.18, 0.27),
			CFrame.new(side * 0.43, 2.1, -0.94) * CFrame.Angles(0, 0, side * math.rad(24)),
			darkOlive, Enum.PartType.Ball)
	end

	-- Los cilindros tienen su eje longitudinal en X.
	local mouth = CFrame.new(0.36, 1.31, -1.18) * CFrame.Angles(0, math.rad(34), math.rad(-15))
	detail("Filtro", Vector3.new(0.26, 0.12, 0.12), mouth * CFrame.new(0.1, 0, 0),
		Color3.fromRGB(156, 110, 67), Enum.PartType.Cylinder)
	detail("Pucho", Vector3.new(0.66, 0.12, 0.12), mouth * CFrame.new(0.55, 0, 0),
		ivory, Enum.PartType.Cylinder)
	local ember = detail("Brasa", Vector3.new(0.075, 0.14, 0.14), mouth * CFrame.new(0.9, 0, 0),
		Color3.fromRGB(255, 135, 60), Enum.PartType.Cylinder)
	ember.Material = Enum.Material.Neon

	local smoke = Instance.new("Smoke")
	smoke.Color = Color3.fromRGB(161, 157, 145)
	smoke.Opacity = 0.22
	smoke.RiseVelocity = 2
	smoke.Size = 0.35
	smoke.Parent = ember
end


-- Instancia el gusano con el origen y la orientación de la escena.
function EnemyFactory.create(parent: Instance, origin: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "Enemy"

	local root = createPart("HumanoidRootPart", Vector3.new(2, 2, 1), false)
	root.Transparency = 1
	root.Massless = true
	root.CFrame = origin
	root.Parent = model

	local torso = createPart("Torso", Vector3.new(2, 2, 1), true)
	torso.CFrame = root.CFrame
	torso.Parent = model
	rootJoint(root, torso)

	local head = createPart("Head", Vector3.new(1.2, 1.2, 1.2), false)
	head.CFrame = root.CFrame * CFrame.new(0, 1.6, 0)
	head.Parent = model
	weld(head, torso)

	local leftArm = createPart("Left Arm", Vector3.new(1, 2, 1), false)
	leftArm.CFrame = root.CFrame * CFrame.new(-1.5, 0, 0)
	leftArm.Parent = model
	weld(leftArm, torso)

	local rightArm = createPart("Right Arm", Vector3.new(1, 2, 1), false)
	rightArm.CFrame = root.CFrame * CFrame.new(1.5, 0, 0)
	rightArm.Parent = model
	weld(rightArm, torso)

	local leftLeg = createPart("Left Leg", Vector3.new(1, 2, 1), true)
	leftLeg.CFrame = root.CFrame * CFrame.new(-0.5, -2, 0)
	leftLeg.Parent = model
	weld(leftLeg, torso)

	local rightLeg = createPart("Right Leg", Vector3.new(1, 2, 1), true)
	rightLeg.CFrame = root.CFrame * CFrame.new(0.5, -2, 0)
	rightLeg.Parent = model
	weld(rightLeg, torso)

	addAppearance(model, torso)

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
