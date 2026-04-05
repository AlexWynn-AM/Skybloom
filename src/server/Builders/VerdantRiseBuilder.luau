--!strict
-- VerdantRiseBuilder: Adds forest/meadow details to Verdant Rise islands

local VerdantRiseBuilder = {}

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

function VerdantRiseBuilder.Enhance(islandModel: Model, islandConfig: any)
	local pos = islandConfig.position
	local r = islandConfig.radius
	local t = islandConfig.thickness
	local rng = Random.new(islandConfig.shapeSeed + 3000)
	local folder = Instance.new("Folder")
	folder.Name = "VerdantStructures"
	folder.Parent = islandModel

	-- Tree stumps (growth stage 0 — always visible, hint at what could grow)
	local stumpCount = math.floor(r / 15)
	for i = 1, stumpCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.2, r * 0.6)
		local stX = pos.X + math.cos(angle) * dist
		local stZ = pos.Z + math.sin(angle) * dist
		local stY = pos.Y + t / 2 + 1

		local stump = makePart(folder, "Stump_" .. i,
			Vector3.new(rng:NextNumber(2, 4), rng:NextNumber(1, 3), rng:NextNumber(2, 4)),
			CFrame.new(stX, stY, stZ),
			Color3.fromRGB(120, 90, 60),
			Enum.Material.Wood
		)

		-- Growth elements (hidden until bloom reaches their stage)
		-- Stage 2: trunk
		local trunk = makePart(folder, "Trunk_" .. i,
			Vector3.new(2, rng:NextNumber(6, 12), 2),
			CFrame.new(stX, stY + 5, stZ),
			Color3.fromRGB(100, 75, 50),
			Enum.Material.Wood
		)
		trunk:SetAttribute("GrowthStage", 2)
		trunk.Transparency = 1

		-- Stage 3: canopy
		local canopySize = rng:NextNumber(6, 12)
		local canopy = Instance.new("Part")
		canopy.Name = "Canopy_" .. i
		canopy.Shape = Enum.PartType.Ball
		canopy.Size = Vector3.new(canopySize, canopySize * 0.6, canopySize)
		canopy.CFrame = CFrame.new(stX, stY + 10, stZ)
		canopy.Anchored = true
		canopy.Material = Enum.Material.LeafyGrass
		canopy:SetAttribute("BiomeColor", Color3.fromRGB(rng:NextInteger(60, 120), rng:NextInteger(160, 220), rng:NextInteger(40, 100)))
		canopy.Color = BARREN_GRAY
		canopy:SetAttribute("GrowthStage", 3)
		canopy.Transparency = 1
		canopy.CastShadow = true
		canopy.Parent = folder
	end

	-- Rock formations
	local rockCount = math.floor(r / 20)
	for i = 1, rockCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.3, r * 0.8)
		local rkX = pos.X + math.cos(angle) * dist
		local rkZ = pos.Z + math.sin(angle) * dist
		local rkY = pos.Y + t / 2 + 1

		makePart(folder, "Rock_" .. i,
			Vector3.new(rng:NextNumber(2, 6), rng:NextNumber(1, 4), rng:NextNumber(2, 6)),
			CFrame.new(rkX, rkY, rkZ) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
			Color3.fromRGB(rng:NextInteger(100, 140), rng:NextInteger(100, 130), rng:NextInteger(80, 110)),
			Enum.Material.Slate
		)
	end
end

return VerdantRiseBuilder
