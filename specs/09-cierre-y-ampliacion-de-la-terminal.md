# 09 · Cierre de la primera versión y ampliación de la terminal

**Estado** · En revisión, 6 de diciembre de 2026  
**Responsable de aprobación** · Titular de El último bondi  
**Base de diseño** · Roadmap 01–08, PRODUCT.md §§ 2–5 y decisiones-de-arquitectura/0001-decisiones-iniciales.md. Las specs 05–07 fijan las reglas vigentes de palanca, captura y embarque. La spec 08 define cómo comparar las rutas.

## Objetivo y alcance

Que una persona pueda abrir una compilación nueva, aparecer en la sala de espera, entender el destino, elegir por dónde volver al oír la tos y llegar al cierre del bondi. La terminal ganará espacio transitable, identidad visual y una llegada al andén más clara. Se conserva la escala de una terminal de barrio, con una boletería, dos caminos y un único encuentro.

En la auditoría, tres de tres inicios de Place1 dejaron al avatar encima de la boletería. Había dos apariciones habilitadas. El archivo compilado tenía una sola, pero faltaba abrirlo y probarlo por separado. El circuito, la captura y el final funcionaron una vez dentro de la sala. La prueba dirigida tardó 4,12 s desde la marca larga y 1,52 s desde la corta en una ventana posterior. Estos valores orientan el rediseño. La comparación decisiva se hará a pie en primeras ventanas equivalentes.

## Comportamiento y diseño del espacio

1. **Llegada.** Entrar mirando hacia el cartel desde un piso firme, con espacio para girar y ver las dos entradas. Distribuir bancos contra los laterales. Usar el frente de la boletería como referencia para volver desde cualquiera de los pasillos.
2. **Ampliación.** Probar un piso de **70 × 90 studs**, frente a los 62 × 80 actuales (aproximadamente 27 % más de superficie bruta). Como primer trazado, repartir los 8 studs de ancho entre ambos laterales y los 10 de fondo entre sala y andén. Medir aparte la superficie caminable y los caminos reales. Preservar la última esquina corta cerca de la palanca. Ensayar el volumen simple antes de mover la zona de encuentro o vestir la escena. El titular podrá aprobar una medida distinta según las pruebas de circulación y ritmo.
3. **Dirección visual.** En la sala, usar cemento gastado, boletería con ventanilla y carteles esmaltados con flechas de alto contraste. En los pasillos, iluminar los giros con tubos fríos y dejar la penumbra entre decisiones. En el acceso, separar la manija del fondo con una placa clara y rótulos legibles. Reservar la luz cálida amplia para la puerta del bondi y hacer visible el borde del escalón cuando se abra el portón. Mantener el verde oliva del gusano mate para distinguirlo del testigo luminoso.
4. **Encuentro.** El primer cruce activa un gusano. La tos anticipa la decisión mientras sigue avanzando. La detención, el jadeo y el testigo habilitan la oportunidad. Si vence, el portón permanece cerrado hasta otro descanso. Una captura válida devuelve al jugador frente al portón y fuera de la zona. Abrir da paso a un andén seguro. El primer escalón inicia el cierre y la partida termina al completarse la animación.

## Impacto técnico y secuencia de entrega

Primero reproducir la llegada en la compilación limpia y en la escena sincronizada. Identificar qué conserva el punto provisional y corregir su origen en la escena o el procedimiento de sincronización. Después ampliar la terminal con geometría simple, recorrerla con avatar y enemigo y fijar las marcas de comparación. Incorporar materiales, iluminación, utilería y sonido sobre ese trazado. Repetir las mediciones sobre el arte final.

Conservar fuentes reconstruibles en src/scene, el montaje de default.project.json y Rojo 7.7.1. El servidor decide captura, oportunidad, alcance, apertura y embarque. El cliente presenta señales y cierre. Revisar junto con la geometría el punto de reintento, las zonas, el origen del gusano, la puerta, el escalón y el alcance del audio. Ajustar una variable por ronda en EnemyConfig después de medir el trazado. Atribuir el aviso de recurso 203785492 antes de sustituir ningún asset.

## Criterios de aceptación y plan de pruebas

