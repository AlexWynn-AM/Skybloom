--!strict
-- AffinityService: Assigns element affinities to new players
-- Uses least-populated algorithm to keep affinities balanced

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")

local AffinityService = {}

local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)
local PlayerDataService: any = nil -- Lazy require to avoid circular deps

-- Recompute affinity population from the live player set on demand.
-- Deriving counts (rather than maintaining them incrementally) is immune to the
-- double-count / missed-decrement drift that repeated client requests or
-- PlayerRemoving ordering would otherwise cause.
local function getAffinityCounts(): { [string]: number }
	local counts: { [string]: number } = {}
	for _, affinity in AffinityConfig.AssignmentOrder do
		counts[affinity] = 0
	end
	for _, player in Players:GetPlayers() do
		local data = PlayerDataService.GetData(player)
		if data and data.affinity ~= "" and counts[data.affinity] ~= nil then
			counts[data.affinity] += 1
		end
	end
	return counts
end

local function getLeastPopulated(): string
	local counts = getAffinityCounts()
	local minCount = math.huge
	local candidates = {}

	for _, affinity in AffinityConfig.AssignmentOrder do
		local count = counts[affinity] or 0
		if count < minCount then
			minCount = count
			candidates = { affinity }
		elseif count == minCount then
			table.insert(candidates, affinity)
		end
	end

	-- Random among tied candidates for fairness
	return candidates[math.random(1, #candidates)]
end

function AffinityService.Init()
	PlayerDataService = require(ServerScriptService.Server.Services.PlayerDataService)
end

function AffinityService.Start()
	local events = ReplicatedStorage.Remotes.Events

	-- Handle affinity request from client
	events.RequestAffinity.OnServerEvent:Connect(function(player: Player)
		AffinityService.AssignIfNeeded(player)
	end)

	-- Handle affinity cycle request (only allowed if player has maxed their current affinity's points on an island)
	events.CycleAffinity.OnServerEvent:Connect(function(player: Player)
		AffinityService.CycleIfEligible(player)
	end)
	-- Note: balancing counts are derived from the live player set in getAffinityCounts(),
	-- so no PlayerRemoving bookkeeping is required.
end

function AffinityService.AssignIfNeeded(player: Player)
	local data = PlayerDataService.GetData(player)
	if not data then
		return
	end

	-- Already assigned — nothing to do (counts are derived, not maintained)
	if data.affinity ~= "" then
		return
	end

	-- Assign least populated affinity
	local chosen = getLeastPopulated()
	data.affinity = chosen

	-- Set first join timestamp
	if data.firstJoinTimestamp == 0 then
		data.firstJoinTimestamp = os.time()
	end

	-- Notify client
	local events = ReplicatedStorage.Remotes.Events
	events.AffinityAssigned:FireClient(player, { affinity = chosen })

	print("[AffinityService]", player.Name, "assigned", chosen)
end

function AffinityService.GetAffinity(player: Player): string
	local data = PlayerDataService.GetData(player)
	if data then
		return data.affinity
	end
	return ""
end

-- Check if the player has maxed all bloom points of their current affinity on any island
function AffinityService.HasCompletedAffinityOnAnyIsland(player: Player): boolean
	local data = PlayerDataService.GetData(player)
	if not data or data.affinity == "" then
		return false
	end

	local currentAffinity = data.affinity

	-- Group bloom points by island, check if all matching-affinity points are maxed
	local BloomPointConfig = require(ReplicatedStorage.Shared.Config.BloomPointConfig)
	local islandPoints: { [string]: { total: number, maxed: number } } = {}

	for _, marker in CollectionService:GetTagged("BloomPoint") do
		local accepted = marker:GetAttribute("AcceptedAffinity") :: string?
		if accepted ~= currentAffinity then
			continue
		end
		local islandId = marker:GetAttribute("IslandId") :: string? or "unknown"
		if not islandPoints[islandId] then
			islandPoints[islandId] = { total = 0, maxed = 0 }
		end
		islandPoints[islandId].total += 1
		local bloom = marker:GetAttribute("CurrentBloom") :: number? or 0
		if bloom >= BloomPointConfig.DEFAULT_MAX_BLOOM then
			islandPoints[islandId].maxed += 1
		end
	end

	for _, info in islandPoints do
		if info.total > 0 and info.maxed >= info.total then
			return true
		end
	end
	return false
end

function AffinityService.CycleIfEligible(player: Player)
	if not AffinityService.HasCompletedAffinityOnAnyIsland(player) then
		return
	end

	local data = PlayerDataService.GetData(player)
	if not data then
		return
	end

	-- Cycle to next affinity
	local oldAffinity = data.affinity
	local order = AffinityConfig.AssignmentOrder
	local currentIdx = 1
	for i, aff in order do
		if aff == oldAffinity then
			currentIdx = i
			break
		end
	end
	local nextIdx = (currentIdx % #order) + 1
	local newAffinity = order[nextIdx]

	data.affinity = newAffinity

	-- Notify client
	local events = ReplicatedStorage.Remotes.Events
	events.AffinityAssigned:FireClient(player, { affinity = newAffinity })

	print("[AffinityService]", player.Name, "switched from", oldAffinity, "to", newAffinity)
end

return AffinityService
