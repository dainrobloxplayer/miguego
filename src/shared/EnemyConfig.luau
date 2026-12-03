--!strict

-- Configuracion compartida del enemigo.
-- Solo contiene datos: no debe incluir logica de servidor.

export type EnemyConfig = {
	DAMAGE: number,
	DAMAGE_COOLDOWN: number,
	HEALTH: number,

	WALK_SPEED: number,
	TIRED_WALK_SPEED: number,
	RETURN_WALK_SPEED: number,

	ATTACK_RANGE: number,
	AGGRO_RANGE: number,
	DEAGGRO_RANGE: number,
	LEASH_RANGE: number,

	PATH_RECALC_INTERVAL: number,
	REPATH_DISTANCE: number,
	WAYPOINT_REACHED_DISTANCE: number,
	STUCK_TIME: number,
	JUMP_COOLDOWN: number,

	RESPAWN_TIME: number,
	SPAWN_POSITION: Vector3,
	HOME_POSITION: Vector3,

	MAX_STAMINA: number,
	CHASE_DRAIN_PER_SECOND: number,
	RECOVER_PER_SECOND: number,
	TIRED_EXIT_THRESHOLD: number,
	RESUME_THRESHOLD: number,

	KNOCKBACK_SPEED: number,
	KNOCKBACK_UP: number,
}

local EnemyConfig: EnemyConfig = {
	DAMAGE = 10,
	DAMAGE_COOLDOWN = 1,
	HEALTH = 100,

	WALK_SPEED = 15,
	TIRED_WALK_SPEED = 0,
	RETURN_WALK_SPEED = 10,

	ATTACK_RANGE = 4,
	AGGRO_RANGE = 60,
	DEAGGRO_RANGE = 75,
	LEASH_RANGE = 100,

	PATH_RECALC_INTERVAL = 1,
	REPATH_DISTANCE = 8,
	WAYPOINT_REACHED_DISTANCE = 2.5,
	STUCK_TIME = 1.5,
	JUMP_COOLDOWN = 1,

	RESPAWN_TIME = 5,
	SPAWN_POSITION = Vector3.new(20, 3, 0),
	HOME_POSITION = Vector3.new(20, 3, 0),

	MAX_STAMINA = 100,
	CHASE_DRAIN_PER_SECOND = 12,
	RECOVER_PER_SECOND = 12,
	TIRED_EXIT_THRESHOLD = 40,
	RESUME_THRESHOLD = 20,

	KNOCKBACK_SPEED = 20,
	KNOCKBACK_UP = 6,
}

return EnemyConfig
