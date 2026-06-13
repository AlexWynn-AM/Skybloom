--!strict
-- HUDController: Main game HUD — essence count, affinity icon, bloom progress, notifications

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local HUDController = {}

local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)

local player: Player = nil :: any
local essence = 0
local affinity = ""

-- UI references
local screenGui: ScreenGui = nil :: any
local essenceLabel: TextLabel = nil :: any
local affinityLabel: TextLabel = nil :: any
local notificationFrame: Frame = nil :: any

local THEME = {
	Background = Color3.fromRGB(15, 15, 25),
	Panel = Color3.fromRGB(25, 25, 40),
	Text = Color3.fromRGB(240, 240, 245),
	TextMuted = Color3.fromRGB(160, 160, 170),
	Accent = Color3.fromRGB(255, 240, 150),
}

local function createHUD()
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SkybloomHUD"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = player.PlayerGui

	-- Top-left stats panel
	local statsPanel = Instance.new("Frame")
	statsPanel.Name = "StatsPanel"
	statsPanel.Size = UDim2.fromOffset(200, 70)
	statsPanel.Position = UDim2.fromOffset(12, 12)
	statsPanel.BackgroundColor3 = THEME.Panel
	statsPanel.BackgroundTransparency = 0.3
	statsPanel.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = statsPanel

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingTop = UDim.new(0, 8)
	padding.Parent = statsPanel

	-- Essence count
	essenceLabel = Instance.new("TextLabel")
	essenceLabel.Name = "EssenceLabel"
	essenceLabel.Size = UDim2.new(1, -12, 0, 28)
	essenceLabel.Position = UDim2.fromOffset(0, 0)
	essenceLabel.BackgroundTransparency = 1
	essenceLabel.Text = "✦ 0 Essence"
	essenceLabel.TextColor3 = THEME.Accent
	essenceLabel.TextSize = 20
	essenceLabel.Font = Enum.Font.GothamBold
	essenceLabel.TextXAlignment = Enum.TextXAlignment.Left
	essenceLabel.Parent = statsPanel

	-- Affinity label
	affinityLabel = Instance.new("TextLabel")
	affinityLabel.Name = "AffinityLabel"
	affinityLabel.Size = UDim2.new(1, -12, 0, 22)
	affinityLabel.Position = UDim2.fromOffset(0, 30)
	affinityLabel.BackgroundTransparency = 1
	affinityLabel.Text = "Awaiting affinity..."
	affinityLabel.TextColor3 = THEME.TextMuted
	affinityLabel.TextSize = 14
	affinityLabel.Font = Enum.Font.Gotham
	affinityLabel.TextXAlignment = Enum.TextXAlignment.Left
	affinityLabel.Parent = statsPanel

	-- Notification area (bottom center)
	notificationFrame = Instance.new("Frame")
	notificationFrame.Name = "Notifications"
	notificationFrame.Size = UDim2.new(0, 400, 0, 200)
	notificationFrame.Position = UDim2.new(0.5, 0, 1, -20)
	notificationFrame.AnchorPoint = Vector2.new(0.5, 1)
	notificationFrame.BackgroundTransparency = 1
	notificationFrame.Parent = screenGui

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	listLayout.Padding = UDim.new(0, 6)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = notificationFrame
end

local MAX_NOTIFICATIONS = 3
local notificationCounter = 0

