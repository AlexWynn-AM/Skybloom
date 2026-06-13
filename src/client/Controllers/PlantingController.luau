--!strict
-- PlantingController: Handles bloom point interaction and planting UI

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local PlantingController = {}

local BloomPointConfig = require(ReplicatedStorage.Shared.Config.BloomPointConfig)
local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)

local INTERACT_RANGE = BloomPointConfig.PLANT_RANGE
local SWITCH_DETECT_RANGE = INTERACT_RANGE * 3 -- wider radius used to detect "can switch affinity"
local PROXIMITY_INTERVAL = 0.2 -- seconds between proximity classifications (~5x/sec; points don't move)
local proximityAccumulator = 0
local player: Player = nil :: any
local playerAffinity = ""
local isNearBloomPoint = false
local canSwitchAffinity = false -- true when all nearby same-affinity points are maxed
local promptGui: ScreenGui? = nil
local promptFrame: Frame? = nil
local promptLabel: TextLabel? = nil
local lastPlantTime = 0

local function createPromptUI(): (ScreenGui, Frame)
	local gui = Instance.new("ScreenGui")
	gui.Name = "PlantingPrompt"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = player.PlayerGui

	local frame = Instance.new("Frame")
	frame.Name = "PromptFrame"
	frame.Size = UDim2.fromOffset(220, 60)
	frame.Position = UDim2.new(0.5, 0, 0.75, 0)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	frame.BackgroundTransparency = 0.2
	frame.Visible = false
	frame.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 240, 150)
	stroke.Thickness = 2
	stroke.Transparency = 0.3
	stroke.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = "PromptText"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "[E] Plant Seed"
	label.TextColor3 = Color3.fromRGB(255, 240, 200)
	label.TextSize = 18
	label.Font = Enum.Font.GothamBold
	label.Parent = frame
	promptLabel = label

	return gui, frame
end

function PlantingController.Init(plr: Player)
	player = plr
end

function PlantingController.Start()
	local events = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Events")

	-- Create prompt UI
	promptGui, promptFrame = createPromptUI()

	-- Listen for affinity assignment
	events.AffinityAssigned.OnClientEvent:Connect(function(data: any)
		if data and data.affinity then
			playerAffinity = data.affinity

			-- Update prompt color to match affinity
			if promptFrame then
				local affinityData = AffinityConfig.GetAffinity(playerAffinity)
				if affinityData then
					local stroke = promptFrame:FindFirstChildOfClass("UIStroke")
					if stroke then
						stroke.Color = affinityData.color
					end
				end
			end
		end
	end)

	-- Proximity check loop — just detect if any bloom point is nearby.
	-- Throttled to ~5x/sec: bloom points are static, so a full per-frame tag scan is wasteful.
	RunService.Heartbeat:Connect(function(dt: number)
		proximityAccumulator += dt
		if proximityAccumulator < PROXIMITY_INTERVAL then
			return
		end
		proximityAccumulator = 0

		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not rootPart then
			isNearBloomPoint = false
			if promptFrame then
				promptFrame.Visible = false
			end
			return
		end

		isNearBloomPoint = false
		canSwitchAffinity = false

		local nearbyMatchTotal = 0
		local nearbyMatchMaxed = 0
		local nearbyOtherAvailable = false

		for _, marker in CollectionService:GetTagged("BloomPoint") do
			if not marker:IsA("BasePart") then
				continue
			end
			local dist = (rootPart.Position - marker.Position).Magnitude
			if dist >= SWITCH_DETECT_RANGE then -- wider check for switch detection
				continue
			end

			local accepted = marker:GetAttribute("AcceptedAffinity") :: string?
			local currentBloom = marker:GetAttribute("CurrentBloom") :: number? or 0
			local isMaxed = currentBloom >= BloomPointConfig.DEFAULT_MAX_BLOOM

			if accepted == "Any" or accepted == playerAffinity then
				if dist < INTERACT_RANGE then
					nearbyMatchTotal += 1
					if isMaxed then
						nearbyMatchMaxed += 1
					else
						isNearBloomPoint = true
					end
				end
			else
				if not isMaxed then
					nearbyOtherAvailable = true
				end
			end
		end

		-- If all nearby same-affinity points are maxed and there are other affinities available
		if nearbyMatchTotal > 0 and nearbyMatchMaxed >= nearbyMatchTotal and nearbyOtherAvailable then
			canSwitchAffinity = true
		end

		if promptFrame and promptLabel then
			if isNearBloomPoint then
				promptLabel.Text = "[E] Plant Seed"
				promptFrame.Visible = true
			elseif canSwitchAffinity then
				promptLabel.Text = "[T] Switch Affinity"
				promptFrame.Visible = true
			else
				promptFrame.Visible = false
			end
		end
	end)

	-- Plant on E key, switch affinity on T key
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		-- Only [E] plants — the prompt advertises [E], so accepting [F] too was an
		-- undocumented second bind (and a double-plant hazard). Keep it to [E].
		if input.KeyCode == Enum.KeyCode.E then
			if isNearBloomPoint then
				local now = tick()
				if now - lastPlantTime < BloomPointConfig.PLANT_COOLDOWN then
					return
				end
				lastPlantTime = now
				events.PlantSeed:FireServer("")
			end
		elseif input.KeyCode == Enum.KeyCode.T then
			if canSwitchAffinity then
				events.CycleAffinity:FireServer()
			end
		end
	end)

	-- Request affinity on join
	events.RequestAffinity:FireServer()
end

return PlantingController
