--!strict
-- BloomService: Validates and applies seed planting actions
-- The core gameplay action handler

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local BloomService = {}

local BloomPointConfig = require(ReplicatedStorage.Shared.Config.BloomPointConfig)
local BloomMath = require(ReplicatedStorage.Shared.Modules.BloomMath)

local PlayerDataService: any = nil
local WorldStateService: any = nil
local AffinityService: any = nil
local IslandUnlockService: any = nil
local BloomTogetherService: any = nil
local AffinityConfig: any = nil

-- Cooldown tracking per player (not per bloom point — server picks the next point)
local plantCooldowns: { [number]: number } = {} -- userId -> last plant timestamp

-- Track which bloom point index each player should plant at next on each island
local playerBloomIndex: { [string]: number } = {} -- "userId_islandId" -> index

function BloomService.Init()
	local Services = ServerScriptService.Server.Services
	PlayerDataService = require(Services.PlayerDataService)
	WorldStateService = require(Services.WorldStateService)
	AffinityService = require(Services.AffinityService)
	IslandUnlockService = require(Services.IslandUnlockService)
	BloomTogetherService = require(Services.BloomTogetherService)
	AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)
end

function BloomService.Start()
	local events = ReplicatedStorage.Remotes.Events

	events.PlantSeed.OnServerEvent:Connect(function(player: Player, bloomPointId: string)
		BloomService.HandlePlant(player, bloomPointId)
	end)
end

