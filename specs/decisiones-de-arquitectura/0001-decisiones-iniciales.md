| Pregunta abierta de PRODUCT.md, sección 6 | Respuesta inicial | Estado | Consecuencia técnica |
|---|---|---|---|
| ¿La sesión termina al revelarse el bondi o al subir y cerrarse las puertas? La segunda opción requiere un breve tramo jugable después de abrir el portón. ¿Ese tramo ya es seguro? | Probar un andén seguro desde que se abre el portón. Subir al primer escalón inicia el cierre de puertas con el que termina la partida. Así, el jugador alcanza el destino por sus propios medios. | Propuesta | Distinguir portón abierto, embarque y partida terminada. Desactivar al gusano antes de habilitar el paso. |
| ¿Alcanzar al jugador cuenta como captura inmediata o puede sobrevivir a un golpe? Si hay captura, ¿se retoma frente al portón como se propuso? | Probar captura al primer ataque válido y reintento frente al portón. El jugador puede corregir la vuelta sin repetir la llegada. | Propuesta | El servidor resuelve una sola captura por intento y restablece al jugador, al gusano y a la palanca. |
| ¿Acercarse a la palanca por primera vez dispara la persecución? La respuesta determina cuánto tiempo hay para reconocer las salidas. | Sí. Cruzar una zona frente a la palanca inicia el encuentro una vez por intento. El jugador puede reconocer el objetivo antes de que lo persigan. | Propuesta | Condicionar la activación de la IA a la entrada del personaje en la zona. Ubicar el punto de reintento fuera de ella. |
| ¿Con cuánta anticipación se percibe el cansancio y desde qué punto del circuito debería alcanzarse la palanca durante el descanso? Estas dos decisiones definen las distancias y la dificultad de la vuelta. | Probar una tos unos dos segundos antes del descanso. Al empezar el jadeo debería alcanzarse la palanca desde la última esquina del pasillo corto. Desde el extremo del pasillo largo debería perderse esa vuelta. | Propuesta | Derivar el aviso y la habilitación del mismo ciclo de resistencia. Medir ambos trayectos en el mapa antes de fijar distancias y tiempos. |

## 0001 · Decisiones iniciales para El último bondi

**Base confirmada.** Las secciones 2 y 3 de `PRODUCT.md` establecen una partida individual, un único encuentro y una palanca habilitada durante el descanso que abre el portón y revela el bondi. La sección 6 deja abiertas las cuatro decisiones de la tabla. Las recomendaciones siguientes describen cómo probarlas.

### Una partida y un único encuentro

**Observado en el repositorio.** `src/server/init.server.luau` arranca el servicio de enemigos. En `src/server/Enemies/init.luau` ese servicio crea el modelo, inicia el controlador y programa su reaparición si muere o se destruye. En `src/server/Enemies/EnemyTargeting.luau`, la adquisición inicial depende de que haya un personaje válido dentro del radio. El mapa de `default.project.json` contiene una base, una caja y el punto de aparición. Todavía hay que colocar los puntos de entrada, reintento y embarque.

**Propuesta.** Un único módulo de partida en el servidor conserva la fase del recorrido. Durante la llegada mantiene inactiva la persecución. Cuando el personaje cruza la zona de la palanca, cambia a encuentro activo y habilita el controlador del gusano. Volver a cruzar la zona durante la corrida carece de efecto. El controlador conserva la responsabilidad de elegir rutas, perseguir y descansar.

Si el jugador acciona la palanca, el servidor comprueba que esté a su alcance, que el encuentro siga activo y que el gusano siga descansando. Al aceptar la acción, pasa al andén seguro, detiene el encuentro e inhibe cualquier reaparición programada antes de abrir el portón. El primer escalón solo admite el embarque en esa fase. El servidor registra la subida una vez, inicia el cierre de puertas y da por terminada la partida al completarlo.

Un recorrido individual permite mantener un solo estado de portón y embarque en memoria. Se acepta perder el avance al abandonar la sesión. La propuesta termina en la puerta del bondi y requiere que ese breve tramo sea transitable.

### Captura y reintento

**Observado en el repositorio.** `src/server/Enemies/EnemyCombat.luau` valida alcance, orientación, línea de visión y tiempo entre ataques. Un golpe aplica daño y emite `EnemyHit`. En `src/client/EnemyFeedback.client.luau` eso produce un destello y un empujón. La supervivencia a golpes es un comportamiento del prototipo.

**Propuesta.** Reutilizar las comprobaciones de ataque para comunicar una captura al módulo de partida. El primer ataque válido durante el encuentro inicia el reinicio. El servidor invalida las interacciones del intento anterior, coloca al gusano en su origen con resistencia completa, deja el portón cerrado y el indicador bloqueado, y devuelve al jugador al punto de reintento. La siguiente entrada en la zona inicia otra persecución.

Reiniciar el encuentro entero es viable con un solo participante y permite comparar dos recorridos consecutivos. La contrapartida es que un único error termina el intento. La ubicación de reintento debe permitir orientarse y dar un paso deliberado hacia la palanca.

### Un mismo descanso para el jadeo, la luz y la palanca

**Observado en el repositorio.** `src/server/Enemies/EnemyController.luau` publica los atributos `State` y `Stamina` y detiene el movimiento al entrar en `Tired`. Con los valores de `src/shared/EnemyConfig.luau`, una primera persecución continua agota 100 puntos a 12 por segundo en unos 8,3 segundos. El descanso recupera 40 puntos a 12 por segundo, unos 3,3 segundos. Si el gusano retoma la corrida enseguida, parte con 40 puntos. La segunda vuelta puede ser bastante más corta.

**Propuesta.** En el servidor, emitir el aviso de tos una vez por ciclo al cruzar los 24 puntos restantes durante la persecución. A la tasa actual eso deja unos dos segundos para doblar. La entrada y salida de `Tired` delimitan la oportunidad para la palanca mientras el encuentro esté activo. Si el gusano se recupera primero, el indicador vuelve a bloqueado y la partida continúa. El cliente presenta la tos, el jadeo y los testigos a partir de las señales del servidor. Los módulos compartidos contienen tipos y parámetros de ajuste. Esta distribución sigue `AGENTS.md` y el montaje de servidor, cliente y compartidos de `default.project.json`.

**Prueba propuesta en Studio.** Recorrer ambos pasillos a la velocidad real del jugador. Al comenzar el jadeo, medir cuánto lleva llegar desde cada marca **y accionar** la palanca. Desde la esquina corta debe sobrar margen para interactuar. Desde el extremo largo, la luz debe volver a bloqueado antes de llegar. Repetir después de perder la primera oportunidad y comprobar también una captura, un reintento y una subida completa. Con un solo jugador se pueden ajustar ambos trayectos al mismo ritmo. La duración definitiva del aviso, del descanso y las distancias quedan pendientes de esa prueba.
