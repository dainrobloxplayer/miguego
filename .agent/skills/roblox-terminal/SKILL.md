---
name: roblox-terminal
description: Usar para construir o revisar la terminal en Studio, organizar objetos y colisiones, incorporar assets, compilar con Rojo o investigar problemas de rendimiento de la escena.
---

# Escena y sincronización

1. Leé la spec de la escena, default.project.json y el procedimiento de arranque en README.md. Identificá qué instancias declara Rojo y dónde se conserva cada cambio visual al reconstruir. Si falta una fuente durable para un asset, resolvé su ubicación antes de darlo por integrado.
2. Construí primero el recorrido con volúmenes simples. En primera persona, comprobá la aparición sobre piso firme, ambos pasos alrededor de la boletería, la visibilidad de la palanca y las colisiones en esquinas. Verificá que el enemigo pueda atravesar los mismos cuellos de botella previstos por la spec.
3. Al integrar un modelo revisá escala, pivote, orientación, anclaje y colisión. Separá la geometría decorativa del volumen que determina el movimiento del gusano. Comprobá en Play que la animación conserve la orientación del personaje.
4. Compilá con la versión de Rojo declarada en rokit.toml hacia un lugar de prueba. Abrí esa compilación en Studio para comprobar qué recibe alguien que empieza desde cero.
5. Si hay tirones, repetí el mismo recorrido con los mismos efectos. Contrastá tiempos de cuadro y memoria antes y después de un cambio concreto. Registrá el dispositivo y distinguí la emulación de pantalla de una medición en hardware móvil.
