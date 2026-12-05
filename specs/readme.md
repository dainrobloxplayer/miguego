# Desarrollo mediante specs en El último bondi

Una spec describe un cambio lo bastante concreto para que una persona pueda implementarlo y otra pueda comprobar, jugando o ejecutando una prueba, si cumple lo acordado. Escribila antes de cambiar el comportamiento. Elegí una unidad que se pueda aprobar y probar por separado, por ejemplo, «accionar la palanca durante el descanso del gusano».

## Dónde escribirla y qué consultar

Guardá cada spec de funcionalidad en `specs/<nombre-del-cambio>.md`, con un nombre breve en minúsculas y guiones. Usá [PRODUCT.md](../PRODUCT.md) para identificar la experiencia y el alcance individual. Consultá [AGENTS.md](../AGENTS.md) para las reglas de desarrollo y las [decisiones de arquitectura](decisiones-de-arquitectura/) para los acuerdos técnicos que afectan al cambio.

Citá la sección que respalda cada decisión importante. El [registro inicial](decisiones-de-arquitectura/0001-decisiones-iniciales.md) contiene propuestas, entre ellas el efecto de una captura. Conservá ese estado hasta que el responsable del proyecto resuelva la pregunta. Si el prototipo difiere del diseño, describí el comportamiento actual, el esperado y la diferencia que cubre esta entrega.

## Cómo redactar un cambio verificable

1. **Definí el resultado.** Contá qué podrá percibir o hacer el jugador y por qué importa en la partida. Delimitá dónde empieza y termina el cambio. Si la entrega cubre abrir el portón, el embarque puede quedar para otra spec.
2. **Describí las reglas.** Identificá el estado inicial, el evento que dispara el cambio y el resultado observable. Cubrí también qué ocurre si la oportunidad se pierde, la acción se repite o empieza otro intento, cuando corresponda.
3. **Precisá las responsabilidades.** Cuando se modifique el estado de la partida, indicá quién lo valida y quién muestra el resultado. Documentá las señales, módulos, objetos de Studio y dependencias que hagan falta. Los scripts se mantienen en archivos locales, Rojo sincroniza el proyecto y los módulos compartidos deben poder usarse desde ambos lados.
4. **Escribí un criterio por regla.** Asignale un identificador estable, como `CA-01`. Usá «Dado [estado], cuando [acción], entonces [resultado observable]». Para requisitos de ritmo o dificultad, fijá una referencia que se pueda reproducir, como un punto del mapa y una señal de inicio. Identificá los valores de ajuste que todavía deban probarse.
5. **Hacé visibles las decisiones pendientes.** Indicá qué pregunta queda abierta, quién puede resolverla y qué criterio depende de la respuesta. Si se puede avanzar con una parte independiente, acotá el alcance a esa parte.

## Cuándo se aprueba

| Estado | Condición para pasar al siguiente estado |
|---|---|
| Borrador | El autor completa la plantilla y vincula cada criterio con una prueba. Pasa a **En revisión**. |
| En revisión | El responsable del proyecto comprueba la lista de abajo y registra su conformidad con nombre o usuario y fecha. Pasa a **Aprobada**. Si pide cambios, vuelve a borrador. |
| Aprobada | Se puede implementar el alcance acordado. Si cambia una regla observable, el alcance o un criterio, se actualiza la spec y se vuelve a revisar esa decisión. |
| Verificada | La implementación cumple todos los criterios de la versión aprobada y cada prueba tiene resultado y evidencia. Si falla una prueba o queda pendiente, se conserva el estado anterior y se registra cuál es. |

Antes de aprobar, comprobá que:

- El objetivo encaja con el producto y quedan claros los límites de la entrega.
- Dos personas que lean las reglas esperarían el mismo resultado, incluidos los casos de borde relevantes.
- Cada criterio tiene una prueba ejecutable y las dependencias necesarias están identificadas.
- Se resolvieron las preguntas que cambiarían el comportamiento prometido. Los ajustes que se dejan al playtest tienen un criterio para evaluarlos.

## Cómo planificar y registrar las pruebas

Para cada criterio anotá preparación, acción y resultado esperado **antes de implementar**. Elegí el método según lo que querés comprobar. Una regla aislada de Luau puede probarse automáticamente si hay soporte en el proyecto. Para comprobar recorridos, señales visuales o coordinación entre servidor y cliente, sincronizá con Rojo y ejecutá una partida individual en Roblox Studio. Indicá la escena, el punto de partida y el estado del encuentro para que otra persona pueda repetirla.

**Ejemplo de criterios y pruebas para la palanca**

| Criterio | Preparación y acción en Studio | Resultado esperado |
|---|---|---|
| CA-01 · Aprovechar el descanso | Con el portón cerrado y el jugador junto a la palanca, esperar a que el gusano se detenga a jadear. Accionar la palanca durante el descanso. | El portón se abre y el jugador puede ver el bondi. |
| CA-02 · Perder la oportunidad | Dejar pasar el descanso con el portón cerrado. Intentar accionar la palanca cuando el gusano retome la persecución. | El portón sigue cerrado. En el siguiente descanso, el jugador vuelve a tener la oportunidad de abrirlo. |

Al ejecutar cada prueba, anotá la versión probada, el resultado observado y si pasó, falló o quedó pendiente. La evidencia puede ser la salida de una prueba automática o una observación concreta del playtest. Si el cambio toca un comportamiento existente, repetí también el escenario que podría haberse roto. Tras una corrección, registrá el nuevo resultado.

## Plantilla para una spec

```markdown
# [Cambio observable]

Estado: Borrador
Responsable: [nombre o usuario]
Referencias: [secciones del producto, decisiones y specs relacionadas]

## Objetivo y alcance
[Qué cambia para el jugador, dónde empieza y termina, qué queda fuera.]

## Comportamiento
[Estado inicial, acción, transición y señales. Incluir intentos inválidos o repetidos cuando apliquen.]

## Impacto técnico y dependencias
[Responsabilidad del servidor y del cliente, contratos afectados, escena o recursos necesarios.]

## Criterios de aceptación
- CA-01. Dado […], cuando […], entonces […].

## Pruebas y resultados
| Criterio | Método y preparación | Acción | Esperado | Observado, versión y resultado |
|---|---|---|---|---|
| CA-01 | […] | […] | […] | Pendiente de ejecución |

## Preguntas abiertas
[Pregunta, responsable e impacto sobre la aprobación. Indicar si están resueltas.]

## Aprobación
[Quién aprobó, fecha y alcance de la decisión.]
```