local function showNotification(text: string, color: Color3?, duration: number?)
	if not notificationFrame then
		return
	end

	local dur = duration or 3
	local col = color or THEME.Accent

	-- Remove oldest notifications if at cap. CanvasGroups are sorted by LayoutOrder,
	-- so the lowest LayoutOrder is the oldest.
	local toasts = {}
	for _, child in notificationFrame:GetChildren() do
		if child:IsA("CanvasGroup") then
			table.insert(toasts, child)
		end
	end
	table.sort(toasts, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	while #toasts >= MAX_NOTIFICATIONS do
		toasts[1]:Destroy()
		table.remove(toasts, 1)
	end

	notificationCounter += 1
	-- CanvasGroup (not Frame) so GroupTransparency can fade the toast and its children together.
	local toast = Instance.new("CanvasGroup")
	toast.Size = UDim2.fromOffset(380, 40)
	toast.BackgroundColor3 = THEME.Panel
	toast.BackgroundTransparency = 0.2
	toast.LayoutOrder = notificationCounter
	toast.Parent = notificationFrame

	local toastCorner = Instance.new("UICorner")
	toastCorner.CornerRadius = UDim.new(0, 8)
	toastCorner.Parent = toast

	local toastStroke = Instance.new("UIStroke")
	toastStroke.Color = col
	toastStroke.Thickness = 1.5
	toastStroke.Transparency = 0.5
	toastStroke.Parent = toast

	local toastLabel = Instance.new("TextLabel")
	toastLabel.Size = UDim2.fromScale(1, 1)
	toastLabel.BackgroundTransparency = 1
	toastLabel.Text = text
	toastLabel.TextColor3 = THEME.Text
	toastLabel.TextSize = 15
	toastLabel.Font = Enum.Font.GothamMedium
	toastLabel.Parent = toast

	-- Animate in (UIListLayout controls position; only the group fade is animated)
	toast.GroupTransparency = 1
	TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
		GroupTransparency = 0,
	}):Play()

	-- Fade out and destroy
	task.delay(dur, function()
		TweenService:Create(toast, TweenInfo.new(0.5), {
			GroupTransparency = 1,
		}):Play()
		task.wait(0.5)
		toast:Destroy()
	end)
end

local function updateEssenceDisplay()
	if essenceLabel then
		essenceLabel.Text = string.format("✦ %d Essence", essence)
	end
end

local function updateAffinityDisplay()
	if affinityLabel and affinity ~= "" then
		local affinityData = AffinityConfig.GetAffinity(affinity)
		if affinityData then
			affinityLabel.Text = affinityData.displayName .. " Gardener"
			affinityLabel.TextColor3 = affinityData.color
		end
	end
end

function HUDController.Init(plr: Player)
	player = plr
end

function HUDController.Start()
	createHUD()

	local events = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Events")

	-- Essence updates
	events.EssenceUpdated.OnClientEvent:Connect(function(data: any)
		if data and data.newAmount then
			essence = data.newAmount
			updateEssenceDisplay()
		end
	end)

	-- Affinity assignment / switch
	local hasHadAffinity = false
	events.AffinityAssigned.OnClientEvent:Connect(function(data: any)
		if data and data.affinity then
			local oldAffinity = affinity
			affinity = data.affinity
			updateAffinityDisplay()

			if hasHadAffinity then
				-- This is a switch — level-up moment!
				showNotification("AFFINITY EVOLVED!", Color3.fromRGB(255, 255, 255), 4)
				showNotification("Now channeling " .. affinity .. " energy!", AffinityConfig.GetColor(affinity), 5)
			else
				showNotification("You are a " .. affinity .. " Gardener!", AffinityConfig.GetColor(affinity), 5)
			end
			hasHadAffinity = true
		end
	end)

	-- Bloom notifications (only show at milestones, not every plant)
	local lastBloomNotifyTime = 0
	events.BloomStateUpdated.OnClientEvent:Connect(function(data: any)
		if data.planterUserId == player.UserId then
			local now = tick()
			if now - lastBloomNotifyTime > 5 then
				lastBloomNotifyTime = now
				showNotification("Seed planted! Bloom spreading...", AffinityConfig.GetColor(data.affinity or ""))
			end
		end
	end)

	-- Island unlock notifications
	events.IslandUnlocked.OnClientEvent:Connect(function(data: any)
		if data and data.biomeId then
			local biome = require(ReplicatedStorage.Shared.Config.BiomeConfig).GetBiome(data.biomeId)
			if biome then
				showNotification("NEW BIOME UNLOCKED: " .. biome.displayName, Color3.fromRGB(255, 220, 100), 6)
			end
		end
	end)

	-- Bloom Together notifications
	events.BloomTogetherTriggered.OnClientEvent:Connect(function(data: any)
		if data then
			showNotification("BLOOM TOGETHER! " .. data.multiplier .. "x bonus!", Color3.fromRGB(255, 200, 255), 4)
		end
	end)

	-- Load initial stats
	local functions = ReplicatedStorage.Remotes.Functions
	local success, stats = pcall(function()
		return functions.GetPlayerStats:InvokeServer()
	end)

	if success and stats then
		essence = stats.essence or 0
		affinity = stats.affinity or ""
		updateEssenceDisplay()
		updateAffinityDisplay()
	end
end

return HUDController
