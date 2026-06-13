--!strict
-- BiomeLightingController: Cross-fades lighting presets when players move between biomes

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local BiomeLightingController = {}

local BiomeConfig = require(ReplicatedStorage.Shared.Config.BiomeConfig)

local player: Player = nil :: any
local currentBiome = ""
local CHECK_INTERVAL = 1 -- seconds between biome checks
local TRANSITION_TIME = 2 -- seconds for lighting crossfade

-- Precomputed biome -> island positions, built once in Start (islands never move).
local biomePositions: { [string]: { Vector3 } } = {}

-- Brightness / ClockTime are NOT present in BiomeConfig.Biomes (which only carries
-- ambientColor, fogEnd, baseAltitude) nor in the shared LightingPresets (those presets
-- are mood-based: horror/underwater/etc., not per-biome). We therefore keep a minimal
-- local override for ONLY these two missing fields; all color/fog data is read from the
-- shared BiomeConfig below so it stays the single source of truth.
local BIOME_TONE: { [string]: { Brightness: number, ClockTime: number } } = {
	hearth = { Brightness = 2, ClockTime = 14 },
	verdant_rise = { Brightness = 2.2, ClockTime = 11 },
	crystal_depths = { Brightness = 1, ClockTime = 22 },
	coral_shallows = { Brightness = 1.8, ClockTime = 16 },
	starlight_canopy = { Brightness = 1.2, ClockTime = 21 },
}

-- Scale a color toward a target luminance fraction (used to derive OutdoorAmbient/FogColor
-- variants from the single ambientColor the shared config exposes).
local function scaleColor(color: Color3, factor: number): Color3
	return Color3.new(
		math.clamp(color.R * factor, 0, 1),
		math.clamp(color.G * factor, 0, 1),
		math.clamp(color.B * factor, 0, 1)
	)
end

-- Determine which biome the player is in based on proximity to biome center
local function detectBiome(): string
	local character = player.Character
	if not character then
		return currentBiome
	end
	local rootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not rootPart then
		return currentBiome
	end

	local playerPos = rootPart.Position
	local closestBiome = "hearth"
	local closestDist = math.huge

	-- Check distance to each biome's island cluster (precomputed in Start)
	for biomeId, positions in biomePositions do
		for _, pos in positions do
			local dist = (playerPos - pos).Magnitude
			if dist < closestDist then
				closestDist = dist
				closestBiome = biomeId
			end
		end
	end

	return closestBiome
end

local function applyLighting(biome: string)
	local biomeData = BiomeConfig.GetBiome(biome)
	local tone = BIOME_TONE[biome]
	if not biomeData or not tone then
		return
	end

	-- Derive the lighting properties from the shared per-biome config. ambientColor is the
	-- biome's hero tint; OutdoorAmbient is a brighter variant and FogColor a softer one.
	local ambient = scaleColor(biomeData.ambientColor, 0.55)
	local outdoorAmbient = scaleColor(biomeData.ambientColor, 0.7)
	local fogColor = scaleColor(biomeData.ambientColor, 0.85)

	local tweenInfo = TweenInfo.new(TRANSITION_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

	TweenService:Create(Lighting, tweenInfo, {
		Ambient = ambient,
		OutdoorAmbient = outdoorAmbient,
		Brightness = tone.Brightness,
		ClockTime = tone.ClockTime,
		FogColor = fogColor,
		FogEnd = biomeData.fogEnd,
	}):Play()

	-- Update atmosphere if it exists
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		TweenService:Create(atmosphere, tweenInfo, {
			Color = fogColor,
		}):Play()
	end
end

function BiomeLightingController.Init(plr: Player)
	player = plr
end

function BiomeLightingController.Start()
	-- Precompute biome -> island positions once (islands are static).
	for _, biomeId in BiomeConfig.BiomeOrder do
		local positions: { Vector3 } = {}
		for _, island in BiomeConfig.GetIslandsByBiome(biomeId) do
			table.insert(positions, island.position)
		end
		biomePositions[biomeId] = positions
	end

	-- Set initial atmosphere
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosphere then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Density = 0.3
		atmosphere.Haze = 1.5
		atmosphere.Glare = 0.1
		atmosphere.Offset = 0.25
		atmosphere.Parent = Lighting
	end

	-- Add bloom post-processing
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.4
	bloom.Size = 30
	bloom.Threshold = 1.2
	bloom.Parent = Lighting

	-- Add color correction
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Brightness = 0.02
	cc.Contrast = 0.05
	cc.Saturation = 0.1
	cc.Parent = Lighting

	-- Check biome periodically
	task.spawn(function()
		while true do
			task.wait(CHECK_INTERVAL)
			local detectedBiome = detectBiome()
			if detectedBiome ~= currentBiome then
				currentBiome = detectedBiome
				applyLighting(currentBiome)
			end
		end
	end)

	-- Apply initial lighting
	currentBiome = "hearth"
	applyLighting(currentBiome)
end

return BiomeLightingController
