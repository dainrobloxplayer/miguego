--!strict
local terminal = workspace:WaitForChild("Terminal")
local gui = Instance.new("ScreenGui")
gui.Name = "CierrePartida"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local title = Instance.new("TextLabel")
title.Size = UDim2.fromScale(1,1)
title.BackgroundColor3 = Color3.fromRGB(17,24,26)
title.TextColor3 = Color3.fromRGB(241,208,156)
title.Font = Enum.Font.GothamMedium
title.TextSize = 32
title.Text = "El último bondi\nFin de la partida"
title.Parent = gui
local function update()
	gui.Enabled = terminal:GetAttribute("Fase") == "Terminada"
end
terminal:GetAttributeChangedSignal("Fase"):Connect(update)
update()
