--!strict

-- Combate cuerpo a cuerpo: rango, linea de vision, orientacion y cooldown por jugador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)
local EnemyTargeting = require(script.Parent.EnemyTargeting)

type Target = EnemyTargeting.Target

export type Combat = {
	remote: RemoteEvent,
	lastAttackByPlayer: { [Player]: number },
	connection: RBXScriptConnection?,
}

local EnemyCombat = {}

function EnemyCombat.new(remote: RemoteEvent): Combat
	local self: Combat = {
		remote = remote,
		lastAttackByPlayer = {},
		connection = nil,
	}

	self.connection = Players.PlayerRemoving:Connect(function(player)
		self.lastAttackByPlayer[player] = nil
	end)

	return self
end

function EnemyCombat.canAttack(self: Combat, target: Target, attackerRoot: BasePart, now: number): boolean
	if not EnemyTargeting.isTargetValid(target) then
		return false
	end

	if target.character:FindFirstChildOfClass("ForceField") then
		return false
	end

	local offset = target.root.Position - attackerRoot.Position
	if offset.Magnitude > EnemyConfig.ATTACK_RANGE then
		return false
	end

	local flatOffset = Vector3.new(offset.X, 0, offset.Z)
	if flatOffset.Magnitude > 0.01 then
		local look = attackerRoot.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude > 0.01 and flatLook.Unit:Dot(flatOffset.Unit) < 0 then
			return false
		end
	end

	local last = self.lastAttackByPlayer[target.player]
	if last ~= nil and now - last < EnemyConfig.DAMAGE_COOLDOWN then
		return false
	end

	local from = attackerRoot.Position + Vector3.new(0, 1.5, 0)
	local parent = attackerRoot.Parent
	local ignoreModel = if parent and parent:IsA("Model") then parent else nil
	if not EnemyTargeting.hasLineOfSight(from, target.root.Position, ignoreModel, target.character) then
		return false
	end

	return true
end

function EnemyCombat.attack(self: Combat, target: Target, attackerRoot: BasePart, now: number): boolean
	if not EnemyCombat.canAttack(self, target, attackerRoot, now) then
		return false
	end

	self.lastAttackByPlayer[target.player] = now
	target.humanoid:TakeDamage(EnemyConfig.DAMAGE)

	local offset = target.root.Position - attackerRoot.Position
	local direction = Vector3.new(offset.X, 0, offset.Z)
	if direction.Magnitude < 0.01 then
		direction = attackerRoot.CFrame.LookVector
	end

	if target.player.Parent == Players then
		self.remote:FireClient(target.player, direction.Unit)
	end

	return true
end

function EnemyCombat.destroy(self: Combat)
	if self.connection then
		self.connection:Disconnect()
		self.connection = nil
	end
	table.clear(self.lastAttackByPlayer)
end

return EnemyCombat
