--!strict

local Players = game:GetService("Players")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local head = character:WaitForChild("Head")
local speaker = workspace:WaitForChild("Terminal"):WaitForChild("SalaDeEspera"):WaitForChild("Altavoz")

local announcement = Instance.new("AudioTextToSpeech")
announcement.Name = "AnuncioAnden2"
announcement.Text = "Próxima parada: Andén 2"
announcement.VoiceId = "101"
announcement.AutoLocalize = false
announcement.Parent = script

local loaded, status = pcall(function()
	return announcement:LoadAsync()
end)
if not loaded or status ~= Enum.AssetFetchStatus.Success then
	warn("No se pudo cargar el anuncio del Andén 2", status)
	announcement:Destroy()
	return
end
if player.Character ~= character then
	announcement:Destroy()
	return
end

local emitter = Instance.new("AudioEmitter")
emitter.AudioInteractionGroup = "AnuncioAnden2"
emitter:SetDistanceAttenuation({ [0] = 1, [36] = 1, [55] = 0 })
emitter.Parent = speaker

local listener = Instance.new("AudioListener")
listener.AudioInteractionGroup = emitter.AudioInteractionGroup
listener.Parent = head

local output = Instance.new("AudioDeviceOutput")
output.Parent = listener

local function connect(source: Instance, target: Instance)
	local wire = Instance.new("Wire")
	wire.SourceInstance = source
	wire.TargetInstance = target
	wire.Parent = source
end

connect(announcement, emitter)
connect(listener, output)

local function cleanup()
	emitter:Destroy()
	listener:Destroy()
	announcement:Destroy()
end

local removing = player.CharacterRemoving:Connect(function(removingCharacter)
	if removingCharacter == character then
		cleanup()
	end
end)
announcement.Destroying:Once(function()
	removing:Disconnect()
end)
announcement.Ended:Once(cleanup)
announcement:Play()
