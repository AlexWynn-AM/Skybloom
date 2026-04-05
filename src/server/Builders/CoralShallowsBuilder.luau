--!strict
-- CoralShallowsBuilder: Adds water/pool features to Coral Shallows islands

local CoralShallowsBuilder = {}

local BARREN_GRAY = Color3.fromRGB(120, 115, 110)

local function makePart(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material?): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part:SetAttribute("BiomeColor", color)
	part.Color = BARREN_GRAY
	part.Parent = parent
	return part
end

function CoralShallowsBuilder.Enhance(islandModel: Model, islandConfig: any)
	local pos = islandConfig.position
	local r = islandConfig.radius
	local t = islandConfig.thickness
	local rng = Random.new(islandConfig.shapeSeed + 6000)
	local folder = Instance.new("Folder")
	folder.Name = "CoralStructures"
	folder.Parent = islandModel

	-- Empty pool basins (fill with water-like parts at higher bloom stages)
	local poolCount = math.max(1, math.floor(r / 20))
	for i = 1, poolCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.1, r * 0.5)
		local pX = pos.X + math.cos(angle) * dist
		local pZ = pos.Z + math.sin(angle) * dist
		local pY = pos.Y + t / 2 - 1 -- Sunken

		local poolSize = rng:NextNumber(6, 14)
		-- Basin rim
		local rim = makePart(folder, "PoolRim_" .. i,
			Vector3.new(poolSize + 2, 1, poolSize + 2),
			CFrame.new(pX, pY + 0.5, pZ),
			Color3.fromRGB(140, 170, 170),
			Enum.Material.Slate
		)

		-- Water surface (growth stage 2)
		local water = makePart(folder, "PoolWater_" .. i,
			Vector3.new(poolSize, 0.5, poolSize),
			CFrame.new(pX, pY + 0.3, pZ),
			Color3.fromRGB(60, 160, 220),
			Enum.Material.Glass
		)
		water:SetAttribute("GrowthStage", 2)
		water.Transparency = 1
	end

	-- Coral formations (dead/gray at start, colorful when bloomed)
	local coralCount = math.floor(r / 8)
	for i = 1, coralCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.2, r * 0.7)
		local cX = pos.X + math.cos(angle) * dist
		local cZ = pos.Z + math.sin(angle) * dist
		local cY = pos.Y + t / 2 + 0.5

		local coral = makePart(folder, "Coral_" .. i,
			Vector3.new(rng:NextNumber(1, 3), rng:NextNumber(1, 4), rng:NextNumber(1, 3)),
			CFrame.new(cX, cY, cZ) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), 0),
			Color3.fromRGB(rng:NextInteger(200, 255), rng:NextInteger(100, 180), rng:NextInteger(100, 180)),
			Enum.Material.SmoothPlastic
		)
	end

	-- Waterfall edge structures (visible at stage 3)
	if r >= 40 then
		local edgeAngle = rng:NextNumber(0, math.pi * 2)
		local edgeDist = r * 0.85
		local wX = pos.X + math.cos(edgeAngle) * edgeDist
		local wZ = pos.Z + math.sin(edgeAngle) * edgeDist

		-- Cliff edge
		makePart(folder, "WaterfallCliff",
			Vector3.new(8, 6, 4),
			CFrame.new(wX, pos.Y + t / 2 + 3, wZ),
			Color3.fromRGB(120, 150, 160),
			Enum.Material.Slate
		)

		-- Waterfall stream (growth stage 3)
		local stream = makePart(folder, "WaterfallStream",
			Vector3.new(3, 15, 1),
			CFrame.new(wX, pos.Y - 3, wZ),
			Color3.fromRGB(100, 200, 255),
			Enum.Material.Glass
		)
		stream:SetAttribute("GrowthStage", 3)
		stream.Transparency = 1
	end
end

return CoralShallowsBuilder
