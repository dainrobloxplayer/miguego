--!strict

-- Destello de captura al volver al punto de reintento.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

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

hitRemote.OnClientEvent:Connect(function()

	fadeTween:Cancel()
	flash.BackgroundTransparency = HIT_TRANSPARENCY
	fadeTween:Play()

end)