Cada fila constituye una prueba en Play individual salvo la revisión de compilación indicada. Los resultados figuran en la sección de evidencia. Registrar por fila versión, escena, preparación, observación, evidencia y resultado. En las pruebas perceptivas, una persona juega en primera persona y describe qué percibió antes de consultar el registro técnico.

| ID · cobertura | Preparación y acción | Resultado exigido |
|---|---|---|
| CA-01 · Limpieza y Rojo (01) | Desde la raíz, seguir el README, compilar con 7.7.1, abrir el archivo, iniciar serve y conectar el plugin. Revisar Explorer y Output en ambas escenas. | Montajes de servidor, cliente y compartidos presentes. Sin caja ni saludos. Documentar el emisor del aviso 203785492 y verificar su efecto si pertenece al juego. |
| CA-02 · Aparición (02) | Hacer cinco inicios en limpio y cinco en la ventana sincronizada, sin mover al avatar. Intentar alejar la cámara. | Diez llegadas sobre suelo de la sala, en primera persona, con un único punto de aparición habilitado y el cartel en la primera vista. |
| CA-03 · Superficie y circulación (02, 03) | Medir planta, superficie caminable y rutas entre los mismos extremos antes y después. Recorrer cada paso de ida y vuelta sin saltar. Guiar al gusano por ambos lados en intentos separados. | Aumenta el espacio caminable en sala y andén. La corta sigue midiendo menos que la larga. Avatar y gusano doblan sin trabarse, atravesar utilería ni cortar por la boletería. Registrar dimensiones y longitudes finales. |
| CA-04 · Orientación (02, 03) | Desde la aparición, escuchar el anuncio y llegar a la palanca sin cruzar la zona. Repetir por el otro lado en silencio. Mirar de vuelta e intentar atravesar el cierre. | Se entiende «Próxima parada: Andén 2», se lee «Andén 2 — Fuera de servicio» y se reconocen ida, retorno y manija bloqueada. Antes del cruce hay calma, el portón impide el paso y oculta el bondi. |
| CA-05 · Activación e identidad (03) | Entrar desde ambos pasillos en partidas separadas. Salir y reentrar durante persecución y descanso. Registrar modelo y resistencia. | Un gusano por intento, salida libre, misma identidad y resistencia continua en cruces repetidos. |
| CA-06 · Lectura visual (02–05, 07) | Comparar capturas antes/después desde aparición, bifurcaciones, palanca y escalón, a igual altura y encuadre. Observar al gusano moviéndose y detenido. | Se distinguen flechas y próxima esquina, silueta erguida, segmentos, ceño, brasa y humo. Se lee el estado de la manija por texto incluso en silencio. Desde el umbral abierto se reconoce la puerta cálida y el primer escalón. |
| CA-07 · Ciclo de señales (04) | Oír un ciclo mirando hacia el portón. Tras otra tos perder y recuperar al objetivo antes del descanso. Probar recuperación con objetivo y sin él. Detener Play durante el jadeo y reiniciar. | Tos localizada una vez por ciclo mientras avanza. Jadeo al detenerse, sin superposición audible. Al recuperarse cesa el jadeo y el gusano persigue o vuelve al origen. La llegada siguiente queda en silencio respecto del gusano. |
| CA-08 · Palanca y límites (05) | Intentar desde lejos, fuera de ventana y justo al vencer. Accionar cerca durante el descanso siguiente y repetir tras abrir. | Texto, luz y disponibilidad coinciden con el descanso. Los intentos inválidos conservan el cierre. Una acción válida baja la manija, libera el paso y revela el bondi una sola vez. |
| CA-09 · Captura limpia (06) | Interponer un obstáculo a distancia de ataque, después exponerse al primer ataque frontal válido. Quedarse quieto en el reintento y volver a cruzar dos veces. Inspeccionar señales diferidas del intento previo. | El obstáculo evita la captura. El golpe válido produce un solo reinicio frente al portón, fuera de la zona, con la palanca bloqueada. El gusano queda inactivo y arranca recuperado en el próximo intento. Sin audio anterior, aperturas tardías ni enemigos duplicados. |
| CA-10 · Ritmo del mapa ampliado (04, 05, 08) | Marcar la última esquina corta y el extremo largo en coordenadas finales. A 16 studs/s, empezar a volver al percibir el primer jadeo. Hacer dos partidas nuevas por marca. Continuar una larga hasta una ventana posterior. | Las dos cortas permiten accionar antes del cierre y las dos largas pierden la oportunidad. La siguiente corta alcanzable permite abrir en la misma partida. Anotar tos, jadeo, recuperación, llegada a alcance, acción y margen en segundos. El titular revisa el margen medido. |
| CA-11 · Andén y final (07) | Tras abrir, cruzar, esperar más de un descanso antes del escalón, escuchar el motor y subir. Intentar repetir el contacto durante la animación. | Andén seguro, sin regreso del enemigo. Aproximarse conserva la partida. Pisar inicia una única secuencia de puertas y aparece un único final al completarse el cierre. |
| CA-12 · Recorrido integral (01–08) | En el candidato final, jugar desde la aparición hasta el cierre con audio y repetir en silencio. Incluir una captura, un reintento y una oportunidad perdida entre ambas partidas. Usar controles ordinarios, sin reposicionar personajes. | Ambas partidas terminan. El jugador identifica cuándo doblar y accionar, por sonido en una corrida y por movimiento, rótulo y testigo en la otra. Ninguna transición requiere ayuda del editor. |

