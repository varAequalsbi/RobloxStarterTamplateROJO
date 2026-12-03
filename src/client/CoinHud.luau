--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StateNames = require(ReplicatedStorage.Shared.StateNames)

local CoinHud = {}
local started = false
local gui: ScreenGui? = nil
local balanceConnection: RBXScriptConnection? = nil
local feedbackTask: thread? = nil

function CoinHud.Stop()
	started = false
	if balanceConnection then balanceConnection:Disconnect(); balanceConnection = nil end
	if feedbackTask then task.cancel(feedbackTask); feedbackTask = nil end
	if gui then gui:Destroy(); gui = nil end
end

function CoinHud.Start(instruction: string)
	if started then return end
	started = true
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	if not started then return end
	local screen = Instance.new("ScreenGui")
	screen.Name = "CoinHud"
	screen.ResetOnSpawn = false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui = screen
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Position = UDim2.fromOffset(16, 16)
	panel.Size = UDim2.new(1, -32, 0, 138)
	panel.BackgroundColor3 = Color3.fromRGB(24, 30, 40)
	panel.BorderSizePixel = 0
	panel.Parent = screen
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(360, 138)
	constraint.Parent = panel
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = panel
	local function label(name: string, y: number, height: number, size: number): TextLabel
		local text = Instance.new("TextLabel")
		text.Name = name
		text.BackgroundTransparency = 1
		text.Position = UDim2.fromOffset(14, y)
		text.Size = UDim2.new(1, -28, 0, height)
		text.Font = Enum.Font.GothamMedium
		text.TextSize = size
		text.TextColor3 = Color3.fromRGB(245, 247, 250)
		text.TextXAlignment = Enum.TextXAlignment.Left
		text.TextWrapped = true
		text.Parent = panel
		return text
	end
	local balanceLabel = label("Balance", 8, 32, 24)
	local instructionLabel = label("Instruction", 44, 50, 16)
	instructionLabel.Text = instruction
	local feedbackLabel = label("RewardFeedback", 104, 24, 16)
	feedbackLabel.TextColor3 = Color3.fromRGB(130, 235, 170)
	feedbackLabel.Text = ""
	local previous: number? = nil
	local function update()
		local value = player:GetAttribute(StateNames.CoinsAttribute)
		if typeof(value) ~= "number" then
			balanceLabel.Text = "Coins: ..."
			previous = nil
			return
		end
		balanceLabel.Text = string.format("Coins: %d", value)
		local old = previous
		previous = value
		if old ~= nil and value > old then
			feedbackLabel.Text = string.format("+%d coins", value - old)
			if feedbackTask then task.cancel(feedbackTask) end
			feedbackTask = task.delay(1, function()
				feedbackTask = nil
				feedbackLabel.Text = ""
			end)
		end
	end
	-- Subscribe before reading to handle both early and late replication.
	balanceConnection = player:GetAttributeChangedSignal(StateNames.CoinsAttribute):Connect(update)
	update()
	screen.Parent = playerGui
end

return CoinHud
