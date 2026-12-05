# El último bondi

Prototipo de un juego de terror para un solo jugador en una terminal argentina. La escena de prueba tiene un piso despejado, un punto de aparición verde y un enemigo provisional.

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

Con **Play**, aparecés sobre el piso de prueba. Corré cerca del enemigo sin dejar que te alcance para ver cómo te persigue, se detiene a descansar y vuelve a seguirte. Si te golpea, perdés salud, ves un destello rojo y recibís un empujón.
