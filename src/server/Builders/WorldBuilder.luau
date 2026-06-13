--!strict
-- WorldBuilder: Top-level orchestrator
-- Builds all islands, places bloom points and essence spawns, applies biome details

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local WorldBuilder = {}

local BiomeConfig = require(ReplicatedStorage.Shared.Config.BiomeConfig)
local Builders = ServerScriptService.Server.Builders
local IslandBuilder = require(Builders.IslandBuilder)
local BiomeBuilder = require(Builders.BiomeBuilder)
local BloomPointPlacer = require(Builders.BloomPointPlacer)
local EssenceSpawner = require(Builders.EssenceSpawner)

function WorldBuilder.Build()
	-- Create world container
	local worldFolder = Instance.new("Folder")
	worldFolder.Name = "World"
	worldFolder.Parent = workspace

	local totalParts = 0
	local totalIslands = 0

	for _, islandConfig in BiomeConfig.Islands do
		-- 1. Build base island geometry
		local islandModel = IslandBuilder.Build(islandConfig)

		-- 2. Apply biome-specific enhancements
		BiomeBuilder.Enhance(islandModel, islandConfig)

		-- 3. Place bloom points
		BloomPointPlacer.Place(islandModel, islandConfig)

		-- 4. Place essence spawn positions
		EssenceSpawner.Place(islandModel, islandConfig)

		-- 5. Parent to world
		islandModel.Parent = worldFolder

		-- Track stats
		local partCount = 0
		for _ in islandModel:GetDescendants() do
			partCount += 1
		end
		totalParts += partCount
		totalIslands += 1

		print(
			string.format(
				"[WorldBuilder] Built %s (%s) — %d instances",
				islandConfig.id,
				islandConfig.biome,
				partCount
			)
		)
	end

	-- Create the sky (a large kill zone far below to catch falling players)
	local voidKill = Instance.new("Part")
	voidKill.Name = "VoidKill"
	voidKill.Size = Vector3.new(2000, 4, 2000)
	voidKill.Position = Vector3.new(0, -50, 0)
	voidKill.Anchored = true
	voidKill.Transparency = 1
	voidKill.CanCollide = false
	voidKill.Parent = worldFolder

	-- Kill players who fall
	voidKill.Touched:Connect(function(hit)
		local humanoid = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.Health = 0
		end
	end)

	print(string.format("[WorldBuilder] Complete: %d islands, %d total instances", totalIslands, totalParts))
end

return WorldBuilder
