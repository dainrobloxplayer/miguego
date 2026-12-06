# Palanca y apertura del Andén 2

**Estado:** Aprobada  
**Responsable de aprobación:** titular del proyecto  
**Referencias:** [roadmap, punto 5](roadmap.md), [Spec 04](04-senales-de-cansancio-y-recuperacion.md), [producto, recorrido](../PRODUCT.md#2-recorrido-de-una-partida) y [arquitectura, descanso](decisiones-de-arquitectura/0001-decisiones-iniciales.md#un-mismo-descanso-para-el-jadeo-la-luz-y-la-palanca).

## Objetivo y alcance

El jugador aprovecha el descanso para habilitar el paso al Andén 2. La entrega llega hasta la apertura del portón y la primera vista del bondi. El reintento tras captura y el embarque corresponden a los specs 06 y 07.

## Comportamiento

1. El portón empieza cerrado y bloquea el paso. La palanca indica «Bloqueada» durante la llegada y la persecución.
2. Al entrar el gusano en `Tired` durante el encuentro, el testigo verde y el rótulo «Habilitada» acompañan el jadeo. Si el gusano se recupera antes de que se acepte la acción, vuelve «Bloqueada» y el próximo descanso ofrece otra oportunidad.
3. Si el jugador acciona la palanca a su alcance durante el descanso, el servidor consume la interacción una sola vez. La manija queda baja, el portón abre el paso y revela el bondi. La composición de la escena mantiene el bondi oculto desde el recorrido anterior a la apertura.
4. Las solicitudes fuera de alcance, fuera de la ventana o posteriores a la apertura conservan el estado vigente. Si la solicitud llega junto con la recuperación, decide el estado del servidor en el momento de validarla.

## Impacto técnico y dependencias

Reutilizar `State` del controlador del gusano para derivar la ventana de interacción. El servidor valida jugador, palanca, distancia y fase, y consume la acción antes de iniciar la apertura. La presentación replica la posición de la manija y los testigos. Versionar con Rojo la palanca, el portón con su colisión y la geometría del bondi visible desde el paso. La transición a andén seguro se integra en el spec 07.

## Criterios de aceptación

- **CA-01.** Dado el portón cerrado, cuando el gusano entra y sale de su descanso, entonces el indicador pasa de bloqueado a habilitado y vuelve a bloqueado.
- **CA-02.** Dado un descanso activo y el jugador junto a la palanca, cuando la acciona, entonces el portón se abre una vez, permite el paso y revela el bondi.
- **CA-03.** Dada una solicitud fuera de alcance o recibida después de la recuperación, cuando el servidor la valida, entonces el portón sigue cerrado y se puede abrir en el siguiente descanso válido.

## Pruebas y resultados

Play individual, 6 de diciembre de 2026, compilación local de feat/spec-5al8. Una prueba temporal dirigió al personaje y fijó la posición del gusano tras comprobar la captura. La segunda corrida accionó el prompt desde el cliente.

Usar Play individual en Roblox Studio sobre una compilación de Rojo según el [README](../README.md).

| Criterio | Preparación y acción en Studio | Resultado esperado | Observado, versión y resultado |
|---|---|---|---|
| CA-01 | Activar el encuentro, silenciar el audio y observar un ciclo con el portón cerrado. | Se distinguen ambos estados por rótulo y testigo, en sincronía con el descanso. | Parcial. Se observó la habilitación al descansar y el bloqueo tras perder la ventana larga. Pendiente la lectura a pie sin audio. |
| CA-02 | Accionar durante el jadeo e intentar repetir la acción. Cruzar el umbral. | La manija queda baja, el paso queda libre y el bondi es visible. | Parcial. El cliente activó el prompt, abrió el portón y el personaje atravesó el paso. Pendiente repetir la acción tras la apertura. |
| CA-03 | Comprobar el rechazo desde lejos y al vencer un descanso. Volver a alcance y accionar en el siguiente. | El rechazo conserva el cierre y la interacción posterior abre el portón. | Parcial. El servidor rechazó la acción tardía a los 3,78 s y aceptó la del siguiente descanso. Pendiente probar la solicitud distante durante el descanso. |

## Preguntas abiertas

El titular revisará la distancia de interacción y la legibilidad de los testigos en Studio. La duración definitiva de la ventana se calibra en el spec 08.

## Aprobación

6 de diciembre de 2026. El titular solicitó implementar este alcance en feat/spec-5al8.
