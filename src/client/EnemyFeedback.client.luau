--!strict

-- Feedback visual al recibir dano de un enemigo: parpadeo rojo a pantalla completa.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
if not remotes then
	warn("[EnemyFeedback] No se encontro ReplicatedStorage.Remotes.")
	return
end

local hitRemote = remotes:WaitForChild("EnemyHit", 10) :: RemoteEvent?
if not hitRemote then
	warn("[EnemyFeedback] No se encontro Remotes.EnemyHit.")
	return
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EnemyFeedback"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 100
screenGui.Parent = playerGui

local flash = Instance.new("Frame")
flash.Name = "HitFlash"
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundColor3 = Color3.fromRGB(220, 30, 30)
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.ZIndex = 100
flash.Parent = screenGui

local fadeTween = TweenService:Create(
	flash,
	TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
	{ BackgroundTransparency = 1 }
)

local HIT_TRANSPARENCY = 0.35

local function applyKnockback(direction: Vector3)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid?
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end

	local rootPart = root :: BasePart
	rootPart.AssemblyLinearVelocity = direction * EnemyConfig.KNOCKBACK_SPEED
		+ Vector3.new(0, EnemyConfig.KNOCKBACK_UP, 0)
end

hitRemote.OnClientEvent:Connect(function(direction: Vector3)
	if typeof(direction) ~= "Vector3" then
		return
	end

	fadeTween:Cancel()
	flash.BackgroundTransparency = HIT_TRANSPARENCY
	fadeTween:Play()

	applyKnockback(direction)
end)