## Evidencia y cierre

### Primera ronda · 6 de diciembre de 2026

| Criterio | Versión, escena y preparación | Observación y resultado |
|---|---|---|
| CA-01 | `feat/spec-09`, compilación limpia de la base y del trazado con Rojo 7.7.1. Inspección de ambos archivos compilados y del Output de `Place1`. | Ambos archivos incluyen `Shared`, `Server`, `Client` y una única `SpawnLocation`. Output informó que el recurso 203785492 se solicitó con un tipo incompatible. Studio identifica el recurso como el audio «Pop Close Sound». El ID no aparece en las fuentes locales. Falta identificar quién lo solicita y abrir la compilación limpia en Studio. |
| CA-02 | `Place1` con el trazado base. Un Play con ambas apariciones habilitadas y cinco después de desactivar el punto provisional en Explorer. Una corrida adicional probó el zoom. | Con ambos puntos habilitados, el avatar apareció sobre la boletería (Y ≈ 12). Tras la corrección, los cinco inicios quedaron en (−9, 4,13, 31), en primera persona. Cuatro lecturas automatizadas confirmaron piso de cemento y una única aparición habilitada. El centro del cartel proyectó dentro de la primera vista y la cámara mantuvo su distancia al intentar alejarla con la rueda. Falta una evaluación visual de la lectura del cartel y la serie sobre la compilación limpia. |
| CA-03 | `feat/spec-09`, trazado propuesto en `src/scene`. Medición de planta sobre las fuentes de Rojo. | Piso de 4.960 a 6.300 studs² (+27 %). El rectángulo interior de sala entre el frente de boletería y la pared de fondo pasa de 1.620 a 2.176 studs² antes de descontar bancos y salientes. El rectángulo interior detrás del cerramiento pasa de 450 a 850 studs² antes de descontar el bondi, que se desplazó 5 studs hacia el fondo. Falta medir superficie caminable descontando obstáculos y recorrer la compilación con avatar y gusano. |

Para la primera ronda a pie, conservar las marcas X/Z de la spec 08, (−18, −14) en la esquina corta y (23, 27) en el extremo largo. La esquina de la boletería, la palanca, la zona de encuentro y el origen del gusano siguen en sus coordenadas de referencia. Medir ambas rutas entre la aparición y el alcance de la palanca, pasando por sus marcas respectivas. Registrar aparte el tiempo desde cada marca al empezar el primer jadeo.

### Verificación del trazado ampliado · 6 de diciembre de 2026

Candidato de trabajo de `feat/spec-09`, piso de 70 × 90 studs. Se usó Rojo 7.7.1 y Play individual en `Place1` sincronizado y en una ventana separada con `El-ultimo-bondi-spec09-auditoria.rbxlx`. Las mediciones a pie se hicieron con `Humanoid:MoveTo` a 16 studs/s, sin saltos ni reposicionamiento.

