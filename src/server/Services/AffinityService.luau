--!strict
-- AffinityService: Assigns element affinities to new players
-- Uses least-populated algorithm to keep affinities balanced

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AffinityService = {}

local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)
local PlayerDataService: any = nil -- Lazy require to avoid circular deps

-- Track active affinity counts for balancing
local affinityCounts: { [string]: number } = {
	Flora = 0,
	Crystal = 0,
	Aqua = 0,
	Luminance = 0,
}

local function getLeastPopulated(): string
	local minCount = math.huge
	local candidates = {}

	for _, affinity in AffinityConfig.AssignmentOrder do
		local count = affinityCounts[affinity] or 0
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

	-- Track active players for balancing
	Players.PlayerRemoving:Connect(function(player: Player)
		local data = PlayerDataService.GetData(player)
		if data and data.affinity ~= "" then
			local aff = data.affinity
			affinityCounts[aff] = math.max(0, (affinityCounts[aff] or 0) - 1)
		end
	end)
end

function AffinityService.AssignIfNeeded(player: Player)
	local data = PlayerDataService.GetData(player)
	if not data then
		return
	end

	-- Already assigned
	if data.affinity ~= "" then
		affinityCounts[data.affinity] = (affinityCounts[data.affinity] or 0) + 1
		return
	end

	-- Assign least populated affinity
	local chosen = getLeastPopulated()
	data.affinity = chosen
	affinityCounts[chosen] = (affinityCounts[chosen] or 0) + 1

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

	-- Decrement old affinity count
	local oldAffinity = data.affinity
	if oldAffinity ~= "" then
		affinityCounts[oldAffinity] = math.max(0, (affinityCounts[oldAffinity] or 0) - 1)
	end

	-- Cycle to next affinity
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
	affinityCounts[newAffinity] = (affinityCounts[newAffinity] or 0) + 1

	-- Notify client
	local events = ReplicatedStorage.Remotes.Events
	events.AffinityAssigned:FireClient(player, { affinity = newAffinity })

	print("[AffinityService]", player.Name, "switched from", oldAffinity, "to", newAffinity)
end

return AffinityService
