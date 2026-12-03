--!strict

-- Seleccion y validacion de objetivos. No mueve al NPC.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

export type Target = {
	player: Player,
	character: Model,
	root: BasePart,
	humanoid: Humanoid,
	distance: number,
}

local EnemyTargeting = {}

function EnemyTargeting.isTargetValid(target: Target): boolean
	return target.player.Parent == Players
		and target.character.Parent ~= nil
		and target.humanoid.Parent ~= nil
		and target.humanoid.Health > 0
		and target.root.Parent ~= nil
end

function EnemyTargeting.findNearest(position: Vector3, maxDistance: number): Target?
	local nearest: Target? = nil

	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character and character.Parent ~= nil then
			local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid?
			local rootInstance = character:FindFirstChild("HumanoidRootPart")

			if
				humanoid
				and humanoid.Health > 0
				and rootInstance
				and rootInstance:IsA("BasePart")
				and character:FindFirstChildOfClass("ForceField") == nil
			then
				local root = rootInstance :: BasePart
				local distance = (root.Position - position).Magnitude

				if distance <= maxDistance and (nearest == nil or distance < nearest.distance) then
					nearest = {
						player = player,
						character = character,
						root = root,
						humanoid = humanoid,
						distance = distance,
					}
				end
			end
		end
	end

	return nearest
end

function EnemyTargeting.hasLineOfSight(
	from: Vector3,
	to: Vector3,
	ignoreModel: Model?,
	ignoreCharacter: Model?
): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	local filter: { Instance } = {}
	if ignoreModel then
		table.insert(filter, ignoreModel)
	end
	if ignoreCharacter then
		table.insert(filter, ignoreCharacter)
	end
	params.FilterDescendantsInstances = filter

	local result = Workspace:Raycast(from, to - from, params)
	return result == nil
end

return EnemyTargeting