| Criterio | Evidencia sobre el candidato y estado |
|---|---|
| CA-01 | **Parcial.** La compilación abrió en Studio, el archivo incluye los tres montajes, y el servidor Rojo activo respondió con versión 7.7.1. El aviso 203785492 también apareció en el Output del archivo limpio, sin el punto provisional. El emisor sigue abierto. |
| CA-02 | **Diez llegadas comprobadas.** Cinco por ventana, en (−9, 4,13, 31), sobre cemento, con cámara bloqueada en primera persona y el centro del cartel dentro de la primera vista. El archivo limpio registró una aparición habilitada y `Place1` tiene la provisional desactivada. La captura desde la aparición mirando al cartel permite leer el texto y las dos flechas. |
| CA-03 | **Parcial.** La superficie libre en planta pasa de 1.545,36 a 2.101,36 studs² en la sala y de 341,98 a 741,98 studs² en el andén. Se descontó la proyección X/Z de las piezas con colisión entre el suelo y 5,5 studs de altura dentro de los rectángulos interiores. El avatar completó los recorridos de oeste (68,6 de ida y 68,2 de vuelta) y este (111,3 de ida y 110,8 de vuelta), desde la aparición hasta la aproximación a la palanca. El rodeo este mantuvo la fase `Llegada`. Quedan por medir las mismas trayectorias en la base y guiar al gusano por ambas. |
| CA-04 | **Parcial.** Ambos recorridos dirigidos evitaron la zona y mantuvieron el portón con colisión. La captura de llegada mostró el texto y las flechas. Falta la prueba perceptiva del anuncio y el intento físico de atravesar el cierre. |
| CA-05 | **Parcial.** Se activó el encuentro desde ambos lados en partidas separadas. Falta verificar la identidad y resistencia del mismo gusano en cruces repetidos durante persecución y descanso. |
| CA-06 | **Pendiente.** Hay señalización legible desde una toma frontal. Faltan las comparativas con el trazado anterior y las tomas del gusano en movimiento y en reposo, y de la puerta y el escalón desde el portón abierto. El escalón todavía usa un color uniforme sin una marca de borde. |
| CA-07 | **Pendiente.** El controlador y el cliente tienen las transiciones de tos, descanso y recuperación. Falta escuchar el ciclo y probar pérdida de objetivo y reinicio durante el jadeo. |
| CA-08 | **Pendiente.** El servidor valida fase, descanso y distancia antes de abrir. Falta ejecutar la matriz de intentos válidos e inválidos sobre el trazado ampliado. |
| CA-09 | **Parcial.** La captura devolvió al jugador a X/Z (−8, −21), fuera de la zona, con la palanca bloqueada y cero gusanos. En la corrida oeste, el siguiente cruce reactivó el encuentro con un único gusano. Faltan la obstrucción de un ataque y la comprobación de señales diferidas. |
| CA-10 | **Pendiente.** Las distancias de ida se midieron sin persecución. Quedan las cuatro partidas en primeras ventanas, el intento posterior y la aprobación del margen. |
| CA-11 | **Pendiente.** El escalón desplazado está presente en la compilación y el disparador lee su posición desde la escena. Falta el embarque completo en Play sobre este candidato. |
| CA-12 | **Pendiente.** Faltan los recorridos integrales con controles ordinarios, con audio y en silencio. |

### Contraste del candidato final · 6 de diciembre de 2026

`feat/spec-09`, Rojo 7.7.1, arte final sobre la planta de 70 × 90 studs. Compilación `El-ultimo-bondi-spec09-candidato.rbxlx`, SHA-256 `724BF9DD0989B1A9872BA3E5CAB4ED45A2E95723D5808E41C35AF19EEC9AD805`. Se verificó la compilación abierta y el `Place1` sincronizado. La comparación de circulación usa el trazado ampliado previo al arte y el candidato final. Las pruebas dirigidas usan `Humanoid:MoveTo` a 16 studs/s y el prompt del cliente. La prueba de obstrucción es independiente y usa una barrera temporal en Play.

