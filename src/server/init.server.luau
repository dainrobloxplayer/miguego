--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enemies = require(script.Enemies)

local terminal = workspace:WaitForChild("Terminal")
local access = terminal:WaitForChild("AccesoAnden2")
local bus = workspace:WaitForChild("Bondi")
local zone = access.ZonaEncuentro :: BasePart
local handle = access.Manija :: BasePart
local gate = access.Porton :: BasePart
local door = bus.Puerta :: BasePart
local step = bus.Escalon :: BasePart
local interior = bus.Luz.Interior :: PointLight
local motor = bus.Luz.Motor :: Sound
local label = access.Rotulo.Face.Text :: TextLabel
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Bajar palanca"
prompt.ObjectText = "Andén 2"
prompt.MaxActivationDistance = 6
prompt.Enabled = false
prompt.Parent = handle

local phase = "Llegada"
local participant: Player? = nil
local function setPhase(nextPhase: string)
	phase = nextPhase
	terminal:SetAttribute("Fase", phase)
end
setPhase(phase)

local function indicate(enabled: boolean)
	prompt.Enabled = enabled
	access.Testigo.Color = if enabled then Color3.fromRGB(113,224,154) else Color3.fromRGB(200,75,72)
	label.Text = if enabled then "Habilitada" else "Bloqueada"
end

local function capture(player: Player)
	if phase ~= "Encuentro" or player ~= participant then return end
	setPhase("Reintento")
	Enemies.stop()
	indicate(false)
	zone:SetAttribute("Activado", false)
	local character = player.Character
	if character then
		character:PivotTo(CFrame.lookAt(Vector3.new(-8,3,-21), Vector3.new(-4,3,-31)))
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	end
	ReplicatedStorage.Remotes.EnemyHit:FireClient(player)
end

prompt.Triggered:Connect(function(player)
	if player ~= participant or phase ~= "Encuentro" or not Enemies.isResting() then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not root or not humanoid or humanoid.Health <= 0 then return end
	if (root.Position - handle.Position).Magnitude > prompt.MaxActivationDistance then return end
	setPhase("AndenSeguro")
	Enemies.stop()
	prompt.Enabled = false
	label.Text = "Abierto"
	access.Brazo.CFrame *= CFrame.Angles(math.rad(45),0,0)
	handle.Position += Vector3.new(0,-1,0)
	gate.CanCollide = false
	TweenService:Create(gate, TweenInfo.new(0.6), {Position = gate.Position + Vector3.new(0,9.5,0)}):Play()
	interior.Enabled = true
	motor:Play()
end)

local function embark(root: BasePart)
	setPhase("Embarque")
	root.Anchored = true
	local closing = TweenService:Create(door,TweenInfo.new(0.8),{Position = door.Position - Vector3.new(5.5,0,0)})
	closing.Completed:Once(function()
		door.CanCollide = true
		setPhase("Terminada")
	end)
	closing:Play()
end

local boardingRay = RaycastParams.new()
boardingRay.RespectCanCollide = true

RunService.Heartbeat:Connect(function()
	if phase == "Encuentro" then
		local resting = Enemies.isResting()
		if prompt.Enabled ~= resting then indicate(resting) end
		return
	end
	if phase == "Embarque" or phase == "Terminada" then return end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = humanoid and humanoid.RootPart
		if not humanoid or humanoid.Health <= 0 or not root then continue end
		if phase == "AndenSeguro" then
			if player ~= participant or not character or humanoid.FloorMaterial == Enum.Material.Air then continue end
			local localPos = step.CFrame:PointToObjectSpace(root.Position)
			if math.abs(localPos.X) >= step.Size.X / 2 or math.abs(localPos.Z) >= step.Size.Z / 2 then continue end
			local groundDistance = humanoid.HipHeight + root.Size.Y / 2 + 2
			boardingRay.FilterDescendantsInstances = { character }
			local ground = workspace:Raycast(root.Position, Vector3.new(0, -groundDistance, 0), boardingRay)
			if ground and ground.Instance == step then
				embark(root)
			end
		else
			local pos = zone.CFrame:PointToObjectSpace(root.Position)
			local half = zone.Size/2
			if math.abs(pos.X) <= half.X and math.abs(pos.Y) <= half.Y and math.abs(pos.Z) <= half.Z then
				participant = player
				setPhase("Encuentro")
				zone:SetAttribute("Activado", true)
				Enemies.start(access.OrigenGusano.CFrame, capture)
				return
			end
		end
	end
end)
