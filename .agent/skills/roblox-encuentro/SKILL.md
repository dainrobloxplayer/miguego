---
name: roblox-encuentro
description: Usar al diseñar specs y pruebas de jugabilidad del circuito, calibrar la ventana de descanso o evaluar si se entienden la tos, el jadeo y el indicador de la palanca.
---

# Diseño y prueba de la partida

1. Consultá PRODUCT.md, specs/roadmap.md, las decisiones de arquitectura y la spec vigente. Para una spec nueva usá el formato y los estados de specs/readme.md. Conservá como propuestas las decisiones pendientes de aprobación.
2. Para cada transición describí qué percibe el jugador, qué puede decidir y qué resultado prueba que la regla funcionó. Para las señales combiná sonido espacial, postura, posición o texto del indicador según la spec. Comprobá que se entienda la oportunidad con el audio silenciado.
3. Para ajustar el descanso, repetí dos recorridos en la misma escena. Anotá posición al empezar el jadeo, tiempo hasta la palanca, duración del descanso y si se abrió el portón. Compará la esquina corta con el extremo largo y ajustá una sola variable por ronda.
4. Incluí una oportunidad perdida y un nuevo intento. Cuando corresponda al alcance, probá también captura, reinicio y cierre. Verificá el estado del gusano, del portón y de las señales al empezar de nuevo.
5. Registrá preparación, acción, resultado esperado, resultado observado y evidencia por criterio. Si solo pudiste compilar, dejá el recorrido en Studio como pendiente de prueba.
