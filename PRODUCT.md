# El último bondi

## 1. Premisa y objetivo

Juego de terror en primera persona para **un solo jugador**, en una terminal argentina de noche. Sos la última persona en la sala de espera. El portón del Andén 2 está cerrado y necesitás llegar al bondi que espera detrás. Para abrirte paso, tenés que conseguir que el gusano del pucho te siga hasta quedarse sin aire.

La decisión que sostiene la partida es **dónde querés estar cuando el gusano se canse**. Si lo dejás muy atrás pero terminás lejos de la palanca, podés perder la oportunidad de escapar. El bondi le da sentido a ese riesgo. Cuando por fin lo ves con la puerta abierta y el motor encendido, sabés qué había del otro lado y hacia dónde ir.

## 2. Recorrido de una partida

| Momento | Qué percibís y qué podés hacer | Qué cambia |
|---|---|---|
| Llegada | En la terminal vacía, un cartel dice «Andén 2 — Fuera de servicio». Por el altavoz se oye «Próxima parada: Andén 2». Seguís la señalización. | Encontrás el portón cerrado y la palanca que lo abre. |
| Persecución | El gusano te sigue. Elegís por dónde correr y cuándo encarar la vuelta hacia el portón. | La persecución lo agota. Se detiene a jadear y se enciende la luz verde de la palanca. |
| Oportunidad | Durante el descanso podés bajar la palanca. | Si llegás, se abre el portón y aparece el bondi. Si se recupera antes, vuelve a perseguirte y podés intentarlo en la misma partida. |
| Salida propuesta | El portón queda abierto, cesa la amenaza y cruzás el andén hasta la puerta delantera. | Al pisar el primer escalón se cierran las puertas detrás tuyo y termina la sesión. Falta confirmar ese punto de cierre. |

**Ejemplo con el trazado propuesto.** Venís rodeando la boletería cuando escuchás la primera tos. Todavía podrías seguir por el pasillo largo, pero ves el portón del otro lado del mostrador y doblás hacia él. El gusano alcanza la esquina, se queda jadeando y la luz cambia a verde. Como elegiste volver antes, estás a unos pasos de la palanca.

**Si te alcanza**, la consecuencia sigue abierta. La propuesta es que una captura te devuelva al descubrimiento del portón, para probar otro recorrido sin repetir la llegada.

## 3. Alcance de la primera versión

**Acordado.** Una terminal pequeña y recorrible en primera persona, un circuito de persecución, un único encuentro con el gusano, una palanca con indicador, el portón del Andén 2 y el bondi que se revela al abrirlo. El encuentro necesita cubrir la persecución, el cansancio, la recuperación y la posibilidad de aprovechar o perder cada descanso.

**Propuesto para completar la escena.** Una boletería central divide el circuito en dos pasillos. Desde la entrada se puede reconocer la palanca antes de activar la persecución al acercarse al portón. Para el cierre al subir bastaría con la puerta delantera y el primer escalón accesibles. El viaje en colectivo y las paradas posteriores quedan para otro capítulo. El multijugador queda fuera de esta versión.

**Qué aporta el prototipo.** En el repositorio ya hay persecución y cansancio sobre una base de prueba. El enemigo actual es un humanoide rojo que hace daño y empuja al jugador. Su aspecto se reemplaza en el diseño por el gusano de referencia. El daño, el empujón y el destello rojo al recibir un golpe son comportamientos de prueba pendientes de una decisión sobre la captura.

## 4. Principios para decidir

- **Mostrar el objetivo antes de exigir una reacción.** En el trazado propuesto, el jugador puede ubicar la palanca y reconocer por dónde volver antes de que el gusano lo obligue a correr. Un obstáculo que tape ambas cosas al entrar perjudica ese primer encuentro.
- **Distinguir el aviso de la oportunidad.** Como señal anticipada se propone una tos mientras el gusano todavía avanza. El jadeo detenido y la luz verde indican que ya se puede actuar. Así, la tos invita a elegir el camino de vuelta y el jadeo invita a bajar la palanca.
- **Hacer que el recorrido importe.** El descanso debe alcanzar para accionar la palanca si el jugador anticipó la vuelta. Desde el extremo más lejano del circuito debería poder perder esa oportunidad y entender qué recorrido probar la próxima vez.
- **Sostener el terror con algo familiar.** El altavoz conserva el tono rutinario de un anuncio de terminal incluso cuando anuncia el andén clausurado. El gusano lleva el pucho con la seriedad de la imagen de referencia. El humor surge de verlo ahí.

## 5. Imagen y sonido

**Referencia del personaje.** El gusano de la imagen tiene cuerpo verde oliva segmentado, parte delantera erguida, vientre claro, ojos grandes bajo un ceño marcado y un pucho ladeado con brasa y humo. Para reconocerlo en movimiento importan sobre todo el perfil erguido, la expresión hosca y el punto encendido a la altura de la boca.

**Dirección visual propuesta.** Una terminal gastada, con piso de cemento, carteles esmaltados y tubos fríos sobre los pasillos. Dejar tramos en penumbra donde se distinga primero la brasa. Desde cada bifurcación deben leerse el borde de la boletería y la entrada al pasillo siguiente. La primera luz cálida amplia llega desde la puerta abierta del bondi.

**Paleta propuesta**

| Color | HEX | Uso dentro del juego |
|---|---|---|
| Azul petróleo | `#18292E` | Paredes en sombra y fondo de los carteles. |
| Gris cemento | `#647477` | Piso y mostrador. Permite leer las esquinas bajo los tubos. |
| Marfil frío | `#E5E9DF` | Letras, flechas al andén y contorno de la palanca. |
| Verde oliva | `#788649` | Lomo mate del gusano, con el vientre más claro como en la referencia. |
| Rojo señal | `#C84B48` | Testigo de palanca bloqueada. |
| Verde señal | `#71E09A` | Testigo luminoso que autoriza bajar la palanca. |
| Naranja brasa | `#FF873C` | Punto pequeño y móvil en la punta del pucho. |
| Ámbar suave | `#F2CA80` | Luz interior del bondi que cae sobre el primer escalón. |

**Lectura de la interacción propuesta.** Una manija grande sobre una placa clara distingue la palanca del mobiliario aun con la luz apagada. Dos testigos en posiciones fijas, rotulados «Bloqueada» y «Habilitada», permiten interpretar el cambio también por posición y texto. El verde oliva del cuerpo permanece mate para que el único verde que ilumina el portón sea la señal de oportunidad.

**Dirección sonora propuesta.** Al entrar se oyen el zumbido de un tubo y el anuncio con eco. Durante la corrida, la tos se escucha desde la posición del gusano, incluso si el jugador mira hacia el portón. Al detenerse, el jadeo coincide con el cambio del testigo. Después del golpe metálico del portón, el motor regulando orienta los últimos pasos hacia el bondi.

## 6. Preguntas abiertas

- ¿La sesión termina al revelarse el bondi o al subir y cerrarse las puertas? La segunda opción requiere un breve tramo jugable después de abrir el portón. ¿Ese tramo ya es seguro?
- ¿Alcanzar al jugador cuenta como captura inmediata o puede sobrevivir a un golpe? Si hay captura, ¿se retoma frente al portón como se propuso?
- ¿Acercarse a la palanca por primera vez dispara la persecución? La respuesta determina cuánto tiempo hay para reconocer las salidas.
- ¿Con cuánta anticipación se percibe el cansancio y desde qué punto del circuito debería alcanzarse la palanca durante el descanso? Estas dos decisiones definen las distancias y la dificultad de la vuelta.
