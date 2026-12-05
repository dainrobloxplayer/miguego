# Señales de cansancio y recuperación

**Estado:** Aprobada  
**Responsable de aprobación:** titular del proyecto  
**Referencias:** [roadmap, punto 4](roadmap.md), [spec 03](03-primer-encuentro-con-el-gusano-del-pucho.md), [PRODUCT.md, § 4](../PRODUCT.md#4-principios-para-decidir), [PRODUCT.md, § 5](../PRODUCT.md#5-imagen-y-sonido) y [decisiones iniciales sobre el descanso](decisiones-de-arquitectura/0001-decisiones-iniciales.md#un-mismo-descanso-para-el-jadeo-la-luz-y-la-palanca).

## Objetivo y alcance

El jugador oye al gusano toser mientras todavía puede elegir por dónde volver al Andén 2. Cuando el gusano agota su resistencia, se detiene a jadear. Al recuperarse, deja de jadear y vuelve a perseguir si conserva un objetivo. Esta entrega cubre las señales del ciclo existente. La habilitación de la palanca corresponde al spec 05 y la calibración de los recorridos al spec 08.

## Comportamiento

1. Durante la llegada, las señales del gusano permanecen inactivas. En el encuentro, al cruzar el umbral de aviso con resistencia todavía disponible, el gusano tose una vez por ciclo de agotamiento. En una persecución continua se oye la tos mientras el gusano sigue avanzando. El sonido viene de la posición del gusano aunque el jugador mire hacia el portón.
2. Al entrar en `Tired`, el gusano se detiene, corta cualquier tos que siga sonando y empieza a jadear. Mantiene el jadeo durante el descanso y lo corta al salir de ese estado, tanto si retoma la persecución como si vuelve a su origen.
3. El siguiente ciclo de agotamiento permite una nueva tos. Perder y recuperar al objetivo antes de un descanso conserva el aviso consumido. Los sonidos se interrumpen si se retira el modelo y una partida nueva empieza en silencio.
4. Con el sonido silenciado, la detención y la reanudación del movimiento permiten reconocer el descanso y la recuperación en una persecución continua. El portón permanece cerrado y la palanca indica «Bloqueada» durante este spec.

## Impacto técnico y dependencias

| Elemento | Cambio propuesto |
|---|---|
| Servidor | Derivar las señales en `EnemyController` a partir de la resistencia real y las transiciones existentes. Evaluar el umbral al consumir resistencia en `Chase` o `Attack`, con un solo aviso para ambos estados y prioridad para el descanso si el consumo llega a cero. Rearmar el aviso al salir de `Tired`. |
| Configuración | Probar un umbral inicial de 24 puntos. Con el consumo actual de 12 puntos por segundo, equivale a unos dos segundos de persecución continua. Conservar el consumo, la recuperación y los umbrales existentes. |
| Cliente y recursos | Reproducir dos clips diferenciables mediante audio 3D ligado al modelo del gusano. Obtener la señal de tos y el estado de descanso del servidor. Versionar la configuración de los clips con Rojo y comprobar que los recursos estén disponibles para la experiencia. Vincular la reproducción y su limpieza al modelo activo. |

## Criterios de aceptación

- **CA-01.** Dado un encuentro activo con espacio para correr, cuando el gusano cruza el umbral de aviso mientras persigue, entonces se oye una tos localizada en él y continúa la persecución.
- **CA-02.** Dada la persecución después del aviso, cuando el gusano agota la resistencia, entonces se detiene y jadea sin superponer la tos.
- **CA-03.** Dado un gusano descansando, cuando alcanza el umbral de recuperación, entonces el jadeo termina y el gusano retoma la persecución si tiene objetivo o vuelve a su origen si lo perdió.
- **CA-04.** Dado un ciclo con aviso emitido, cuando el gusano pierde y recupera al objetivo antes de descansar, entonces no repite la tos en ese ciclo. Tras descansar, puede volver a toser una vez en la siguiente persecución.
- **CA-05.** Dada una partida individual nueva, cuando el jugador se acerca a la palanca sin activar el encuentro, entonces no oye tos ni jadeo. Al cerrar Play durante el descanso y empezar otra partida, las señales del intento anterior se limpian.
- **CA-06.** Dada una persecución continua con el audio silenciado, cuando el gusano descansa y se recupera, entonces el jugador puede reconocer ambas transiciones por el movimiento. La palanca y el portón siguen bloqueados.

## Pruebas y resultados

Compilar según el [README](../README.md) y usar Play individual en Roblox Studio. Registrar la versión y el recorrido. Usar `State` y `Stamina` en Explorer como referencias cuando haga falta. Los resultados corresponden a Play individual sobre una compilación local de `feat/spec-04` con Rojo 7.7.1. Una prueba temporal posicionó al jugador para observar las transiciones y registró la reproducción en el cliente.

| Criterio | Preparación y acción en Studio | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | Activar el encuentro, rodear la boletería y mirar hacia el portón al acercarse al umbral. Medir el tiempo entre la tos y el inicio del descanso. | Se escucha una sola tos desde el gusano en movimiento. Registrar la anticipación en segundos. | Parcial. El cliente cargó y reprodujo la tos en `Chase` unos 2,0 s antes del descanso con persecución continua. Pendiente comprobar localización y alcance auditivo a pie. |
| CA-02 | Seguir en el circuito hasta agotar la resistencia. Observar el modelo y escuchar el cambio de sonido. | Se detiene y empieza a jadear al entrar en `Tired`. La tos ya no se oye. | Parcial. El cliente reprodujo el jadeo al entrar en `Tired`, con el clip cargado y después de terminar la tos. Pendiente comprobar la detención y la diferencia entre los clips al jugar. |
| CA-03 | Completar dos descansos en partidas separadas. Mantener un objetivo válido en una y comprobar que se pierda durante el descanso en la otra. | El jadeo se corta al salir de `Tired`. El movimiento corresponde a `Chase` o `ReturnHome`. | Pasó en la prueba instrumentada. El cliente detuvo el jadeo al salir de `Tired` hacia `Chase` y hacia `ReturnHome`. El descanso duró aproximadamente 3,35–3,40 s. |
| CA-04 | Tras la tos, alejarse hasta observar `ReturnHome` antes de `Tired`. Volver al alcance, continuar hasta el descanso y correr durante el siguiente ciclo. | No se repite la tos antes del primer descanso. El siguiente ciclo vuelve a emitir un solo aviso. | Pasó en la prueba instrumentada. Se perdió y recuperó el objetivo después de la primera tos sin repetirla. Se registró una tos nueva en cada ciclo posterior. |
| CA-05 | Acercarse sin entrar en la zona. Activar el encuentro, cerrar Play mientras jadea y empezar otra partida. | La llegada y el inicio de la segunda partida quedan libres de señales del gusano. | Parcial. Las partidas de prueba empezaron sin modelo enemigo hasta cruzar la zona. Pendiente repetir el escenario manual, deteniendo Play durante el descanso y reiniciando. |
| CA-06 | Silenciar el audio, activar el encuentro y seguir al gusano con la cámara durante un ciclo completo. Revisar la palanca y el portón durante el descanso. | Se distinguen la detención y la reanudación. La palanca indica «Bloqueada» y el portón conserva la colisión. | Pendiente de ejecución a pie con el audio silenciado. |

## Preguntas abiertas

- Studio cargó los dos clips seleccionados del Creator Store. Queda por comprobar su alcance y volumen a pie en los dos pasillos con CA-01 y CA-02. [Tos](https://create.roblox.com/store/asset/604180538/cough-cough) y [jadeo](https://create.roblox.com/store/asset/6814463121/Heavy-Scared-Breathing).
- Tomar los 24 puntos como valor inicial de prueba. El titular del proyecto podrá fijar la anticipación definitiva al comparar la esquina corta y el extremo largo en el spec 08.

## Aprobación

**5 de diciembre de 2026.** El titular del proyecto solicitó implementar el spec 04 en la rama `feat/spec-04`.
