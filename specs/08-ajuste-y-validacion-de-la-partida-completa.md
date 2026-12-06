# Ajuste y validación de la partida completa

**Estado:** Aprobada  
**Responsable de aprobación:** titular del proyecto  
**Referencias:** [roadmap, punto 8](roadmap.md), [Specs 04](04-senales-de-cansancio-y-recuperacion.md), [05](05-palanca-y-apertura-del-anden-2.md), [06](06-captura-y-reintento.md) y [07](07-embarque-y-cierre-de-la-partida.md), [producto, principios](../PRODUCT.md#4-principios-para-decidir) y [arquitectura, descanso](decisiones-de-arquitectura/0001-decisiones-iniciales.md#un-mismo-descanso-para-el-jadeo-la-luz-y-la-palanca).

## Objetivo y alcance

Calibrar en Studio cuándo se oye la tos y cuánto dura la oportunidad, y validar el recorrido individual desde la sala de espera hasta el cierre acordado.

## Comportamiento

1. Fijar dos marcas reproducibles en el mapa, en la última esquina del pasillo corto de regreso al portón y en el extremo del pasillo largo. En la misma versión y a velocidad normal, iniciar el regreso al oír el jadeo desde cada marca en intentos comparables.
2. Desde la esquina corta debe alcanzarse y accionarse la palanca con margen antes de que termine el descanso. Desde el extremo largo, el indicador debe bloquearse antes de que el jugador pueda accionarla. La tos se oye durante la persecución y permite elegir el camino antes del jadeo.
3. Tras perder una oportunidad, continuar en la misma partida y abrir en el siguiente descanso alcanzable. En una prueba separada, verificar la respuesta acordada a la captura. Completar también una partida desde la sala de espera hasta el cierre.

## Impacto técnico y dependencias

Usar `EnemyConfig` y las transiciones existentes como fuente de ajuste. Empezar con la referencia del spec 04, unos 2 s entre tos y jadeo y unos 3,3 s de descanso. Ajustar una variable por ronda. Registrar compilación, recorrido, marca al iniciar el jadeo, tiempos de tos, jadeo, recuperación y llegada a alcance, momento de interacción si se acepta y resultado. Comparar primeras ventanas entre sí y medir la siguiente por separado, porque la resistencia inicial puede variar.

## Criterios de aceptación

- **CA-01.** Dada la marca corta al comenzar el jadeo, cuando el jugador vuelve y acciona, entonces abre el portón antes de la recuperación.
- **CA-02.** Dada la marca larga al comenzar el jadeo, cuando el jugador vuelve, entonces pierde esa oportunidad y puede aprovechar una posterior.
- **CA-03.** Dado un encuentro activo, cuando ocurre una captura, entonces se observa el comportamiento aprobado en el spec 06.
- **CA-04.** Dada una partida desde la sala de espera, cuando el jugador sigue la señalización, supera el encuentro y embarca, entonces alcanza el cierre aprobado.

## Pruebas y resultados

Play individual, 6 de diciembre de 2026, compilación local de feat/spec-5al8. Una prueba temporal dirigió al personaje y fijó la posición del gusano tras comprobar la captura. La segunda corrida accionó el prompt desde el cliente.

Marcas de referencia en coordenadas X/Z de la terminal (studs): esquina corta (-18, -14), extremo largo (23, 27). Usar la velocidad normal de 16 studs/s. La configuración a probar recupera 40 puntos a 14 puntos/s, con una ventana nominal de 2,86 s. El aviso conserva los 24 puntos de anticipación.

Usar Play individual en Roblox Studio sobre una compilación de Rojo según el [README](../README.md).

| Criterio | Preparación y acción en Studio | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | Jugar a velocidad normal desde la última esquina corta al iniciar el jadeo. Repetir en una partida nueva. | En ambas corridas se registra apertura y tiempo restante positivo. | Pasó en dos corridas dirigidas. La palanca abrió a 1,12 s y 1,37 s desde la marca corta. |
| CA-02 | Volver desde el extremo largo. Seguir el circuito y probar la vuelta corta en el descanso siguiente. | La primera vuelta llega tarde y una posterior abre el portón en la misma partida. | Pasó en la corrida instrumentada. La vuelta larga llegó a 3,78 s y fue rechazada. La siguiente vuelta corta abrió el portón en la misma partida. |
| CA-03 | Ejecutar la prueba de captura y repetir la activación según el alcance aprobado. | El resultado y el estado posterior coinciden con el spec 06. | Pasó en dos corridas. La captura devolvió al personaje frente al portón con la zona desactivada y se inició otra persecución. |
| CA-04 | Jugar el recorrido completo con audio y repetir la lectura del descanso con el audio silenciado. | La tos permite anticipar la vuelta con audio, los testigos y la detención permiten leer la ventana en silencio y el recorrido completo termina según el spec 07. | Parcial. Dos corridas instrumentadas alcanzaron Terminada. Pendiente jugar la llegada y evaluar la tos y la lectura sin audio en primera persona. |

## Preguntas abiertas

El titular fija los valores finales tras comparar las corridas y aprueba el margen de la ruta corta. La validación integral depende de las decisiones de los specs 06 y 07.

## Aprobación

6 de diciembre de 2026. El titular solicitó implementar este alcance en feat/spec-5al8.
