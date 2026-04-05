--!strict
-- IslandBuilder: Procedural floating island geometry generator
-- Creates the base rock mass for each island from config parameters

local IslandBuilder = {}

local BARREN_GRAY = Color3.fromRGB(120, 115, 110)

-- Biome-specific vivid color palettes (stored as BiomeColor attribute on each part)
local BIOME_PALETTES: { [string]: { Color3 } } = {
	hearth = {
		Color3.fromRGB(180, 160, 120), -- warm sandstone
		Color3.fromRGB(160, 140, 110), -- tan
		Color3.fromRGB(140, 130, 100), -- earth
		Color3.fromRGB(100, 160, 80),  -- grass green
	},
	verdant_rise = {
		Color3.fromRGB(80, 160, 60),   -- forest green
		Color3.fromRGB(100, 180, 80),  -- meadow green
		Color3.fromRGB(140, 120, 80),  -- bark brown
		Color3.fromRGB(160, 200, 100), -- light green
	},
	crystal_depths = {
		Color3.fromRGB(80, 70, 100),   -- dark purple stone
		Color3.fromRGB(100, 80, 130),  -- amethyst
		Color3.fromRGB(60, 60, 80),    -- deep slate
		Color3.fromRGB(140, 100, 180), -- crystal purple
	},
	coral_shallows = {
		Color3.fromRGB(100, 160, 170), -- sea stone
		Color3.fromRGB(120, 180, 190), -- aqua
		Color3.fromRGB(80, 140, 150),  -- deep teal
		Color3.fromRGB(160, 200, 200), -- pale blue
	},
	starlight_canopy = {
		Color3.fromRGB(120, 110, 160), -- twilight stone
		Color3.fromRGB(140, 130, 180), -- lavender
		Color3.fromRGB(100, 90, 140),  -- indigo
		Color3.fromRGB(160, 150, 200), -- pale violet
	},
}

local function makePart(parent: Instance, size: Vector3, cframe: CFrame, biome: string, rng: Random): BasePart
	local part = Instance.new("Part")
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CastShadow = size.X > 4 or size.Z > 4 -- Only cast shadows on larger parts

	-- Store the vivid color, display as barren gray initially
	local palette = BIOME_PALETTES[biome] or BIOME_PALETTES.hearth
	local vividColor = palette[rng:NextInteger(1, #palette)]
	part:SetAttribute("BiomeColor", vividColor)
	part.Color = BARREN_GRAY

	part.Parent = parent
	return part
end

local function makeWedge(parent: Instance, size: Vector3, cframe: CFrame, biome: string, rng: Random): BasePart
	local wedge = Instance.new("WedgePart")
	wedge.Size = size
	wedge.CFrame = cframe
	wedge.Anchored = true
	wedge.Material = Enum.Material.SmoothPlastic
	wedge.TopSurface = Enum.SurfaceType.Smooth
	wedge.BottomSurface = Enum.SurfaceType.Smooth
	wedge.CastShadow = false

	local palette = BIOME_PALETTES[biome] or BIOME_PALETTES.hearth
	local vividColor = palette[rng:NextInteger(1, #palette)]
	wedge:SetAttribute("BiomeColor", vividColor)
	wedge.Color = BARREN_GRAY

	wedge.Parent = parent
	return wedge
end

function IslandBuilder.Build(config: {
	id: string,
	biome: string,
	position: Vector3,
	radius: number,
	thickness: number,
	shapeSeed: number,
	surfaceDetailCount: number,
	stalactiteCount: number,
}): Model
	local model = Instance.new("Model")
	model.Name = config.id
	model:SetAttribute("IslandId", config.id)
	model:SetAttribute("Biome", config.biome)

	local rng = Random.new(config.shapeSeed)
	local pos = config.position
	local r = config.radius
	local t = config.thickness

	-- 1. Core platform (main walkable surface)
	local platform = makePart(model, Vector3.new(r * 2, t, r * 2), CFrame.new(pos), config.biome, rng)
	platform.Name = "Platform"
	platform.Shape = Enum.PartType.Cylinder
	-- Cylinder orientation: along the X axis by default, rotate to be flat
	platform.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	platform.Size = Vector3.new(t, r * 2, r * 2)

	-- 2. Surface terrain details (smaller parts on top for visual interest)
	for i = 1, config.surfaceDetailCount do
		local offsetX = rng:NextNumber(-r * 0.75, r * 0.75)
		local offsetZ = rng:NextNumber(-r * 0.75, r * 0.75)

		-- Keep within circular bounds
		if offsetX * offsetX + offsetZ * offsetZ < (r * 0.8) * (r * 0.8) then
			local detailY = rng:NextNumber(0.5, 2)
			local detailSize = Vector3.new(
				rng:NextNumber(3, math.min(12, r * 0.3)),
				rng:NextNumber(1, 3),
				rng:NextNumber(3, math.min(12, r * 0.3))
			)
			local detailPos = Vector3.new(pos.X + offsetX, pos.Y + t / 2 + detailY / 2, pos.Z + offsetZ)
			local detail = makePart(model, detailSize, CFrame.new(detailPos), config.biome, rng)
			detail.Name = "Terrain_" .. i
		end
	end

	-- 3. Edge rocks (ring around the platform for a natural look)
	local edgeCount = math.floor(r / 5)
	for i = 1, edgeCount do
		local angle = (i / edgeCount) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local dist = r * rng:NextNumber(0.7, 1.0)
		local edgeX = pos.X + math.cos(angle) * dist
		local edgeZ = pos.Z + math.sin(angle) * dist
		local edgeY = pos.Y + rng:NextNumber(-t * 0.3, t * 0.2)
		local edgeSize = Vector3.new(
			rng:NextNumber(4, 10),
			rng:NextNumber(2, t * 0.8),
			rng:NextNumber(4, 10)
		)
		local edge = makePart(model, edgeSize, CFrame.new(edgeX, edgeY, edgeZ), config.biome, rng)
		edge.Name = "Edge_" .. i
	end

	-- 4. Underside stalactites (hanging geometry below)
	for i = 1, config.stalactiteCount do
		local angle = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(0, r * 0.6)
		local stalX = pos.X + math.cos(angle) * dist
		local stalZ = pos.Z + math.sin(angle) * dist
		local stalHeight = rng:NextNumber(4, 12)
		local stalY = pos.Y - t / 2 - stalHeight / 2

		local stalSize = Vector3.new(
			rng:NextNumber(2, 5),
			stalHeight,
			rng:NextNumber(2, 5)
		)
		local stal = makeWedge(model, stalSize, CFrame.new(stalX, stalY, stalZ), config.biome, rng)
		stal.Name = "Stalactite_" .. i
	end

	-- 5. Set primary part for streaming
	model.PrimaryPart = platform

	return model
end

return IslandBuilder
