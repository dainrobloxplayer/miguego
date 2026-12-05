--!strict

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)

local function createSound(parent: BasePart, name: string, soundId: string, looped: boolean): Sound
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = soundId
	sound.Looped = looped
	sound.Volume = 0.85
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = 65
	sound.Parent = parent
	return sound
end

local active: { [Instance]: () -> () } = {}

local function removeAudio(model: Instance)
	local cleanup = active[model]
	if cleanup then
		active[model] = nil
		cleanup()
	end
end

local function addAudio(model: Instance)
	if active[model] or not model:IsA("Model") then
		return
	end

	local head = model:WaitForChild("Head", 5)
	if not head or not head:IsA("BasePart") or not model:IsDescendantOf(workspace)
		or not CollectionService:HasTag(model, EnemyConfig.AUDIO_TAG) or active[model]
	then
		return
	end

	local cough = createSound(head, "FatigueCough", EnemyConfig.COUGH_SOUND_ID, false)
	local pant = createSound(head, "RecoveryPant", EnemyConfig.PANT_SOUND_ID, true)

	local function updateRestSound()
		local state = model:GetAttribute("State")
		if state == "Tired" then
			cough:Stop()
			pant:Play()
		else
			pant:Stop()
			if state == "Dead" then
				cough:Stop()
			end
		end
	end

	local stateChanged = model:GetAttributeChangedSignal("State"):Connect(updateRestSound)
	local coughChanged = model:GetAttributeChangedSignal("CoughCount"):Connect(function()
		local state = model:GetAttribute("State")
		if state ~= "Tired" and state ~= "Dead" then
			cough:Play()
		end
	end)

	active[model] = function()
		stateChanged:Disconnect()
		coughChanged:Disconnect()
		cough:Destroy()
		pant:Destroy()
	end
	updateRestSound()
end

CollectionService:GetInstanceAddedSignal(EnemyConfig.AUDIO_TAG):Connect(addAudio)
CollectionService:GetInstanceRemovedSignal(EnemyConfig.AUDIO_TAG):Connect(removeAudio)

for _, model in CollectionService:GetTagged(EnemyConfig.AUDIO_TAG) do
	task.spawn(addAudio, model)
end
