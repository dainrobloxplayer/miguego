# Primer encuentro con el gusano del pucho

**Estado:** Aprobada  
**Responsable de aprobación:** titular del proyecto  
**Referencias:** [roadmap, punto 3](roadmap.md), [spec 02](02-llegada-a-la-terminal-en-primera-persona.md), [PRODUCT.md, §§ 2–6](../PRODUCT.md#2-recorrido-de-una-partida) y [decisiones iniciales sobre el encuentro](decisiones-de-arquitectura/0001-decisiones-iniciales.md#una-partida-y-un-único-encuentro).

## Objetivo y alcance

El jugador puede reconocer la palanca y los caminos de vuelta al llegar al Andén 2. Al dar un paso hacia la palanca y entrar en la zona frente a ella, empieza la persecución del gusano del pucho. Esta entrega cubre la primera activación, el aspecto del gusano y su integración con la persecución, el descanso y el golpe del prototipo. Los specs 04 a 08 cubren las señales de cansancio, el uso de la palanca, la captura y el reintento, el embarque y el ajuste de dificultad.

## Comportamiento

1. En una partida individual nueva, el jugador puede atravesar cualquiera de los pasillos, leer «Bloqueada» en la palanca e identificar el camino de vuelta desde fuera de la zona. Durante ese recorrido el gusano permanece inactivo y el jugador conserva su salud. [Spec 02, comportamiento](02-llegada-a-la-terminal-en-primera-persona.md#comportamiento)
2. La primera entrada del personaje vivo en la zona inicia la persecución. El gusano sale desde un punto transitable del lado de la terminal, se dirige hacia el jugador y le deja una salida hacia la sala. Volver a cruzar la zona durante la persecución o el descanso no crea otro gusano ni restablece la resistencia. Una nueva partida de Play permite repetir la primera activación. [Decisiones iniciales, «Una partida y un único encuentro»](decisiones-de-arquitectura/0001-decisiones-iniciales.md#una-partida-y-un-único-encuentro)
3. En movimiento y en reposo se reconocen el cuerpo segmentado verde oliva, el vientre claro, la parte delantera erguida, los ojos bajo el ceño y el pucho ladeado con brasa y humo. La brasa se distingue desde primera persona en la penumbra del pasillo. [PRODUCT.md, § 5](../PRODUCT.md#5-imagen-y-sonido)
4. El gusano puede perseguir por ambos pasos de la boletería, se detiene al agotar su resistencia y reanuda la persecución al recuperarse si el jugador sigue a su alcance de detección. Un golpe válido conserva el daño, el destello y el empujón del prototipo. Durante toda la prueba, la palanca permanece bloqueada y el portón cerrado. [Spec 01](01-limpieza-de-proyecto.md) y [decisiones iniciales sobre captura](decisiones-de-arquitectura/0001-decisiones-iniciales.md#captura-y-reintento)

## Impacto técnico y dependencias

| Elemento | Cambio propuesto |
|---|---|
| Escena | Versionar la zona invisible y sin colisión y el punto de origen orientado del gusano en la escena que monta Rojo. Validar en Studio el punto desde donde se reconoce el objetivo y el cruce deliberado desde ambos pasillos. |
| Estado del encuentro | El servidor pasa de llegada a encuentro activo una vez por intento al comprobar que el centro del personaje vivo de la partida entra en el volumen. Consumir la activación antes de iniciar el servicio enemigo para que las entradas repetidas no dupliquen el controlador. La selección por proximidad de `EnemyTargeting` queda dentro de la fase activa. |
| Modelo y navegación | Adaptar `EnemyFactory` y conservar los contratos de `EnemyController`, `EnemyMotor` y `EnemyCombat`. Separar los elementos visibles y el humo del volumen físico del agente. Versionar los recursos del gusano para reconstruirlo con Rojo. Comprobar orientación, colisiones y giros al rodear la boletería. |
| Ciclo de vida y cliente | `Enemies` conserva un solo modelo y controlador activos. Sus recuperaciones internas deben quedar limitadas al intento vigente. El cliente recibe el modelo replicado y sigue mostrando el efecto de `EnemyHit`. La activación se determina en el servidor a partir de la posición del personaje. |

## Criterios de aceptación

- **CA-01.** Dada una partida nueva, cuando el jugador llega por cualquiera de los dos pasillos sin entrar en la zona, entonces puede leer el rótulo de la palanca y reconocer el regreso sin persecución ni golpes.
- **CA-02.** Dado un personaje vivo fuera de la zona con el encuentro inactivo, cuando entra por primera vez, entonces empieza una persecución con un solo gusano y queda una salida transitable hacia la sala.
- **CA-03.** Dado un encuentro activo, cuando el jugador sale y vuelve a entrar en la zona durante la corrida o el descanso, entonces sigue el mismo encuentro y la resistencia continúa su ciclo. Una partida nueva vuelve a permitir una única activación.
- **CA-04.** Dado el encuentro activo, cuando el jugador observa al gusano desde primera persona al avanzar y al detenerse, entonces distingue los segmentos, la parte delantera erguida, la expresión y el pucho con brasa y humo.
- **CA-05.** Dado el encuentro activo, cuando el jugador guía al gusano por cada pasillo y se mantiene en el circuito hasta agotar su resistencia, entonces el gusano puede seguirlo por ambos trayectos, se detiene y retoma la persecución tras recuperarse.
- **CA-06.** Dado el encuentro activo, cuando el gusano acierta un golpe válido, entonces el jugador pierde salud, ve el destello y recibe el empujón. El portón sigue cerrado y la palanca indica «Bloqueada», incluso durante el descanso.

## Pruebas y resultados

Compilar con Rojo 7.7.1 según el [README](../README.md), abrir el lugar generado en Studio y usar Play individual. Hacer una partida nueva por escenario y registrar la versión, el recorrido y lo observado. Los resultados de abajo corresponden a dos partidas de Play en Studio, con una compilación local de la rama `feat/spec-03` e instrumentación temporal en el lugar de prueba. El script posicionó al personaje en puntos de control para aislar las transiciones.

| Criterio | Preparación y acción en Studio | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | En dos partidas nuevas, acercarse al Andén 2 por un pasillo distinto cada vez. Usar el volumen de la zona como referencia en Studio y detenerse antes de entrar. Mirar la palanca y volver a la sala. | Rótulo y regreso reconocibles. Sin persecución y salud inicial intacta. | Parcial. En los puntos de control frente a ambos pasillos el encuentro siguió inactivo y la salud se mantuvo en 100. Pendiente comprobar el recorrido y la lectura del rótulo a pie. |
| CA-02 | Desde el punto de observación, entrar caminando en la zona y regresar hacia la sala. Repetir desde el otro pasillo en una partida nueva. Observar el servidor en Explorer. | Un solo modelo activo persigue al personaje. Hay una salida transitable hacia la sala. | Parcial. La primera entrada activó el encuentro y apareció un solo gusano en persecución. Pendiente repetir entrando a pie desde cada lado y comprobar las dos salidas. |
| CA-03 | Cruzar el borde de la zona varias veces, durante la corrida y después de que el gusano se detenga. Registrar la identidad del modelo y sus atributos `State` y `Stamina`. Detener Play, volver a iniciar y cruzar de nuevo. | Una activación por partida. Los cruces repetidos mantienen el modelo y la progresión de la resistencia. | Pasó. Los cruces durante la corrida y el descanso conservaron el modelo y la progresión de la resistencia. Al reiniciar Play, la primera entrada volvió a activar el encuentro. |
| CA-04 | Con la iluminación de la escena y la cámara en primera persona, observar al gusano al salir y durante el descanso. Registrar una captura en cada estado. | Se distinguen la silueta erguida, los segmentos, el vientre claro, el ceño, la brasa y el humo. | Parcial. Studio confirmó los segmentos y la brasa con humo. Pendiente evaluar la lectura del diseño a distancia en primera persona, durante la corrida y el descanso. |
| CA-05 | En partidas separadas, elegir cada uno de los pasos para guiar al gusano. Mantenerse dentro del circuito durante un ciclo de resistencia. | El gusano pasa las esquinas sin trabarse, se detiene al agotarse y vuelve a moverse al recuperarse. | Parcial. En Studio, el gusano se desplazó hacia el personaje, se detuvo al agotarse y retomó la persecución. Pendiente guiarlo por el circuito completo de ambos pasillos. |
| CA-06 | Provocar un ataque frontal a alcance válido con salud completa. Observar el golpe y comprobar el estado del cierre y el rótulo al llegar el siguiente descanso. | Baja la salud, se ven el destello y el desplazamiento, y el acceso sigue bloqueado. | Parcial. En Studio, un golpe redujo la salud. El portón conservó su colisión y el rótulo siguió indicando «Bloqueada». Pendiente observar destello y empujón desde el cliente. |

## Preguntas abiertas

- La implementación usa una zona de 6 × 6 × 5 studs frente a la palanca y un origen hacia el lado este del vestíbulo. Queda pendiente evaluar esas posiciones a pie con CA-01 y CA-02.
- La captura y el reintento dentro de una sesión siguen pendientes del spec 06. Para las pruebas de esta entrega, volver a iniciar Play empieza un intento nuevo.

## Aprobación

**5 de diciembre de 2026.** El titular del proyecto solicitó implementar el spec 03 en la rama `feat/spec-03`.

