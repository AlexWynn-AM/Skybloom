--!strict
-- BuildUtil: Shared part construction helpers for island/biome builders.
-- Extracted from the previously copy-pasted makePart/makeWedge helpers so that
-- every builder produces identical geometry from a single source of truth.

local BuildUtil = {}

local BARREN_GRAY = Color3.fromRGB(120, 115, 110)

BuildUtil.BARREN_GRAY = BARREN_GRAY

-- Biome-specific vivid color palettes (stored as BiomeColor attribute on each part).
-- Used by the procedural island base geometry (makeBiomePart / makeBiomeWedge).
local BIOME_PALETTES: { [string]: { Color3 } } = {
	hearth = {
		Color3.fromRGB(180, 160, 120), -- warm sandstone
		Color3.fromRGB(160, 140, 110), -- tan
		Color3.fromRGB(140, 130, 100), -- earth
		Color3.fromRGB(100, 160, 80), -- grass green
	},
	verdant_rise = {
		Color3.fromRGB(80, 160, 60), -- forest green
		Color3.fromRGB(100, 180, 80), -- meadow green
		Color3.fromRGB(140, 120, 80), -- bark brown
		Color3.fromRGB(160, 200, 100), -- light green
	},
	crystal_depths = {
		Color3.fromRGB(80, 70, 100), -- dark purple stone
		Color3.fromRGB(100, 80, 130), -- amethyst
		Color3.fromRGB(60, 60, 80), -- deep slate
		Color3.fromRGB(140, 100, 180), -- crystal purple
	},
	coral_shallows = {
		Color3.fromRGB(100, 160, 170), -- sea stone
		Color3.fromRGB(120, 180, 190), -- aqua
		Color3.fromRGB(80, 140, 150), -- deep teal
		Color3.fromRGB(160, 200, 200), -- pale blue
	},
	starlight_canopy = {
		Color3.fromRGB(120, 110, 160), -- twilight stone
		Color3.fromRGB(140, 130, 180), -- lavender
		Color3.fromRGB(100, 90, 140), -- indigo
		Color3.fromRGB(160, 150, 200), -- pale violet
	},
}

BuildUtil.BIOME_PALETTES = BIOME_PALETTES

-- makeBiomePart: base rock/terrain part for procedural island geometry.
-- Picks a vivid color from the biome palette (stored as BiomeColor attribute)
-- and displays barren gray initially. CastShadow only on larger parts.
function BuildUtil.makeBiomePart(parent: Instance, size: Vector3, cframe: CFrame, biome: string, rng: Random): BasePart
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

-- makeBiomeWedge: hanging/underside wedge geometry for procedural islands.
-- Same palette behavior as makeBiomePart but never casts shadows.
function BuildUtil.makeBiomeWedge(parent: Instance, size: Vector3, cframe: CFrame, biome: string, rng: Random): BasePart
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

-- makePart: named structure part used by biome enhancement builders.
-- Stores the supplied vivid color as the BiomeColor attribute and displays
-- barren gray initially. Material defaults to SmoothPlastic.
function BuildUtil.makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?
): BasePart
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

return BuildUtil
