# El último bondi

Prototipo de un juego de terror para un solo jugador en una terminal argentina. La primera escena transcurre en la sala de espera y los pasillos hacia el Andén 2.

## Compilar y abrir en Roblox Studio

Desde la raíz del repositorio, con Roblox Studio y el plugin de Rojo instalados, comprobá que `rojo --version` muestre **7.7.1**, la versión declarada en [rokit.toml](rokit.toml). Si usás Rokit y todavía no instalaste las herramientas del proyecto, ejecutá `rokit install`.

En PowerShell, compilá el lugar en la carpeta temporal de Windows:

```powershell
$lugar = Join-Path ([System.IO.Path]::GetTempPath()) "El-ultimo-bondi.rbxlx"
rojo build -o $lugar
Write-Output $lugar
```

Abrí el archivo de la ruta que devuelve el comando desde Roblox Studio. Para sincronizar los cambios locales, ejecutá desde la raíz:

```powershell
rojo serve
```

En Studio, abrí el plugin de Rojo y elegí **Connect** con la dirección que muestra el servidor. En Explorer vas a encontrar `ServerScriptService.Server`, `ReplicatedStorage.Shared` y `StarterPlayer.StarterPlayerScripts.Client`, que contiene `EnemyFeedback`.

Para sincronizar sobre un lugar existente como `Place1`, revisá las apariciones en Explorer antes de iniciar Play. Si sigue habilitado el `Workspace.SpawnLocation` provisional de la plantilla, desmarcá su propiedad **Enabled** y guardá ese lugar si vas a volver a usarlo. Rojo conserva ese objeto preexistente al sincronizar. El único punto habilitado debe ser `Workspace.Terminal.SalaDeEspera.Aparicion`. La compilación limpia ya incluye únicamente ese punto.

Con **Play** aparecés en primera persona en la sala de espera. Seguí el cartel del Andén 2, recorré ambos pasillos alrededor de la boletería y buscá la palanca junto al portón cerrado. Al cruzar la zona frente a la palanca empieza la persecución. Si el gusano te captura, volvés frente al portón y podés cruzar la zona para reintentar. Cuando tose, elegí por dónde volver. Cuando se detiene a jadear y el indicador dice «Habilitada», acercate y bajá la palanca. Cruzá el andén y pisá el escalón del bondi para terminar. El anuncio se sintetiza en español con el servicio de voz de Roblox. La señalización funciona con el audio silenciado.

La escena se reconstruye desde [terminal.model.json](src/scene/terminal.model.json). Para comprobar los recorridos y el anuncio en Studio, seguí las pruebas del [spec 02](specs/02-llegada-a-la-terminal-en-primera-persona.md).
