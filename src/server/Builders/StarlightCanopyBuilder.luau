--!strict
-- StarlightCanopyBuilder: Adds aurora/light features to the highest islands

local StarlightCanopyBuilder = {}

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

function StarlightCanopyBuilder.Enhance(islandModel: Model, islandConfig: any)
	local pos = islandConfig.position
	local r = islandConfig.radius
	local t = islandConfig.thickness
	local rng = Random.new(islandConfig.shapeSeed + 7000)
	local folder = Instance.new("Folder")
	folder.Name = "StarlightStructures"
	folder.Parent = islandModel

	-- Tall spires (visible always, landmark silhouettes)
	local spireCount = math.max(1, math.floor(r / 15))
	for i = 1, spireCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.2, r * 0.6)
		local sX = pos.X + math.cos(angle) * dist
		local sZ = pos.Z + math.sin(angle) * dist
		local sY = pos.Y + t / 2
		local height = rng:NextNumber(12, 25)

		-- Spire base
		makePart(folder, "SpireBase_" .. i,
			Vector3.new(rng:NextNumber(3, 5), height, rng:NextNumber(3, 5)),
			CFrame.new(sX, sY + height / 2, sZ),
			Color3.fromRGB(rng:NextInteger(100, 140), rng:NextInteger(90, 130), rng:NextInteger(150, 200)),
			Enum.Material.Slate
		)

		-- Spire tip (stage 3 — glowing when bloomed)
		local tip = makePart(folder, "SpireTip_" .. i,
			Vector3.new(2, 4, 2),
			CFrame.new(sX, sY + height + 2, sZ),
			Color3.fromRGB(255, 240, 180),
			Enum.Material.Neon
		)
		tip:SetAttribute("GrowthStage", 3)
		tip.Transparency = 1
		tip.CastShadow = false
	end

	-- Lantern hook points (empty pedestals that glow at stage 2)
	local lanternCount = math.floor(r / 12)
	for i = 1, lanternCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(r * 0.15, r * 0.55)
		local lX = pos.X + math.cos(angle) * dist
		local lZ = pos.Z + math.sin(angle) * dist
		local lY = pos.Y + t / 2

		-- Pedestal
		makePart(folder, "LanternBase_" .. i,
			Vector3.new(2, 3, 2),
			CFrame.new(lX, lY + 1.5, lZ),
			Color3.fromRGB(140, 130, 170),
			Enum.Material.SmoothPlastic
		)

		-- Lantern globe (growth stage 2)
		local globe = Instance.new("Part")
		globe.Name = "LanternGlobe_" .. i
		globe.Shape = Enum.PartType.Ball
		globe.Size = Vector3.new(2, 2, 2)
		globe.CFrame = CFrame.new(lX, lY + 4, lZ)
		globe.Anchored = true
		globe.Material = Enum.Material.Neon
		globe:SetAttribute("BiomeColor", Color3.fromRGB(255, 230, 150))
		globe.Color = BARREN_GRAY
		globe:SetAttribute("GrowthStage", 2)
		globe.Transparency = 1
		globe.CastShadow = false
		globe.Parent = folder
	end

	-- Glass platform sections (ethereal walkways, stage 4)
	if r >= 25 then
		local bridgeAngle = rng:NextNumber(0, math.pi * 2)
		local bX = pos.X + math.cos(bridgeAngle) * (r * 0.4)
		local bZ = pos.Z + math.sin(bridgeAngle) * (r * 0.4)

		local glassPlatform = makePart(folder, "GlassPlatform",
			Vector3.new(12, 0.5, 6),
			CFrame.new(bX, pos.Y + t / 2 + 0.25, bZ) * CFrame.Angles(0, bridgeAngle, 0),
			Color3.fromRGB(200, 200, 255),
			Enum.Material.Glass
		)
		glassPlatform:SetAttribute("GrowthStage", 4)
		glassPlatform.Transparency = 1
	end
end

return StarlightCanopyBuilder
