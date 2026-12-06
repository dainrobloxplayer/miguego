# Embarque y cierre de la partida

**Estado:** Aprobada  
**Responsable de aprobación:** titular del proyecto  
**Referencias:** [roadmap, punto 7](roadmap.md), [Spec 05](05-palanca-y-apertura-del-anden-2.md), [producto, recorrido](../PRODUCT.md#2-recorrido-de-una-partida) y [arquitectura, partida](decisiones-de-arquitectura/0001-decisiones-iniciales.md#una-partida-y-un-único-encuentro).

## Objetivo y alcance

Probar el cierre propuesto con un tramo seguro entre el portón y el bondi. El jugador termina la partida al subir y completarse el cierre de puertas.

## Comportamiento

1. La apertura aceptada cierra el encuentro antes de liberar el paso. Se detienen la persecución y las señales del gusano y se cancelan ataques y reapariciones pendientes.
2. Con el portón abierto, el jugador puede cruzar el andén y llegar a la puerta delantera abierta del bondi. El motor y la luz interior orientan hacia el escalón. Esperar en el andén conserva la partida abierta.
3. Pisar el primer escalón inicia el cierre una sola vez. Al completarse el cierre, la partida queda terminada. Volver a tocar el escalón conserva el cierre vigente o el estado final.

## Impacto técnico y dependencias

Distinguir en servidor el acceso seguro, el embarque y la partida terminada. Desactivar el servicio del gusano antes de liberar la colisión del portón. Validar que el personaje de la partida entre en el volumen del escalón durante la fase segura. Versionar con Rojo el andén transitable, el escalón, las puertas y sus señales.

## Criterios de aceptación

- **CA-01.** Dado un descanso aprovechado, cuando el portón libera el paso, entonces el andén es transitable y la amenaza ya cesó.
- **CA-02.** Dado el acceso abierto, cuando el jugador recorre el andén sin pisar el escalón, entonces la partida sigue abierta.
- **CA-03.** Dado el acceso seguro, cuando el jugador pisa el primer escalón, entonces las puertas se cierran una vez y la partida termina al completarse el cierre.

## Pruebas y resultados

Play individual, 6 de diciembre de 2026, compilación local de feat/spec-5al8. Una prueba temporal dirigió al personaje y fijó la posición del gusano tras comprobar la captura. La segunda corrida accionó el prompt desde el cliente.

Usar Play individual en Roblox Studio sobre una compilación de Rojo según el [README](../README.md).

| Criterio | Preparación y acción en Studio | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | Abrir, esperar más de un ciclo de recuperación y atravesar el portón. | El jugador cruza sin ataques, jadeos ni reaparición del gusano. | Parcial. El personaje atravesó el portón y terminó sin gusano activo. Pendiente esperar en el andén durante un ciclo completo. |
| CA-02 | Caminar hasta la puerta y detenerse antes de subir. | Se distingue la puerta abierta y el escalón accesible. El cierre queda pendiente. | Parcial. Pudo aproximarse y pisar el escalón. Pendiente detenerse para evaluar la señal sonora y la luz. |
| CA-03 | Pisar el escalón y repetir el contacto durante el cierre si la escena lo permite. | Se registra una sola secuencia y un único final. | Parcial. Al pisar el escalón, ambas corridas alcanzaron Terminada tras el cierre. Pendiente repetir el contacto durante la animación. |

## Preguntas abiertas

El titular debe confirmar que el andén sea seguro al abrirse el portón y que el primer escalón inicie el cierre. Los criterios usan esa propuesta.

## Aprobación

6 de diciembre de 2026. El titular solicitó implementar este alcance en feat/spec-5al8.
