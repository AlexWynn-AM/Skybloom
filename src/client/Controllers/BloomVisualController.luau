--!strict
-- BloomVisualController: Transforms island visuals based on bloom percentage
-- The core visual magic — gray barren world transforms to vivid life

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local BloomVisualController = {}

local BloomMath = require(ReplicatedStorage.Shared.Modules.BloomMath)

-- Cache island models for fast lookup
local islandModels: { [string]: Model } = {}
local TWEEN_DURATION = 1.5

local function cacheIslands()
	local worldFolder = workspace:FindFirstChild("World")
	if not worldFolder then
		return
	end

	for _, child in worldFolder:GetChildren() do
		if child:IsA("Model") and child:GetAttribute("IslandId") then
			islandModels[child:GetAttribute("IslandId")] = child
		end
	end
end

-- Apply visual bloom to a single island based on its bloom percentage
local function updateIslandVisuals(islandId: string, bloomPercent: number)
	local islandModel = islandModels[islandId]
	if not islandModel then
		return
	end

	local stage = BloomMath.getVisualStage(bloomPercent)
	local t = BloomMath.visualIntensity(bloomPercent)

	for _, descendant in islandModel:GetDescendants() do
		if not descendant:IsA("BasePart") then
			continue
		end

		-- Color transition: gray → vivid
		local vividColor = descendant:GetAttribute("BiomeColor") :: Color3?
		if vividColor then
			local targetColor = BloomMath.getBloomColor(vividColor, bloomPercent)
			TweenService:Create(descendant, TweenInfo.new(TWEEN_DURATION, Enum.EasingStyle.Quad), {
				Color = targetColor,
			}):Play()
		end

		-- Growth stage visibility
		local growthStage = descendant:GetAttribute("GrowthStage") :: number?
		if growthStage then
			local shouldShow = stage >= growthStage
			local targetTransparency = if shouldShow then 0 else 1

			if descendant.Transparency ~= targetTransparency then
				TweenService:Create(descendant, TweenInfo.new(TWEEN_DURATION, Enum.EasingStyle.Quad), {
					Transparency = targetTransparency,
				}):Play()

				-- Also toggle collision for gameplay-relevant growth
				if descendant.CanCollide ~= shouldShow and not descendant:GetAttribute("BloomPointId") then
					descendant.CanCollide = shouldShow
				end
			end
		end
	end
end

function BloomVisualController.Init(_player: Player)
	-- Nothing to init
end

function BloomVisualController.Start()
	local events = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Events")

	-- Wait for world to load
	local worldFolder = workspace:WaitForChild("World", 30)
	if not worldFolder then
		warn("[BloomVisualController] World folder not found")
		return
	end

	-- Cache islands
	task.wait(1) -- Brief delay for streaming to load nearby islands
	cacheIslands()

	-- Also cache as new islands stream in
	worldFolder.ChildAdded:Connect(function(child)
		if child:IsA("Model") and child:GetAttribute("IslandId") then
			islandModels[child:GetAttribute("IslandId")] = child
		end
	end)

	-- Listen for individual bloom updates
	events.BloomStateUpdated.OnClientEvent:Connect(function(data: any)
		local islandId = data.islandId
		local bloomPercent = data.islandBloomPercent or 0
		updateIslandVisuals(islandId, bloomPercent)
	end)

	-- Listen for bulk state sync (on join)
	events.BloomStateBulk.OnClientEvent:Connect(function(worldState: any)
		if worldState and worldState.islands then
			for islandId, island in worldState.islands do
				local bloomPercent = BloomMath.calculateBloomPercent(island.totalBloom, island.maxBloom)
				updateIslandVisuals(islandId, bloomPercent)
			end
		end
	end)

	-- Request initial state
	local functions = ReplicatedStorage.Remotes.Functions
	local success, worldState = pcall(function()
		return functions.GetWorldState:InvokeServer()
	end)

	if success and worldState and worldState.islands then
		for islandId, island in worldState.islands do
			local bloomPercent = BloomMath.calculateBloomPercent(island.totalBloom, island.maxBloom)
			updateIslandVisuals(islandId, bloomPercent)
		end
	end
end

return BloomVisualController
