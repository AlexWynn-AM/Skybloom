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

return AffinityService
