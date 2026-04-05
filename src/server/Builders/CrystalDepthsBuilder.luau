--!strict
-- CrystalDepthsBuilder: Adds mineral cave details to Crystal Depths islands

local CrystalDepthsBuilder = {}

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

function CrystalDepthsBuilder.Enhance(islandModel: Model, islandConfig: any)
	local pos = islandConfig.position
	local r = islandConfig.radius
	local t = islandConfig.thickness
	local rng = Random.new(islandConfig.shapeSeed + 4000)
	local folder = Instance.new("Folder")
	folder.Name = "CrystalStructures"
	folder.Parent = islandModel

	-- Crystal seed formations (visible when barren, hint at growth potential)
	local crystalCount = math.floor(r / 10)
	for i = 1, crystalCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.15, r * 0.65)
		local cX = pos.X + math.cos(angle) * dist
		local cZ = pos.Z + math.sin(angle) * dist
		local cY = pos.Y + t / 2

		-- Small crystal nub (always visible)
		local nub = makePart(folder, "CrystalNub_" .. i,
			Vector3.new(1, rng:NextNumber(1, 3), 1),
			CFrame.new(cX, cY + 1, cZ) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.3, 0.3)),
			Color3.fromRGB(rng:NextInteger(140, 200), rng:NextInteger(80, 140), rng:NextInteger(200, 255)),
			Enum.Material.Glass
		)

		-- Growth stage 2: Medium crystal
		local medCrystal = makePart(folder, "CrystalMed_" .. i,
			Vector3.new(rng:NextNumber(1.5, 3), rng:NextNumber(4, 8), rng:NextNumber(1.5, 3)),
			CFrame.new(cX, cY + 4, cZ) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, math.pi), rng:NextNumber(-0.2, 0.2)),
			Color3.fromRGB(rng:NextInteger(140, 200), rng:NextInteger(80, 140), rng:NextInteger(200, 255)),
			Enum.Material.Glass
		)
		medCrystal:SetAttribute("GrowthStage", 2)
		medCrystal.Transparency = 1

		-- Growth stage 4: Large glowing crystal
		local bigCrystal = makePart(folder, "CrystalBig_" .. i,
			Vector3.new(rng:NextNumber(2, 4), rng:NextNumber(8, 14), rng:NextNumber(2, 4)),
			CFrame.new(cX + rng:NextNumber(-2, 2), cY + 7, cZ + rng:NextNumber(-2, 2)) * CFrame.Angles(rng:NextNumber(-0.15, 0.15), rng:NextNumber(0, math.pi), rng:NextNumber(-0.15, 0.15)),
			Color3.fromRGB(rng:NextInteger(160, 220), rng:NextInteger(100, 160), rng:NextInteger(220, 255)),
			Enum.Material.Neon
		)
		bigCrystal:SetAttribute("GrowthStage", 4)
		bigCrystal.Transparency = 1
		bigCrystal.CastShadow = false
	end

	-- Dark cave walls (arched structures over parts of the island)
	local archCount = math.max(1, math.floor(r / 25))
	for i = 1, archCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.2, r * 0.5)
		local aX = pos.X + math.cos(angle) * dist
		local aZ = pos.Z + math.sin(angle) * dist
		local aY = pos.Y + t / 2

		-- Two pillars + connecting slab = simple arch
		for _, side in { -4, 4 } do
			makePart(folder, "CavePillar_" .. i,
				Vector3.new(3, 10, 3),
				CFrame.new(aX + side, aY + 5, aZ),
				Color3.fromRGB(60, 55, 75),
				Enum.Material.Slate
			)
		end
		makePart(folder, "CaveArch_" .. i,
			Vector3.new(12, 2, 6),
			CFrame.new(aX, aY + 11, aZ),
			Color3.fromRGB(55, 50, 70),
			Enum.Material.Slate
		)
	end
end

return CrystalDepthsBuilder