| Criterio | Contraste y resultado |
|---|---|
| CA-01 | Compilación, apertura y actualización de la escena por Rojo verificadas. Presentes los tres montajes, ausentes la caja y los saludos. El aviso 203785492 se reprodujo en una compilación de control vacía con cero scripts de servidor y antes de cargar un personaje. Cargar un avatar genérico y el avatar habitual dejó el contador en un aviso. El origen se acota al arranque de Play de Studio. Output no identifica el componente interno que lo emite. |
| CA-02 | **Verificado.** Cinco inicios en cada ventana, con un único punto habilitado y el avatar en (−9, 4,13, 31) sobre cemento. El cartel quedó en la primera vista. La rueda mantuvo la distancia de cámara en 0,5 studs en la escena sincronizada. |
| CA-03 | El área libre de planta aumentó en 556 studs² en sala y 393,5 studs² en andén respecto de la terminal original, descontado el nuevo peldaño. Los segmentos del plano miden 69,8 studs al oeste y 113,8 al este, con los mismos puntos transitables en la planta original y en la ampliada. A pie, antes y después del arte, el oeste midió 68,5 studs de ida y 68,0 de vuelta. El este pasó de 112,2 a 112,1 de ida y de 110,8 a 110,8 de vuelta. El avatar completó los cuatro tramos sin saltar. Una persecución instrumentada confirmó al mismo gusano a ambos lados de la boletería y llegó al descanso. |
| CA-04 | Ambos caminos permiten acercarse con fase `Llegada`. Al intentar cruzar el portón, el avatar se detuvo en Z = −29,70 y la manija seguía «Bloqueada». El anuncio «Próxima parada: Andén 2» se reprodujo durante 2,25 s. Las capturas comparables muestran la manija y las flechas. Comprender el anuncio y reconocer el camino de vuelta siguen pendientes de una prueba perceptiva. |
| CA-05 | Cruces desde ambos lados activaron un único gusano por intento. Una prueba aislada de salidas y reentradas conservó la misma instancia, con resistencia de 100 a 90 durante persecución y de 0 a 9 durante descanso. |
| CA-06 | El cartel principal se bajó y se compactó. El pavimento tiene desgaste superficial y marcas de ruta, y los giros tienen tubos fríos con alcance localizado. Las capturas antes/después de llegada, giro, palanca y escalón se tomaron con el mismo encuadre. Desde el umbral de acceso se distinguen la puerta cálida y el borde ámbar del escalón. La toma del escalón usa el portón elevado y la luz habilitada temporalmente para comparar encuadres. Falta observar el gusano en movimiento y reposo en una prueba perceptiva. |
| CA-07 | La primera tos precedió al jadeo entre 1,94 y 2,09 s en las corridas medidas. En el primer descanso el jadeo estaba activo y la tos detenida, con ambos recursos cargados. En la recuperación el jadeo se detuvo y se registró la tos del ciclo siguiente. Con un objetivo invalidado temporalmente después de la tos, el gusano pasó a retorno y retomó la persecución antes de descansar, sin otra tos en ese ciclo. Al recuperarse sin objetivo inició el retorno. Después de detener Play durante el jadeo, la nueva llegada arrancó con cero gusanos y cero sonidos del gusano. La percepción espacial requiere escucha. |
| CA-08 | Accionar desde la marca larga durante el descanso y accionar a alcance tras el vencimiento conservaron el portón cerrado. Las vueltas cortas abrieron durante el descanso y en una vuelta larga se pudo abrir en el descanso siguiente. Repetir después de abrir mantuvo la fase segura y la posición de la manija. |
| CA-09 | A 3,70 studs, la barrera conservó la persecución. Al retirarla, el primer golpe devolvió al personaje a (−8, 3, −21) con la palanca bloqueada, la zona inactiva y cero gusanos. Al volver a cruzar apareció un único gusano con 100 de resistencia. Falta una prueba perceptiva de señales diferidas. |
| CA-10 | Dos primeras ventanas por marca y una vuelta larga adicional con apertura posterior. Resultados en la tabla de tiempos. Se conservó la recuperación de 40 puntos a 14 puntos/s. Queda la revisión del margen por el titular. |
| CA-11 | Dos embarques dirigidos. En ambos se esperó 3,1 s en el andén con motor y luz activos y cero gusanos. La transición ocurrió al pisar el escalón, seguida de un único final 0,80 s después. El servidor comprueba la superficie pisada y conserva la fase durante el cierre. Queda la escucha del motor y la prueba deliberada de repetir el contacto. |
| CA-12 | Dos partidas instrumentadas completaron el recorrido sin reposicionar personajes. La variante larga perdió una oportunidad y después abrió. La captura y el reintento se verificaron por separado. Quedan las dos partidas perceptivas con controles ordinarios, con audio y en silencio. |

