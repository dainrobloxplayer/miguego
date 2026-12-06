# Captura y reintento

**Estado:** Aprobada  
**Responsable de aprobación:** titular del proyecto  
**Referencias:** [roadmap, punto 6](roadmap.md), [Spec 03](03-primer-encuentro-con-el-gusano-del-pucho.md), [spec 05](05-palanca-y-apertura-del-anden-2.md), [producto, preguntas abiertas](../PRODUCT.md#6-preguntas-abiertas) y [arquitectura, captura](decisiones-de-arquitectura/0001-decisiones-iniciales.md#captura-y-reintento).

## Objetivo y alcance

Probar la propuesta de convertir el primer ataque válido en captura y volver a intentar el encuentro desde el portón. El prototipo aplica daño, destello y empujón y permite sobrevivir al golpe.

## Comportamiento

1. La propuesta cuenta el primer ataque válido del gusano durante un encuentro activo como una captura. Un ataque inválido deja avanzar el intento.
2. Al capturar, se invalida el intento anterior y se devuelve al jugador frente al portón cerrado, mirando hacia el objetivo y fuera de la zona de activación. El gusano queda en su origen con resistencia completa y persecución inactiva. La palanca indica «Bloqueada» y cesan las señales del intento anterior.
3. Cruzar deliberadamente la zona inicia otra persecución. Cada intento admite una captura. Un ataque o una interacción pendiente del intento anterior carece de efecto sobre el nuevo.

## Impacto técnico y dependencias

Reutilizar las validaciones de `EnemyCombat` y resolver el resultado desde el servidor. Invalidar callbacks y solicitudes del intento anterior antes de reposicionar al jugador y rearme de la zona. Si se conserva un efecto de captura, dispararlo una vez y limpiar el empujón y cualquier efecto persistente antes de recuperar el control.

## Criterios de aceptación

- **CA-01.** Dado un encuentro activo, cuando el gusano conecta el primer ataque válido, entonces se registra una captura y el jugador reaparece frente al portón cerrado.
- **CA-02.** Dado un reinicio, cuando el jugador permanece en el punto de reintento, entonces la palanca queda bloqueada y el gusano recuperado permanece inactivo.
- **CA-03.** Dado el reintento listo, cuando el jugador cruza la zona, entonces comienza una sola persecución nueva.

## Pruebas y resultados

Play individual, 6 de diciembre de 2026, compilación local de feat/spec-5al8. Una prueba temporal dirigió al personaje y fijó la posición del gusano tras comprobar la captura. La segunda corrida accionó el prompt desde el cliente.

Usar Play individual en Roblox Studio sobre una compilación de Rojo según el [README](../README.md).

| Criterio | Preparación y acción en Studio | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | Probar primero un ataque obstruido y luego dejar que el gusano alcance al jugador. | El ataque obstruido conserva el intento. El válido dispara un solo reinicio. | Parcial. El primer ataque válido reinició el intento en dos partidas. Pendiente el ataque obstruido. |
| CA-02 | Tras la captura, permanecer quieto y observar la fase, la resistencia y las señales. | Portón cerrado, jugador fuera de la zona, resistencia completa y silencio. | Parcial. El personaje volvió a (-8, 3, -21) con la zona desactivada. Pendiente comprobar a pie los testigos y el silencio. |
| CA-03 | Cruzar y volver a cruzar la zona, y comprobar qué pasa con las señales pendientes de la captura. | Se activa una sola persecución nueva y ningún evento previo altera sus estados. | Parcial. Cruzar de nuevo activó al gusano y permitió terminar la partida. Pendiente probar un evento atrasado del intento anterior. |

## Preguntas abiertas

El titular debe confirmar si el primer golpe termina el intento, el punto de reintento y qué señal de captura se conserva. Los criterios describen esa propuesta hasta su aprobación.

## Aprobación

6 de diciembre de 2026. El titular solicitó implementar este alcance en feat/spec-5al8.