function BloomService.HandlePlant(player: Player, _requestedBloomPointId: string)
	local events = ReplicatedStorage.Remotes.Events

	-- 1. Validate player data exists
	local data = PlayerDataService.GetData(player)
	if not data then
		return
	end

	-- 2. Validate affinity assigned
	local affinity = AffinityService.GetAffinity(player)
	if affinity == "" then
		return
	end

	-- 3. Check global plant cooldown for this player (os.clock is monotonic, unlike tick)
	local now = os.clock()
	if plantCooldowns[player.UserId] and (now - plantCooldowns[player.UserId]) < BloomPointConfig.PLANT_COOLDOWN then
		return
	end

	-- 4. Validate player position
	local character = player.Character
	if not character then
		return
	end
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not rootPart then
		return
	end

	-- 5. Gather all plantable bloom points in range, sorted by distance
	local candidates = {}
	for _, marker in CollectionService:GetTagged("BloomPoint") do
		if not marker:IsA("BasePart") then
			continue
		end

		local dist = (rootPart.Position - marker.Position).Magnitude
		if dist > BloomPointConfig.PLANT_RANGE then
			continue
		end

		-- Enforce biome progression: locked biomes cannot be bloomed.
		local biome = marker:GetAttribute("Biome") :: string?
		if biome and not WorldStateService.IsBiomeUnlocked(biome) then
			continue
		end

		local acceptedAffinity = marker:GetAttribute("AcceptedAffinity") :: string
		if acceptedAffinity ~= "Any" and acceptedAffinity ~= affinity then
			continue
		end

		local currentBloom = marker:GetAttribute("CurrentBloom") :: number? or 0
		if currentBloom >= BloomPointConfig.DEFAULT_MAX_BLOOM then
			continue
		end

		table.insert(candidates, { marker = marker, dist = dist })
	end

	if #candidates == 0 then
		return
	end

	-- Sort by distance so cycling is spatial
	table.sort(candidates, function(a, b)
		return a.dist < b.dist
	end)

	-- 6. Pick the next bloom point in the cycle for this island
	local islandId = (candidates[1].marker :: BasePart):GetAttribute("IslandId") :: string
	local cycleKey = player.UserId .. "_" .. islandId
	local idx = (playerBloomIndex[cycleKey] or 0) % #candidates + 1
	playerBloomIndex[cycleKey] = idx

	local bloomPoint = candidates[idx].marker :: BasePart
	local bloomPointId = bloomPoint:GetAttribute("BloomPointId") :: string

	-- 7. Check player has enough essence
	local cost = BloomPointConfig.BASE_PLANT_COST
	if data.essence < cost then
		return
	end

	-- 8. Apply! Deduct essence
	data.essence -= cost
	data.totalEssencePlanted += cost

	-- 9. Apply bloom to world state — the returned value is the single source of truth.
	-- Cooperating with other affinities nearby (Bloom Together) scales the bloom gained.
	local multiplier = BloomTogetherService.GetMultiplier(player)
	local bloomAmount = math.round(BloomPointConfig.BASE_PLANT_AMOUNT * multiplier)
	local success, clampedBloom = WorldStateService.AddBloom(islandId, bloomPointId, affinity, bloomAmount)

	if not success then
		data.essence += cost
		data.totalEssencePlanted -= cost
		return
	end

	-- 10. Mirror the authoritative bloom value onto the marker attribute and visual
	bloomPoint:SetAttribute("CurrentBloom", clampedBloom)

	local bloomPercent = clampedBloom / BloomPointConfig.DEFAULT_MAX_BLOOM
	local affinityData = AffinityConfig.GetAffinity(affinity)
	local bloomColor = if affinityData then affinityData.color else Color3.fromRGB(200, 200, 200)

	-- Store base Y on first plant
	local baseY = bloomPoint:GetAttribute("BaseY") :: number?
	if not baseY then
		baseY = bloomPoint.Position.Y
		bloomPoint:SetAttribute("BaseY", baseY)
	end

	-- Stage 1 (0-25%): small glowing mound
	-- Stage 2 (25-50%): medium structure with a sprout
	-- Stage 3 (50-75%): tall structure with secondary growths
	-- Stage 4 (75-100%): full bloom with crown piece
	local stage = math.clamp(math.ceil(bloomPercent * 4), 1, 4)
	local prevStage = bloomPoint:GetAttribute("BloomStage") :: number? or 0
	bloomPoint:SetAttribute("BloomStage", stage)

	-- Update the base marker
	bloomPoint.Color = bloomColor
	bloomPoint.Material = Enum.Material.Neon
	bloomPoint.Transparency = 0.3 - (bloomPercent * 0.3) -- 0.3 -> 0 (fully opaque)
	local baseWidth = 3 + bloomPercent * 4
	local baseHeight = 1 + bloomPercent * 3
	bloomPoint.Size = Vector3.new(baseWidth, baseHeight, baseWidth)
	bloomPoint.Position = Vector3.new(bloomPoint.Position.X, baseY + baseHeight / 2, bloomPoint.Position.Z)

	-- Add growth parts at stage transitions
	if stage > prevStage then
		local bpPos = Vector3.new(bloomPoint.Position.X, baseY, bloomPoint.Position.Z)

		if stage >= 2 and not bloomPoint:FindFirstChild("Sprout") then
			local sprout = Instance.new("Part")
			sprout.Name = "Sprout"
			sprout.Shape = Enum.PartType.Cylinder
			sprout.Size = Vector3.new(8, 2, 2)
			sprout.CFrame = CFrame.new(bpPos + Vector3.new(0, 5, 0)) * CFrame.Angles(0, 0, math.rad(90))
			sprout.Anchored = true
			sprout.CanCollide = false
			sprout.Material = Enum.Material.Neon
			sprout.Color = bloomColor
			sprout.Transparency = 0.2
			sprout.Parent = bloomPoint
		end

		if stage >= 3 and not bloomPoint:FindFirstChild("Branch1") then
			for i = 1, 3 do
				local branch = Instance.new("Part")
				branch.Name = "Branch" .. i
				local angle = (i / 3) * math.pi * 2
				local offX = math.cos(angle) * 3
				local offZ = math.sin(angle) * 3
				branch.Size = Vector3.new(1.5, 6, 1.5)
				branch.Position = bpPos + Vector3.new(offX, 4, offZ)
				branch.Anchored = true
				branch.CanCollide = false
				branch.Material = Enum.Material.Neon
				branch.Color = bloomColor
				branch.Transparency = 0.3
				branch.Parent = bloomPoint
			end
		end

		if stage >= 4 and not bloomPoint:FindFirstChild("Crown") then
			local crown = Instance.new("Part")
			crown.Name = "Crown"
			crown.Shape = Enum.PartType.Ball
			crown.Size = Vector3.new(8, 8, 8)
			crown.Position = bpPos + Vector3.new(0, 10, 0)
			crown.Anchored = true
			crown.CanCollide = false
			crown.Material = Enum.Material.Neon
			crown.Color = bloomColor
			crown.Transparency = 0.3
			crown.Parent = bloomPoint

			local light = Instance.new("PointLight")
			light.Color = bloomColor
			light.Brightness = 2
			light.Range = 30
			light.Parent = crown
		end
	end

	-- 11. Track contribution
	data.bloomContributions[islandId] = (data.bloomContributions[islandId] or 0) + bloomAmount

	-- 12. Set cooldown
	plantCooldowns[player.UserId] = now

	-- 13. Notify all clients of bloom change
	events.BloomStateUpdated:FireAllClients({
		islandId = islandId,
		bloomPointId = bloomPointId,
		newBloom = clampedBloom,
		affinity = affinity,
		planterUserId = player.UserId,
		islandBloomPercent = WorldStateService.GetIslandBloomPercent(islandId),
	})

	-- 14. Notify planting player of essence change
	events.EssenceUpdated:FireClient(player, { newAmount = data.essence })

	-- 15. Check island unlock conditions
	IslandUnlockService.CheckUnlocks()

	-- 16. Track first-time gardener (flag is robust to cost changes across sessions)
	if not data.hasGardened then
		data.hasGardened = true
		WorldStateService.TrackGardener(player.UserId)
	end
end

return BloomService
