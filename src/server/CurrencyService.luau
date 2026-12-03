--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.GameplayConfig)
local StateNames = require(ReplicatedStorage.Shared.StateNames)

local CurrencyService = {}
local balances: { [Player]: number } = {}
local connections: { RBXScriptConnection } = {}
local started = false

local function validInteger(value: number): boolean
	return typeof(value) == "number" and value == value and value >= 0
		and value <= Config.MaxCoins and value % 1 == 0
end

local function addPlayer(player: Player)
	if balances[player] ~= nil or player.Parent ~= Players then
		return
	end
	balances[player] = Config.InitialCoins
	player:SetAttribute(StateNames.CoinsAttribute, Config.InitialCoins)
end

function CurrencyService.GetBalance(player: Player): number?
	return balances[player]
end

-- Server-only, positive integer awards. No yields between validation and commit.
function CurrencyService.Award(player: Player, amount: number): boolean
	local balance = balances[player]
	if not started or player.Parent ~= Players or balance == nil then
		return false
	end
	if not validInteger(amount) or amount <= 0 or balance > Config.MaxCoins - amount then
		return false
	end
	local nextBalance = balance + amount
	balances[player] = nextBalance
	player:SetAttribute(StateNames.CoinsAttribute, nextBalance)
	return true
end

function CurrencyService.Start()
	if started then return end
	assert(validInteger(Config.InitialCoins), "InitialCoins must be a bounded non-negative integer")
	started = true
	table.insert(connections, Players.PlayerAdded:Connect(addPlayer))
	table.insert(connections, Players.PlayerRemoving:Connect(function(player: Player)
		balances[player] = nil
	end))
	for _, player in Players:GetPlayers() do addPlayer(player) end
end

function CurrencyService.Stop()
	if not started then return end
	started = false
	for _, connection in connections do connection:Disconnect() end
	table.clear(connections)
	for player in balances do player:SetAttribute(StateNames.CoinsAttribute, nil) end
	table.clear(balances)
end

return CurrencyService
