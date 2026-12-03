--!strict
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Config = require(script.Parent.Parent.GameplayConfig)
local CurrencyService = require(script.Parent.Parent.CurrencyService)

local PracticeStation = {}
local nextAllowed: { [Player]: number } = {}
local connections: { RBXScriptConnection } = {}
local started = false
local activePrompt: ProximityPrompt? = nil

function PracticeStation.Start()
	if started then return end
	assert(Config.PracticeCooldownSeconds > 0 and Config.PracticeCooldownSeconds < math.huge)
	assert(Config.PracticeDistance > 0 and Config.PracticeDistance < math.huge)
	assert(Config.PracticeReward > 0 and Config.PracticeReward % 1 == 0 and Config.PracticeReward <= Config.MaxCoins)
	local demo = Workspace:FindFirstChild("Demo")
	assert(demo, "Missing Workspace.Demo; rebuild the local place")
	local station = demo:FindFirstChild("PracticeStation")
	assert(station and station:IsA("BasePart"), "Missing demo PracticeStation")
	local prompt = station:FindFirstChild("PracticePrompt")
	assert(prompt and prompt:IsA("ProximityPrompt"), "Missing PracticePrompt")
	prompt.MaxActivationDistance = Config.PracticeDistance
	prompt.ActionText = string.format("Practice (+%d coins)", Config.PracticeReward)
	prompt.HoldDuration = 0 -- Instant input; server cooldown is the timing authority.
	activePrompt = prompt
	started = true
	prompt.Enabled = true
	table.insert(connections, prompt.Triggered:Connect(function(player: Player)
		if not started or not prompt.Enabled or player.Parent ~= Players then return end
		if not station:IsDescendantOf(Workspace) or prompt.Parent ~= station then return end
		local character = player.Character
		if not character or not character:IsDescendantOf(Workspace) then return end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then return end
		local distance = (root.Position - station.Position).Magnitude
		if distance ~= distance or distance > Config.PracticeDistance then return end
		local now = os.clock()
		if now < (nextAllowed[player] or 0) then return end
		-- Reserve before awarding. Neither this handler nor Award yields, so overlapping
		-- events cannot pass the same player's cooldown before it has been committed.
		nextAllowed[player] = now + Config.PracticeCooldownSeconds
		if not CurrencyService.Award(player, Config.PracticeReward) then
			nextAllowed[player] = nil
		end
	end))
	table.insert(connections, Players.PlayerRemoving:Connect(function(player: Player)
		nextAllowed[player] = nil
	end))
end

function PracticeStation.Stop()
	started = false
	if activePrompt then activePrompt.Enabled = false end
	activePrompt = nil
	for _, connection in connections do connection:Disconnect() end
	table.clear(connections)
	table.clear(nextAllowed)
end

return PracticeStation
