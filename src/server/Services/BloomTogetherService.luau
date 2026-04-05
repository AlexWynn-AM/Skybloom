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

-- Track active bloom together zones
local activeZones: { [string]: { affinities: { string }, multiplier: number } } = {}

function BloomTogetherService.Init()
	AffinityService = require(ServerScriptService.Server.Services.AffinityService)
end

function BloomTogetherService.Start()
	local events = ReplicatedStorage.Remotes.Events

	-- Periodic proximity check
	task.spawn(function()
		while true do
			task.wait(CHECK_INTERVAL)

			-- Group players by proximity
			local playerPositions: { { player: Player, position: Vector3, affinity: string } } = {}

			for _, plr in Players:GetPlayers() do
				local character = plr.Character
				local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if rootPart then
					local aff = AffinityService.GetAffinity(plr)
					if aff ~= "" then
						table.insert(playerPositions, {
							player = plr,
							position = rootPart.Position,
							affinity = aff,
						})
					end
				end
			end

			-- For each player, find nearby players with different affinities
			local processedPairs: { [string]: boolean } = {}

			for i, p1 in playerPositions do
				local nearbyAffinities: { [string]: boolean } = { [p1.affinity] = true }
				local nearbyPlayers: { Player } = { p1.player }

				for j, p2 in playerPositions do
					if i ~= j then
						local dist = (p1.position - p2.position).Magnitude
						if dist < PROXIMITY_RANGE then
							nearbyAffinities[p2.affinity] = true
							table.insert(nearbyPlayers, p2.player)
						end
					end
				end

				-- Count unique affinities
				local uniqueCount = 0
				local affinityList = {}
				for aff in nearbyAffinities do
					uniqueCount += 1
					table.insert(affinityList, aff)
				end

				if uniqueCount >= 2 then
					local multiplier = BloomMath.getBloomMultiplier(uniqueCount)

					-- Notify nearby players (deduplicate)
					for _, plr in nearbyPlayers do
						local key = tostring(plr.UserId)
						if not processedPairs[key] then
							processedPairs[key] = true
							events.BloomTogetherTriggered:FireClient(plr, {
								affinities = affinityList,
								multiplier = multiplier,
								playerCount = #nearbyPlayers,
							})
						end
					end
				end
			end
		end
	end)
end

return BloomTogetherService
