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

-- Biome lighting presets
local BIOME_LIGHTING: { [string]: {
	Ambient: Color3,
	OutdoorAmbient: Color3,
	Brightness: number,
	ClockTime: number,
	FogColor: Color3,
	FogEnd: number,
} } = {
	hearth = {
		Ambient = Color3.fromRGB(120, 110, 100),
		OutdoorAmbient = Color3.fromRGB(160, 150, 140),
		Brightness = 2,
		ClockTime = 14,
		FogColor = Color3.fromRGB(200, 190, 175),
		FogEnd = 1500,
	},
	verdant_rise = {
		Ambient = Color3.fromRGB(100, 130, 90),
		OutdoorAmbient = Color3.fromRGB(140, 170, 120),
		Brightness = 2.2,
		ClockTime = 11,
		FogColor = Color3.fromRGB(180, 200, 170),
		FogEnd = 1200,
	},
	crystal_depths = {
		Ambient = Color3.fromRGB(60, 50, 80),
		OutdoorAmbient = Color3.fromRGB(80, 70, 110),
		Brightness = 1,
		ClockTime = 22,
		FogColor = Color3.fromRGB(40, 35, 60),
		FogEnd = 800,
	},
	coral_shallows = {
		Ambient = Color3.fromRGB(80, 120, 130),
		OutdoorAmbient = Color3.fromRGB(110, 150, 160),
		Brightness = 1.8,
		ClockTime = 16,
		FogColor = Color3.fromRGB(140, 180, 190),
		FogEnd = 1000,
	},
	starlight_canopy = {
		Ambient = Color3.fromRGB(50, 45, 80),
		OutdoorAmbient = Color3.fromRGB(70, 65, 110),
		Brightness = 1.2,
		ClockTime = 21,
		FogColor = Color3.fromRGB(60, 55, 90),
		FogEnd = 2000,
	},
}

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

	-- Check distance to each biome's island cluster
	for _, biomeId in BiomeConfig.BiomeOrder do
		local islands = BiomeConfig.GetIslandsByBiome(biomeId)
		for _, island in islands do
			local dist = (playerPos - island.position).Magnitude
			if dist < closestDist then
				closestDist = dist
				closestBiome = biomeId
			end
		end
	end

	return closestBiome
end

local function applyLighting(biome: string)
	local preset = BIOME_LIGHTING[biome]
	if not preset then
		return
	end

	local tweenInfo = TweenInfo.new(TRANSITION_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

	TweenService:Create(Lighting, tweenInfo, {
		Ambient = preset.Ambient,
		OutdoorAmbient = preset.OutdoorAmbient,
		Brightness = preset.Brightness,
		ClockTime = preset.ClockTime,
		FogColor = preset.FogColor,
		FogEnd = preset.FogEnd,
	}):Play()

	-- Update atmosphere if it exists
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		TweenService:Create(atmosphere, tweenInfo, {
			Color = preset.FogColor,
		}):Play()
	end
end

function BiomeLightingController.Init(plr: Player)
	player = plr
end

function BiomeLightingController.Start()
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
