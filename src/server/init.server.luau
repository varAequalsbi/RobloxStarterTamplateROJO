--!strict
local CurrencyService = require(script.CurrencyService)
local PracticeStation = require(script.Demo.PracticeStation)

CurrencyService.Start()
PracticeStation.Start()

script.Destroying:Connect(function()
	PracticeStation.Stop()
	CurrencyService.Stop()
end)
