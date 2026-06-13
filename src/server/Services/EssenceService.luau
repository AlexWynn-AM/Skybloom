--!strict
-- EssenceService: Manages essence orb spawning and collection
-- Orbs spawn at marked positions, respawn on a timer after collection

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local EssenceService = {}

local COLLECT_RANGE = 10 -- studs
local COLLECTION_TAG = "EssenceOrb"

local PlayerDataService: any = nil

-- Track active orbs and respawn timers
local activeOrbs: { [string]: BasePart } = {}
local respawnTimers: { [string]: boolean } = {} -- spawnId -> pending respawn
local collectDebounce: { [string]: boolean } = {} -- "userId_orbId" -> debounce

function EssenceService.Init()
	PlayerDataService = require(ServerScriptService.Server.Services.PlayerDataService)
end

function EssenceService.Start()
	local events = ReplicatedStorage.Remotes.Events

	-- Spawn initial orbs at all spawn positions
	for _, spawnMarker in CollectionService:GetTagged("EssenceSpawn") do
		EssenceService.SpawnOrb(spawnMarker)
	end

	-- Handle collection requests from clients
	events.CollectEssence.OnServerEvent:Connect(function(player: Player, orbId: string)
		EssenceService.HandleCollect(player, orbId)
	end)

	print("[EssenceService] Spawned", #CollectionService:GetTagged("EssenceSpawn"), "essence orbs")
end

function EssenceService.SpawnOrb(spawnMarker: BasePart)
	local spawnId = spawnMarker:GetAttribute("EssenceSpawnId") :: string
	if not spawnId then
		return
	end

	-- Don't double-spawn
	if activeOrbs[spawnId] then
		return
	end

	-- The world container is built by WorldBuilder under a pcall; if that failed,
	-- there is nowhere to parent orbs, so bail rather than throw.
	local worldFolder = workspace:FindFirstChild("World")
	if not worldFolder then
		warn("[EssenceService] workspace.World missing; cannot spawn orb", spawnId)
		return
	end

	-- Create the visible orb
	local orb = Instance.new("Part")
	orb.Name = spawnId
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(2, 2, 2)
	orb.CFrame = spawnMarker.CFrame
	orb.Anchored = true
	orb.CanCollide = false
	orb.Material = Enum.Material.Neon
	orb.Color = Color3.fromRGB(255, 240, 150)
	orb.CastShadow = false

	orb:SetAttribute("EssenceOrbId", spawnId)
	orb:SetAttribute("EssenceValue", spawnMarker:GetAttribute("EssenceValue") or 5)
	orb:SetAttribute("SpawnId", spawnId)

	-- Add a point light for glow
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 240, 150)
	light.Brightness = 0.8
	light.Range = 12
	light.Parent = orb

	CollectionService:AddTag(orb, COLLECTION_TAG)
	orb.Parent = worldFolder

	activeOrbs[spawnId] = orb

	-- Notify clients
	local events = ReplicatedStorage.Remotes.Events
	events.EssenceOrbSpawned:FireAllClients({
		orbId = spawnId,
		position = orb.Position,
		value = orb:GetAttribute("EssenceValue"),
	})
end

function EssenceService.HandleCollect(player: Player, orbId: string)
	-- Debounce
	local debounceKey = player.UserId .. "_" .. orbId
	if collectDebounce[debounceKey] then
		return
	end
	collectDebounce[debounceKey] = true
	task.delay(0.5, function()
		collectDebounce[debounceKey] = nil
	end)

	-- Find the orb
	local orb = activeOrbs[orbId]
	if not orb then
		return
	end

	-- Validate proximity
	local character = player.Character
	if not character then
		return
	end
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not rootPart then
		return
	end

	local distance = (rootPart.Position - orb.Position).Magnitude
	if distance > COLLECT_RANGE then
		return
	end

	-- Get player data
	local data = PlayerDataService.GetData(player)
	if not data then
		return
	end

	-- Award essence
	local value = orb:GetAttribute("EssenceValue") :: number? or 5
	data.essence += value

	-- Remove orb
	local spawnId = orb:GetAttribute("SpawnId") :: string
	orb:Destroy()
	activeOrbs[orbId] = nil

	-- Notify clients
	local events = ReplicatedStorage.Remotes.Events
	events.EssenceOrbCollected:FireAllClients({ orbId = orbId, collectorUserId = player.UserId })
	events.EssenceUpdated:FireClient(player, { newAmount = data.essence })

	-- Schedule respawn
	if spawnId and not respawnTimers[spawnId] then
		respawnTimers[spawnId] = true

		-- Find the spawn marker
		local spawnMarker: BasePart? = nil
		for _, marker in CollectionService:GetTagged("EssenceSpawn") do
			if marker:GetAttribute("EssenceSpawnId") == spawnId then
				spawnMarker = marker :: BasePart
				break
			end
		end

		if spawnMarker then
			local respawnTime = (spawnMarker:GetAttribute("RespawnTime") :: number?) or 20
			task.delay(respawnTime, function()
				respawnTimers[spawnId] = nil
				if spawnMarker and spawnMarker.Parent then
					EssenceService.SpawnOrb(spawnMarker)
				end
			end)
		end
	end
end

return EssenceService
