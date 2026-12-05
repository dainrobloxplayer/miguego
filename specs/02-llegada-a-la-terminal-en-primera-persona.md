# Llegada a la terminal en primera persona

**Estado:** Aprobada\
**Responsable de aprobación:** titular del proyecto\
**Referencias:** [roadmap, punto 2](roadmap.md), [PRODUCT.md, §§ 2–5](../PRODUCT.md), [decisiones iniciales sobre la llegada y el encuentro](decisiones-de-arquitectura/0001-decisiones-iniciales.md#una-partida-y-un-único-encuentro) y [spec 01](01-limpieza-de-proyecto.md).

## Objetivo y alcance

Al iniciar una partida individual, el jugador aparece en la sala de espera de una terminal argentina de noche. Puede orientarse en primera persona, seguir las señales hasta el portón cerrado del Andén 2 y reconocer la palanca y los dos caminos de regreso alrededor de la boletería. La entrega comienza en el punto de aparición de la sala y termina con el reconocimiento del portón. Los specs 03 a 08 cubren el encuentro, las señales de cansancio, la interacción con la palanca, la captura, el embarque y el ajuste de dificultad.

## Comportamiento

1. Al entrar en Play, el personaje aparece sobre piso firme dentro de la sala de espera. El jugador puede mirar y caminar en primera persona durante todo el recorrido. El cartel «Andén 2 — Fuera de servicio» se lee desde el recorrido de entrada y el altavoz reproduce «Próxima parada: Andén 2» de forma audible en la sala. La señalización visual permite encontrar el andén con el audio silenciado. [PRODUCT.md, §§ 2 y 5](../PRODUCT.md#2-recorrido-de-una-partida)
2. La boletería separa un paso corto y uno largo. Ambos conectan la sala con el frente del portón y se pueden recorrer en ambos sentidos. Desde cada bifurcación se distingue la entrada a los pasillos. La diferencia de longitud se verifica sobre los recorridos transitables. Las distancias y los tiempos definitivos se ajustarán en el spec 08. [PRODUCT.md, §§ 3–5](../PRODUCT.md#3-alcance-de-la-primera-versión)
3. Al llegar al Andén 2, el portón bloquea el paso y oculta el bondi. La palanca se distingue junto al acceso y su estado inicial se indica con el rótulo «Bloqueada». Desde el frente del portón se identifica por dónde volver a la sala. Acercarse a la palanca deja el acceso cerrado. [PRODUCT.md, §§ 2, 4 y 5](../PRODUCT.md#2-recorrido-de-una-partida)
4. La llegada permite recorrer la sala, ambos pasillos y el frente del portón sin persecución ni golpes. Hoy el prototipo adquiere un objetivo por proximidad. En esta escena, el servidor deja inactivo el arranque del enemigo durante la llegada. La activación por zona queda para el spec 03, según el roadmap. [Decisiones iniciales, «Una partida y un único encuentro»](decisiones-de-arquitectura/0001-decisiones-iniciales.md#una-partida-y-un-único-encuentro)

## Impacto técnico y dependencias

| Elemento | Cambio propuesto |
|---|---|
| Escena en `default.project.json` | Reemplazar la base y el punto de aparición provisionales por la sala, el punto de aparición de llegada, la boletería, los pasillos, el portón y la palanca. Versionar la escena y sus recursos para que se reconstruyan con Rojo 7.7.1. |
| Cámara del jugador | Configurar la primera persona en `StarterPlayer` mediante Rojo. La cámara se presenta localmente y se comprueba en Play. |
| Colisiones y navegación | La geometría del piso, la boletería y el portón determina dónde se puede caminar. Comprobar las esquinas con el avatar y la ruta de navegación en ambos pasillos con las dimensiones del agente del prototipo. |
| Señalización y audio | Montar el cartel, las indicaciones hacia el andén y el anuncio en la escena. El cliente sintetiza el anuncio con la voz en español de Roblox y lo reproduce desde el altavoz al entrar. La síntesis depende de la disponibilidad del servicio de Roblox. |
| Arranque del servidor | Mantener inactivo el encuentro durante la llegada. El portón cerrado se resuelve con la escena y su colisión. La validación de uso de la palanca se incorpora en el spec 05. |

## Criterios de aceptación

- **CA-01.** Dada una partida nueva, cuando el jugador aparece e intenta alejar la cámara, entonces está sobre piso firme dentro de la sala de espera y la vista sigue en primera persona.
- **CA-02.** Dada una llegada con audio habilitado, cuando el jugador recorre la sala, entonces puede leer «Andén 2 — Fuera de servicio» y oír «Próxima parada: Andén 2». Al repetir con el audio silenciado puede encontrar el portón siguiendo la señalización.
- **CA-03.** Dados los dos pasos alrededor de la boletería, cuando el jugador los recorre desde la sala hasta el portón y de vuelta, entonces distingue sus entradas y completa ambos trayectos sin saltar ni quedar trabado. El trayecto corto mide menos que el largo entre los mismos puntos.
- **CA-04.** Dado el portón cerrado, cuando el jugador llega y se acerca a la palanca, entonces distingue la manija y el rótulo «Bloqueada», reconoce una salida hacia la sala y el portón impide cruzar y ver el bondi.
- **CA-05.** Dada una partida nueva, cuando el jugador recorre ambos pasillos y se acerca a la palanca, incluso si pasa dos veces, entonces completa el recorrido sin persecución ni golpes.
- **CA-06.** Dada una compilación nueva, cuando se comprueba la navegación del agente del prototipo en Studio, entonces se obtiene una ruta transitable por cada paso de la boletería hasta el frente del portón.

## Pruebas y resultados

Compilar con el procedimiento del [README](../README.md) y abrir el lugar generado en Roblox Studio. Iniciar una partida individual nueva para cada prueba de llegada. Los resultados corresponden a una compilación local de `feat/spec-02` con Rojo 7.7.1.

| Criterio | Preparación y acción en Studio | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | Iniciar Play, mirar alrededor, caminar e intentar alejar la cámara. | Aparición en la sala sobre piso firme y cámara fija en primera persona. | Pasó en Studio. Aparición en la sala, sobre cemento, con `LockFirstPerson`. |
| CA-02 | Escuchar el anuncio y leer el cartel al entrar. Reiniciar con el audio silenciado y seguir las indicaciones. | Las dos frases coinciden con el producto y las señales visuales conducen al portón. | Parcial en Studio. El cartel y las flechas se leen desde la entrada. El anuncio cargó con 2,23 s de duración y audibilidad 1 en el punto de aparición. Pendientes la escucha y el recorrido manual con el audio silenciado. |
| CA-03 | Marcar los mismos puntos de partida y destino para ambos caminos. Recorrerlos en ambos sentidos y medir su longitud siguiendo el piso transitable. | Ambos pasos se reconocen y se recorren sin saltos ni atascos. El corto tiene menor longitud. | Pasó en Studio. El avatar completó ida y vuelta por ambos pasillos con `Humanoid:MoveTo` y sin saltos. Las rutas del agente midieron 63,8 y 84,9 studs entre las mismas marcas. |
| CA-04 | Pararse frente al cierre, ubicar la palanca y una salida hacia la sala, acercarse a la manija e intentar atravesar el portón. | La manija y el rótulo se reconocen. Se ve por dónde volver, el cierre bloquea el paso y el bondi queda oculto. | Pasó en Studio. Se observó la manija y se leyó «Bloqueada» desde primera persona. Al intentar atravesar el portón, el avatar se detuvo en Z ≈ −29,7. Al mirar de vuelta se leen los dos carteles «SALA DE ESPERA». |
| CA-05 | Con salud completa, hacer una vuelta por cada pasillo y pasar dos veces frente a la palanca. Observar al enemigo y la salud del jugador. | La llegada transcurre sin persecución, daño, destello ni empujón. | Pasó en Studio. El avatar completó ambos recorridos y pasó dos veces frente al portón con 100 de salud, sin enemigo activo. |
| CA-06 | En Studio, comprobar rutas con los parámetros del agente del prototipo. Usar tramos entre puntos a ambos lados de la boletería para verificar cada paso y sus esquinas. | Cada pasillo admite una ruta continua hasta el área del portón. | Pasó en Studio. `PathfindingService` devolvió rutas por ambos pasillos con radio 2, altura 5,5 y el resto de la configuración del prototipo. |

## Preguntas abiertas

- La llegada mantiene inactivo el encuentro, como se acordó al autorizar la implementación del spec 02. La activación por zona corresponde al spec 03.
- CA-02 conserva pendiente la comprobación auditiva del anuncio y el recorrido manual con el audio silenciado.

## Aprobación

**5 de diciembre de 2026.** El titular del proyecto solicitó implementar el alcance del spec 02 en la rama `feat/spec-02`.
