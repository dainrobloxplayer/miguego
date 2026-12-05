--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Enemies = require(script.Enemies)

local terminal = Workspace:WaitForChild("Terminal")
local access = terminal:WaitForChild("AccesoAnden2")
local zone = access:WaitForChild("ZonaEncuentro") :: BasePart
local origin = access:WaitForChild("OrigenGusano") :: BasePart
local halfSize = zone.Size / 2

-- La conexión existe únicamente durante la llegada de esta partida individual.
local connection: RBXScriptConnection
connection = RunService.Heartbeat:Connect(function()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if not character then
			continue
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = humanoid and humanoid.RootPart
		if not humanoid or humanoid.Health <= 0 or not root then
			continue
		end

		local position = zone.CFrame:PointToObjectSpace(root.Position)
		if math.abs(position.X) <= halfSize.X
			and math.abs(position.Y) <= halfSize.Y
			and math.abs(position.Z) <= halfSize.Z
		then
			connection:Disconnect()
			zone:SetAttribute("Activado", true)
			Enemies.start(origin.CFrame)
			return
		end
	end
end)
