--!strict

-- Cerebro del enemigo: maquina de estados + stamina.
-- Estados: Idle -> Chase -> Attack -> Tired -> ReturnHome -> Idle.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyConfig = require(ReplicatedStorage.Shared.EnemyConfig)
local EnemyTargeting = require(script.Parent.EnemyTargeting)
local EnemyMotor = require(script.Parent.EnemyMotor)
local EnemyCombat = require(script.Parent.EnemyCombat)

type State = "Idle" | "Chase" | "Attack" | "Tired" | "ReturnHome" | "Dead"

type Target = EnemyTargeting.Target

local EnemyController = {}

local function flatDirection(from: Vector3, to: Vector3): Vector3
	local direction = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	if direction.Magnitude < 0.01 then
		return Vector3.zero
	end
	return direction.Unit
end

function EnemyController.start(model: Model, onCapture: (Player) -> (), homePosition: Vector3): () -> ()
	local humanoid = model:WaitForChild("Humanoid") :: Humanoid
	local root = model:WaitForChild("HumanoidRootPart") :: BasePart
	local motor = EnemyMotor.new(model)
	local combat = EnemyCombat.new(onCapture)
	EnemyMotor.setSpeed(motor, 0)
	humanoid.AutoRotate = false

	local running = true
	local state: State = "Idle"
	local stamina = EnemyConfig.MAX_STAMINA
	local target: Target? = nil
	local lastStaminaAttribute = -1
	local coughCount = 0
	local coughedThisCycle = false

	model:SetAttribute("State", state)
	model:SetAttribute("Stamina", math.floor(stamina))
	model:SetAttribute("Target", "")
	model:SetAttribute("CoughCount", coughCount)
	CollectionService:AddTag(model, EnemyConfig.AUDIO_TAG)
	lastStaminaAttribute = math.floor(stamina)

	local function setStaminaAttribute()
		local value = math.floor(stamina)
		if value ~= lastStaminaAttribute then
			lastStaminaAttribute = value
			model:SetAttribute("Stamina", value)
		end
	end

	local function dropTarget()
		target = nil
		model:SetAttribute("Target", "")
	end

	local function setState(newState: State)
		if state == newState then
			return
		end
		if state == "Tired" then
			coughedThisCycle = false
		end
		state = newState
		model:SetAttribute("State", newState)

		if newState == "Chase" then
			humanoid.AutoRotate = true
			EnemyMotor.setSpeed(motor, EnemyConfig.WALK_SPEED)
			EnemyMotor.reset(motor)
		elseif newState == "ReturnHome" then
			humanoid.AutoRotate = true
			EnemyMotor.setSpeed(motor, EnemyConfig.RETURN_WALK_SPEED)
			EnemyMotor.reset(motor)
		elseif newState == "Attack" then
			humanoid.AutoRotate = false
			EnemyMotor.setSpeed(motor, 0)
			EnemyMotor.stop(motor)
		elseif newState == "Tired" then
			humanoid.AutoRotate = false
			EnemyMotor.setSpeed(motor, EnemyConfig.TIRED_WALK_SPEED)
			EnemyMotor.stop(motor)
		elseif newState == "Idle" then
			humanoid.AutoRotate = false
			EnemyMotor.setSpeed(motor, 0)
			EnemyMotor.stop(motor)
		elseif newState == "Dead" then
			humanoid.AutoRotate = false
			EnemyMotor.setSpeed(motor, 0)
			EnemyMotor.stop(motor)
		end
	end

	local function consumeStamina(dt: number): boolean
		stamina = math.max(0, stamina - EnemyConfig.CHASE_DRAIN_PER_SECOND * dt)
		setStaminaAttribute()
		if stamina == 0 then
			setState("Tired")
			return false
		end
		if stamina <= EnemyConfig.COUGH_THRESHOLD and not coughedThisCycle then
			coughedThisCycle = true
			coughCount += 1
			model:SetAttribute("CoughCount", coughCount)
		end
		return true
	end

	local function refreshTarget()
		if not target then
			return
		end

		if not EnemyTargeting.isTargetValid(target) then
			dropTarget()
			return
		end

		if target.character:FindFirstChildOfClass("ForceField") then
			dropTarget()
			return
		end

		local distance = (target.root.Position - root.Position).Magnitude
		target.distance = distance

		if distance > EnemyConfig.DEAGGRO_RANGE then
			dropTarget()
			return
		end

		if (root.Position - homePosition).Magnitude > EnemyConfig.LEASH_RANGE then
			dropTarget()
		end
	end

	local function acquireTarget()
		if target then
			return
		end

		if (root.Position - homePosition).Magnitude > EnemyConfig.LEASH_RANGE then
			return
		end

		target = EnemyTargeting.findNearest(root.Position, EnemyConfig.AGGRO_RANGE)
		if target then
			model:SetAttribute("Target", target.player.Name)
		end
	end

	local function faceTarget(targetPosition: Vector3)
		local direction = flatDirection(root.Position, targetPosition)
		if direction.Magnitude < 0.01 then
			return
		end
		local lookAt = root.Position + direction
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(lookAt.X, root.Position.Y, lookAt.Z))
	end

	local function step(now: number, dt: number)
		if not running then
			return
		end

		if not model.Parent or humanoid.Parent == nil or humanoid.Health <= 0 then
			return
		end

		if root.Position.Y < -100 then
			humanoid.Health = 0
			return
		end

		refreshTarget()
		acquireTarget()

		if state == "Tired" then
			stamina = math.min(EnemyConfig.MAX_STAMINA, stamina + EnemyConfig.RECOVER_PER_SECOND * dt)
			setStaminaAttribute()

			if stamina >= EnemyConfig.TIRED_EXIT_THRESHOLD then
				if target then
					setState("Chase")
				else
					setState("ReturnHome")
				end
			else
				EnemyMotor.stop(motor)
			end
			return
		end

		if state == "Idle" then
			stamina = math.min(EnemyConfig.MAX_STAMINA, stamina + EnemyConfig.RECOVER_PER_SECOND * dt)
			setStaminaAttribute()

			if target and stamina >= EnemyConfig.RESUME_THRESHOLD then
				setState("Chase")
			elseif (root.Position - homePosition).Magnitude > 5 then
				setState("ReturnHome")
			else
				EnemyMotor.stop(motor)
			end
			return
		end

		if state == "ReturnHome" then
			stamina = math.min(EnemyConfig.MAX_STAMINA, stamina + EnemyConfig.RECOVER_PER_SECOND * dt)
			setStaminaAttribute()

			if target and stamina >= EnemyConfig.RESUME_THRESHOLD then
				setState("Chase")
			elseif (root.Position - homePosition).Magnitude <= 3 then
				setState("Idle")
				return
			else
				if not EnemyMotor.moveTo(motor, homePosition, now) then
					EnemyMotor.stop(motor)
				end
				return
			end
		end

		if not target then
			if stamina <= 0 then
				setState("Tired")
			else
				setState("ReturnHome")
			end
			return
		end

		local distance = (target.root.Position - root.Position).Magnitude
		target.distance = distance

		local hasLos = EnemyTargeting.hasLineOfSight(
			root.Position + Vector3.new(0, 1.5, 0),
			target.root.Position,
			model,
			target.character
		)

		if state == "Chase" then
			if not consumeStamina(dt) then
				return
			end

			if distance <= EnemyConfig.ATTACK_RANGE and hasLos then
				setState("Attack")
			else
				if not EnemyMotor.moveTo(motor, target.root.Position, now) then
					EnemyMotor.stop(motor)
				end
			end
			return
		end

		if state == "Attack" then
			if not consumeStamina(dt) then
				return
			end

			if distance > EnemyConfig.ATTACK_RANGE + 1 or not hasLos then
				setState("Chase")
				return
			end

			if not running then
				return
			end

			EnemyMotor.stop(motor)
			faceTarget(target.root.Position)
			EnemyCombat.attack(combat, target, root, now)
			return
		end
	end

	task.spawn(function()
		local lastStepTime = os.clock()

		while running do
			task.wait(0.1)

			if not running then
				break
			end

			if not model.Parent or humanoid.Parent == nil or humanoid.Health <= 0 then
				break
			end

			local now = os.clock()
			local dt = now - lastStepTime
			lastStepTime = now

			local ok, err = pcall(function(): string?
				step(now, dt)
				return nil
			end)
			if not ok then
				warn("[EnemyController] Error en la IA: " .. tostring(err))
				if model.Parent then
					EnemyMotor.stop(motor)
				end
				task.wait(1)
				lastStepTime = os.clock()
			end
		end

		EnemyCombat.destroy(combat)
		EnemyMotor.destroy(motor)
	end)

	return function()
		running = false
		if model.Parent then
			model:SetAttribute("State", "Dead")
		end
		EnemyMotor.stop(motor)
	end
end

return EnemyController
