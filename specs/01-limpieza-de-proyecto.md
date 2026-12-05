# Limpieza inicial del proyecto

**Estado:** Aprobada\
**Responsable de aprobación:** titular del proyecto\
**Referencias:** [PRODUCT.md, §§ 2, 3 y 6](../PRODUCT.md), [reglas de desarrollo](../AGENTS.md), [decisiones iniciales sobre el encuentro y la captura](decisiones-de-arquitectura/0001-decisiones-iniciales.md).

## Objetivo y alcance

Dejar una base reproducible para empezar a construir la terminal. Al abrir una compilación nueva, el jugador debe aparecer sobre un piso transitable y poder probar el ciclo de persecución y descanso. La entrega cubre los ejemplos de código, la escena de prueba declarada en Rojo y las instrucciones de arranque. El mapa definitivo, el aspecto del gusano y la resolución de la captura quedan para sus propias specs.

## Comportamiento

Al iniciar una partida individual, el jugador aparece en el punto provisional y puede recorrer el piso despejado. Al acercarse al enemigo, activa la persecución. Si mantiene la distancia suficiente para evitar el golpe, puede observar cómo el enemigo se detiene al agotarse y vuelve a perseguirlo cuando recupera resistencia. Si recibe un golpe, pierde salud, ve el destello y siente el empujón.

## Impacto técnico y dependencias

| Elemento actual | Cambio propuesto y fundamento |
|---|---|
| `src/shared/Hello.luau` | Retirar el módulo de saludo. Solo contiene una impresión de ejemplo y los scripts del proyecto no lo importan. |
| `src/client/init.client.luau` | Retirar el script que imprime un saludo al entrar. Conservar el montaje de `src/client` y comprobar que su hijo `EnemyFeedback.client.luau` sigue ejecutándose cuando Rojo representa el directorio como carpeta. |
| `Workspace.Caja` en `default.project.json` | Retirar la caja de prueba. No tiene referencias por nombre en los scripts. Como su colisión sí afecta al recorrido, probar la persecución sobre el piso despejado. |
| `Workspace.Baseplate` y `Workspace.SpawnLocation` | Conservarlos como piso y punto de aparición provisionales hasta que una spec de la terminal los reemplace. |
| `src/server/init.server.luau`, `src/server/Enemies/`, `src/shared/EnemyConfig.luau` | Conservar el arranque del servidor, la creación del enemigo, el movimiento, la selección de objetivo, el combate y el controlador de resistencia. Forman parte del prototipo en uso. |
| `ReplicatedStorage.Remotes.EnemyHit` y `src/client/EnemyFeedback.client.luau` | Conservar el contrato del golpe y sus efectos mientras siga abierta la decisión de captura de PRODUCT.md § 6. El servidor resuelve el golpe y el cliente presenta la respuesta. |
| Configuración de Rojo, Rokit, iluminación y sonido | Conservar los montajes, la versión de la herramienta y los ajustes de escena durante esta entrega. Cambiar propiedades globales puede alterar la prueba aunque ningún script las nombre. |
| `README.md` | Sustituir la presentación genérica del template por el nombre del juego, los pasos de compilación y sincronización y una descripción breve de la escena que se debería ver. |

El alcance de las bajas queda limitado a los tres elementos identificados. Si durante la implementación aparece otro candidato, registrar su ruta, comprobar cómo se carga o ejecuta y revisar la decisión antes de ampliar el alcance. Los cambios se hacen en los archivos locales. La compilación para la prueba se genera fuera del repositorio.

## Criterios de aceptación

- **CA-01.** Dado el proyecto limpio, cuando se compila y se inicia una partida, desaparecen los dos scripts de saludo, sus mensajes y la caja.
- **CA-02.** Dada una copia del proyecto con Rojo 7.7.1 disponible, cuando se siguen las instrucciones del README, se obtiene un lugar que abre en Studio y admite la conexión de Rojo con los tres montajes de código.
- **CA-03.** Dada una partida individual nueva, cuando el jugador aparece y mantiene al enemigo en persecución, puede correr sobre el piso y observar una secuencia de persecución, descanso y reanudación.
- **CA-04.** Dado un jugador en alcance de ataque, cuando el enemigo acierta un golpe, baja la salud y el cliente muestra el destello y aplica el empujón. Al iniciar otra partida se obtiene la misma respuesta.

## Pruebas y resultados

| Criterio | Preparación y acción | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | Revisar el árbol local y abrir una compilación nueva. Inspeccionar Explorer e iniciar Play con Output limpio. | Ausentes el módulo Hello, el script de saludo del cliente, ambos mensajes y Workspace.Caja. | Verificación parcial en `feat/spec-01`. La inspección del `.rbxlx` generado confirmó que los dos saludos y la caja están ausentes. Queda pendiente revisar Output en Play. |
| CA-02 | Desde la raíz, seguir el README para compilar con `rojo build`, abrir el archivo generado, ejecutar `rojo serve` y conectar el plugin. Inspeccionar Explorer. | Se ven ServerScriptService.Server, ReplicatedStorage.Shared y StarterPlayer.StarterPlayerScripts.Client con EnemyFeedback. Compilación y conexión correctas. | Verificación parcial en `feat/spec-01`. Rojo 7.7.1 compiló el lugar e inició el servidor. El archivo contiene los tres montajes y EnemyFeedback es un LocalScript dentro de Client. Quedan pendientes la apertura del lugar y la conexión desde Studio. |
| CA-03 | En Play individual, correr cerca del enemigo sin recibir golpes hasta que se detenga. Mantenerse a su alcance de detección durante la recuperación. Observar el atributo State en el servidor. | El personaje aparece sobre suelo firme. El enemigo lo sigue, entra en Tired y vuelve a perseguirlo al recuperar resistencia. | Falló en `10f1415`. El enemigo entró en Chase, pero su raíz estaba 3 studs por encima del primer punto de la ruta y el umbral de avance era de 2,5 studs. En Studio se comprobó que la distancia horizontal era 0 y que el nuevo cálculo selecciona el segundo punto, a 4 studs. Rojo 7.7.1 compiló el ajuste. Queda pendiente repetir el ciclo completo con la nueva compilación. |
| CA-04 | Acercarse de frente al enemigo con salud completa, esperar un golpe y observar salud, pantalla, desplazamiento y Output. Detener Play y repetir. | En ambas partidas se observan los tres efectos del golpe y no aparecen errores de scripts o avisos por dependencias ausentes. | Pendiente de Play en Studio. El archivo compilado contiene EnemyHit y EnemyFeedback. |

Al ejecutar las pruebas, registrar la revisión probada y una observación concreta por criterio.

## Preguntas abiertas

El piso y el punto de aparición se conservan como escena mínima de esta entrega y se comprueban con CA-03. La decisión de diseño sobre captura sigue abierta y esta limpieza conserva el comportamiento actual.

## Aprobación

**5 de diciembre de 2026.** El titular del proyecto (`dain fps`) autorizó implementar la spec 01 en la rama `feat/spec-01`. El alcance incluye la limpieza, la escena provisional y las instrucciones de arranque descritas en esta spec.
