--!strict

-- Configuracion compartida del enemigo.
-- Solo contiene datos: no debe incluir logica de servidor.

export type EnemyConfig = {
	DAMAGE: number,
	DAMAGE_COOLDOWN: number,
	HEALTH: number,
	WALK_SPEED: number,
	ATTACK_RANGE: number,
	AGGRO_RANGE: number,
	PATH_RECALC_INTERVAL: number,
	RESPAWN_TIME: number,
	SPAWN_POSITION: Vector3,
	KNOCKBACK_SPEED: number,
	KNOCKBACK_UP: number,
}

local EnemyConfig: EnemyConfig = {
	DAMAGE = 10,
	DAMAGE_COOLDOWN = 1,
	HEALTH = 100,
	WALK_SPEED = 15,
	ATTACK_RANGE = 4,
	AGGRO_RANGE = 60,
	PATH_RECALC_INTERVAL = 0.5,
	RESPAWN_TIME = 5,
	SPAWN_POSITION = Vector3.new(20, 3, 0),
	KNOCKBACK_SPEED = 20,
	KNOCKBACK_UP = 6,
}

return EnemyConfig