#### Tiempos de la palanca

Todos los tiempos son segundos desde el primer jadeo. «A alcance» corresponde a la lectura al completar el último punto de paso. El margen corto se calcula respecto de los 2,86 s nominales porque abrir termina el encuentro antes de que el gusano se recupere.

| Corrida | Tos | Recuperación | A alcance | Acción | Resultado |
|---|---:|---:|---:|---:|---|
| Corta 1 | −1,98 | — | 1,25 | 1,30 | Abrió con 1,56 s de margen nominal. |
| Corta 2 | −2,00 | — | 1,23 | 1,29 | Abrió con 1,57 s de margen nominal. |
| Larga 1 | −1,98 | 2,88 | 4,48 | 4,58 | Primera ventana perdida. |
| Larga 2 | −1,94 | 2,90 | 4,52 | 4,63 | Primera ventana perdida. |
| Larga 3 | −2,04 | 2,95 | 4,56 | 4,67 | Primera ventana perdida. Abrió 0,85 s después del segundo jadeo. |

Las marcas físicas están en X/Z (−18, −14) y (23, 27). El plano acotado `spec09-planta.svg`, las capturas `spec09-base-*` y `spec09-candidato-*` y el registro de pruebas acompañan la compilación.

| Spec anterior | Resultados equivalentes de la spec 09 |
|---|---|
| 01 | CA-01 comprueba limpieza y Rojo. CA-07 cubre la secuencia de persecución. El golpe con daño y empujón fue sustituido por captura en la spec 06, cubierta por CA-09. |
| 02 | CA-02 cubre aparición. CA-03, CA-04 y CA-06 cubren circulación, orientación y lectura de señales. |
| 03 | CA-03 y CA-05 cubren navegación y activación. CA-06 cubre la silueta y los rasgos. |
| 04 | CA-07 cubre tos, jadeo y recuperación. |
| 05 | CA-08 cubre estado, alcance y apertura. La regla vigente permite volver a intentar en otro descanso. |
| 06 | CA-09 cubre obstrucción, captura y reactivación. |
| 07 | CA-11 cubre el andén seguro, la espera y el cierre. |
| 08 | CA-09, CA-10 y CA-12 cubren captura, el ritmo de las dos rutas y el recorrido integral. |

Adjuntar plano acotado con las dos marcas, capturas comparables, registro de ciclos y recorrido final. Enlazar cada criterio vigente de las specs 01–08 con un resultado del mismo candidato. Para reglas históricas reemplazadas, anotar la spec sucesora: el golpe del prototipo deriva en captura según 06 y el bloqueo permanente de la palanca da paso a la oportunidad de 05. Ante una regresión, registrar reproducción, impacto y nueva prueba tras corregirla.

La fase queda lista para avanzar cuando los doce criterios pasan sobre la versión identificada, se resuelven los fallos funcionales y el titular acepta el trazado y el margen corto. Un criterio sin evidencia conserva el cierre pendiente. Detalles cosméticos adicionales, como variantes de desgaste o más utilería, pueden anotarse para otra entrega si la orientación y la circulación ya cumplen.

## Preguntas abiertas y aprobación

El titular revisará la planta propuesta de 70 × 90 studs y la distribución del espacio antes del acabado visual. Después del playtest decidirá si el margen corto medido ofrece tiempo suficiente para reconocer la oportunidad y accionar. Registrar medida elegida, margen, versión y fecha. La aprobación de esta spec y la verificación del juego son dos hitos distintos. Ambos están pendientes.
