--!strict
-- BloomPointPlacer: Places bloom point markers on islands
-- Each bloom point is an invisible anchored Part with Attributes

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local BloomPointPlacer = {}

local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)
local BloomPointConfig = require(ReplicatedStorage.Shared.Config.BloomPointConfig)

local BLOOM_POINT_TAG = "BloomPoint"
local AFFINITIES = AffinityConfig.AssignmentOrder

function BloomPointPlacer.Place(
	islandModel: Model,
	config: {
		id: string,
		biome: string,
		position: Vector3,
		radius: number,
		thickness: number,
		bloomPointCount: number,
		shapeSeed: number,
	}
): { BasePart }
	local bloomPoints = {}
	local rng = Random.new(config.shapeSeed + 5000) -- Offset seed from island geometry
	local pos = config.position
	local r = config.radius

	for i = 1, config.bloomPointCount do
		-- Distribute bloom points across the island surface
		local angle = (i / config.bloomPointCount) * math.pi * 2 + rng:NextNumber(-0.5, 0.5)
		local dist = rng:NextNumber(r * 0.15, r * 0.65)
		local bpX = pos.X + math.cos(angle) * dist
		local bpZ = pos.Z + math.sin(angle) * dist
		local bpY = pos.Y + config.thickness / 2 + 1 -- Slightly above surface

		-- Assign affinity (cycle through for balance)
		local affinityIndex = ((i - 1) % #AFFINITIES) + 1
		local affinity = AFFINITIES[affinityIndex]

		-- Create the bloom point marker
		local marker = Instance.new("Part")
		marker.Name = string.format("%s_bp%d", config.id, i)
		marker.Size = Vector3.new(3, 0.5, 3) -- Thin disc shape
		marker.CFrame = CFrame.new(bpX, bpY, bpZ)
		marker.Anchored = true
		marker.CanCollide = false
		marker.Transparency = 0.6
		marker.Material = Enum.Material.Neon
		marker.Color = Color3.fromRGB(80, 80, 80) -- Dim when unplanted

		-- Set attributes for the bloom system
		marker:SetAttribute("BloomPointId", marker.Name)
		marker:SetAttribute("IslandId", config.id)
		marker:SetAttribute("Biome", config.biome)
		marker:SetAttribute("AcceptedAffinity", affinity)
		marker:SetAttribute("MaxBloom", BloomPointConfig.DEFAULT_MAX_BLOOM)
		marker:SetAttribute("CurrentBloom", 0)

		-- Tag for CollectionService queries
		CollectionService:AddTag(marker, BLOOM_POINT_TAG)

		marker.Parent = islandModel
		table.insert(bloomPoints, marker)
	end

	return bloomPoints
end

return BloomPointPlacer
