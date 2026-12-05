---
name: roblox-luau
description: Usar al implementar o depurar lógica Luau del enemigo, interacciones con la palanca, reinicios o comunicación entre servidor y cliente.
---

# Lógica del encuentro

1. Identificá la regla observable en la spec y su estado según specs/readme.md. Para un bug, seguí el evento desde su origen hasta el módulo que cambia el estado. Contrastá el comportamiento con la versión aprobada.
2. Revisá el controlador, el motor, la selección de objetivo y el combate en src/server/Enemies antes de agregar otro módulo. Usá tipos estrictos cuando sea viable. Mantené parámetros compartidos en src/shared y efectos locales en src/client.
3. Para una interacción, definí quién solicita, quién decide y quién presenta el resultado. Si cruza la red, el servidor comprueba el tipo de los datos, la identidad del objeto, la distancia, el estado vigente y si ya se consumió la acción. Elegí un evento para notificaciones y justificá cualquier llamada que deba esperar una respuesta.
4. Al reiniciar, desconectá señales y cancelá trabajo diferido del intento anterior. Probá qué ocurre si se repite una solicitud o vence el descanso durante la interacción.
5. Verificá el cambio con el criterio asociado y registrá el resultado real. Para diagnosticar un gusano inmóvil, distinguí si el servidor eligió objetivo, ordenó movimiento o entró en descanso antes de modificar velocidades.
