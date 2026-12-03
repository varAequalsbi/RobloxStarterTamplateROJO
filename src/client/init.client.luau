--!strict
local CoinHud = require(script.CoinHud)

CoinHud.Start("Walk to the Practice Station and use its prompt to earn coins.")
script.Destroying:Connect(CoinHud.Stop)
