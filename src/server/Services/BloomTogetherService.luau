--!strict
-- BloomTogetherService: Detects multi-affinity cooperation in bloom zones
-- When 2+ different affinities are near the same bloom points, activate bonus

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local BloomTogetherService = {}

local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)
local BloomMath = require(ReplicatedStorage.Shared.Modules.BloomMath)

local AffinityService: any = nil

local CHECK_INTERVAL = 2 -- seconds
local PROXIMITY_RANGE = 30 -- studs — players within this range count as "together"

-- Current bloom multiplier per player (userId -> multiplier). BloomService reads this
-- when applying bloom, so the cooperation bonus actually affects gameplay instead of
-- only showing a toast.
local playerMultipliers: { [number]: number } = {}

function BloomTogetherService.Init()
	AffinityService = require(ServerScriptService.Server.Services.AffinityService)
end

-- The active cooperation multiplier for a player (1 when not in a multi-affinity zone).
function BloomTogetherService.GetMultiplier(player: Player): number
	return playerMultipliers[player.UserId] or 1
end

local function recomputeMultipliers(): { [number]: number }
	-- Snapshot living players with an assigned affinity and a spawned character.
	local active: { { player: Player, position: Vector3, affinity: string } } = {}
	for _, plr in Players:GetPlayers() do
		local character = plr.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if rootPart then
			local aff = AffinityService.GetAffinity(plr)
			if aff ~= "" then
				table.insert(active, { player = plr, position = rootPart.Position, affinity = aff })
			end
		end
	end

	-- For each player, the multiplier is set by the most diverse nearby cluster they belong to.
	local result: { [number]: number } = {}
	for i, p1 in active do
		local nearbyAffinities: { [string]: boolean } = { [p1.affinity] = true }
		local nearbyPlayers: { Player } = { p1.player }

		for j, p2 in active do
			if i ~= j and (p1.position - p2.position).Magnitude < PROXIMITY_RANGE then
				nearbyAffinities[p2.affinity] = true
				table.insert(nearbyPlayers, p2.player)
			end
		end

		local uniqueCount = 0
		for _ in nearbyAffinities do
			uniqueCount += 1
		end

		if uniqueCount >= 2 then
			local multiplier = BloomMath.getBloomMultiplier(uniqueCount)
			for _, plr in nearbyPlayers do
				local uid = plr.UserId
				if (result[uid] or 0) < multiplier then
					result[uid] = multiplier
				end
			end
		end
	end
	return result
end

function BloomTogetherService.Start()
	local events = ReplicatedStorage.Remotes.Events

	-- Periodic proximity check
	task.spawn(function()
		while true do
			task.wait(CHECK_INTERVAL)

			local previous = playerMultipliers
			playerMultipliers = recomputeMultipliers()

			-- Notify only on change, so players are not spammed with the same toast every cycle.
			for _, plr in Players:GetPlayers() do
				local uid = plr.UserId
				local current = playerMultipliers[uid] or 1
				if current ~= (previous[uid] or 1) and current > 1 then
					events.BloomTogetherTriggered:FireClient(plr, { multiplier = current })
				end
			end
		end
	end)
end

return BloomTogetherService
