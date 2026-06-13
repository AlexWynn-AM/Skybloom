--!strict
-- LightingPresets: Pre-configured lighting setups for different moods
-- Usage: LightingPresets.apply("horror")

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LightingPresets = {}

export type Preset = {
	-- Lighting properties
	Ambient: Color3,
	OutdoorAmbient: Color3,
	Brightness: number,
	ClockTime: number,
	FogColor: Color3?,
	FogEnd: number?,
	FogStart: number?,
	-- Atmosphere
	AtmosphereDensity: number?,
	AtmosphereColor: Color3?,
	AtmosphereDecay: Color3?,
	AtmosphereGlare: number?,
	AtmosphereHaze: number?,
	AtmosphereOffset: number?,
	-- Post-processing
	BloomIntensity: number?,
	BloomSize: number?,
	BloomThreshold: number?,
	ColorCorrectionBrightness: number?,
	ColorCorrectionContrast: number?,
	ColorCorrectionSaturation: number?,
	ColorCorrectionTintColor: Color3?,
	DepthOfFieldFarIntensity: number?,
	DepthOfFieldFocusDistance: number?,
	DepthOfFieldInFocusRadius: number?,
	DepthOfFieldNearIntensity: number?,
	SunRaysIntensity: number?,
	SunRaysSpread: number?,
}

local PRESETS: { [string]: Preset } = {
	bright_cartoon = {
		Ambient = Color3.fromRGB(140, 140, 150),
		OutdoorAmbient = Color3.fromRGB(180, 180, 190),
		Brightness = 2,
		ClockTime = 14,
		AtmosphereDensity = 0.3,
		AtmosphereColor = Color3.fromRGB(200, 220, 255),
		AtmosphereDecay = Color3.fromRGB(120, 150, 200),
		AtmosphereGlare = 0,
		AtmosphereHaze = 1,
		AtmosphereOffset = 0.25,
		BloomIntensity = 0.5,
		BloomSize = 24,
		BloomThreshold = 1.5,
		ColorCorrectionBrightness = 0.05,
		ColorCorrectionContrast = 0.1,
		ColorCorrectionSaturation = 0.2,
		SunRaysIntensity = 0.05,
		SunRaysSpread = 0.5,
	},

	horror = {
		Ambient = Color3.fromRGB(10, 10, 15),
		OutdoorAmbient = Color3.fromRGB(20, 20, 30),
		Brightness = 0.5,
		ClockTime = 0,
		FogColor = Color3.fromRGB(10, 10, 15),
		FogEnd = 200,
		FogStart = 10,
		AtmosphereDensity = 0.5,
		AtmosphereColor = Color3.fromRGB(30, 30, 50),
		AtmosphereDecay = Color3.fromRGB(10, 10, 20),
		AtmosphereGlare = 0,
		AtmosphereHaze = 2,
		AtmosphereOffset = 0,
		BloomIntensity = 0.8,
		BloomSize = 40,
		BloomThreshold = 0.8,
		ColorCorrectionBrightness = -0.05,
		ColorCorrectionContrast = 0.2,
		ColorCorrectionSaturation = -0.3,
		ColorCorrectionTintColor = Color3.fromRGB(200, 200, 255),
	},

	golden_sunset = {
		Ambient = Color3.fromRGB(100, 70, 50),
		OutdoorAmbient = Color3.fromRGB(150, 100, 60),
		Brightness = 1.5,
		ClockTime = 17.5,
		AtmosphereDensity = 0.35,
		AtmosphereColor = Color3.fromRGB(255, 180, 100),
		AtmosphereDecay = Color3.fromRGB(200, 100, 50),
		AtmosphereGlare = 0.3,
		AtmosphereHaze = 2,
		AtmosphereOffset = 0.5,
		BloomIntensity = 1,
		BloomSize = 30,
		BloomThreshold = 1,
		ColorCorrectionBrightness = 0,
		ColorCorrectionContrast = 0.1,
		ColorCorrectionSaturation = 0.15,
		ColorCorrectionTintColor = Color3.fromRGB(255, 230, 200),
		SunRaysIntensity = 0.15,
		SunRaysSpread = 0.8,
	},

	underwater = {
		Ambient = Color3.fromRGB(20, 50, 60),
		OutdoorAmbient = Color3.fromRGB(30, 80, 100),
		Brightness = 1,
		ClockTime = 12,
		FogColor = Color3.fromRGB(10, 40, 60),
		FogEnd = 300,
		FogStart = 0,
		AtmosphereDensity = 0.6,
		AtmosphereColor = Color3.fromRGB(40, 100, 130),
		AtmosphereDecay = Color3.fromRGB(20, 60, 80),
		AtmosphereGlare = 0.1,
		AtmosphereHaze = 3,
		AtmosphereOffset = 0,
		BloomIntensity = 0.6,
		BloomSize = 30,
		BloomThreshold = 1,
		ColorCorrectionBrightness = -0.03,
		ColorCorrectionContrast = 0.05,
		ColorCorrectionSaturation = -0.1,
		ColorCorrectionTintColor = Color3.fromRGB(150, 200, 255),
	},

	neon_city = {
		Ambient = Color3.fromRGB(15, 10, 25),
		OutdoorAmbient = Color3.fromRGB(25, 15, 40),
		Brightness = 0.8,
		ClockTime = 21,
		AtmosphereDensity = 0.4,
		AtmosphereColor = Color3.fromRGB(60, 30, 80),
		AtmosphereDecay = Color3.fromRGB(40, 20, 60),
		AtmosphereGlare = 0.2,
		AtmosphereHaze = 2.5,
		AtmosphereOffset = 0,
		BloomIntensity = 1.5,
		BloomSize = 40,
		BloomThreshold = 0.6,
		ColorCorrectionBrightness = 0,
		ColorCorrectionContrast = 0.3,
		ColorCorrectionSaturation = 0.4,
		ColorCorrectionTintColor = Color3.fromRGB(220, 180, 255),
	},
}

local function getOrCreate(className: string, name: string, parent: Instance): Instance
	local existing = parent:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = parent
	return inst
end

function LightingPresets.apply(presetName: string, tweenTime: number?)
	local preset = PRESETS[presetName]
	if not preset then
		warn("[LightingPresets] Unknown preset:", presetName)
		return
	end

	local duration = tweenTime or 0
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

	-- Apply Lighting properties
	if duration > 0 then
		TweenService:Create(Lighting, tweenInfo, {
			Ambient = preset.Ambient,
			OutdoorAmbient = preset.OutdoorAmbient,
			Brightness = preset.Brightness,
			ClockTime = preset.ClockTime,
		}):Play()
	else
		Lighting.Ambient = preset.Ambient
		Lighting.OutdoorAmbient = preset.OutdoorAmbient
		Lighting.Brightness = preset.Brightness
		Lighting.ClockTime = preset.ClockTime
	end

	if preset.FogColor then
		Lighting.FogColor = preset.FogColor
	end
	if preset.FogEnd then
		Lighting.FogEnd = preset.FogEnd
	end
	if preset.FogStart then
		Lighting.FogStart = preset.FogStart
	end

	-- Atmosphere
	if preset.AtmosphereDensity then
		local atmo = getOrCreate("Atmosphere", "Atmosphere", Lighting) :: Atmosphere
		atmo.Density = preset.AtmosphereDensity
		if preset.AtmosphereColor then
			atmo.Color = preset.AtmosphereColor
		end
		if preset.AtmosphereDecay then
			atmo.Decay = preset.AtmosphereDecay
		end
		if preset.AtmosphereGlare then
			atmo.Glare = preset.AtmosphereGlare
		end
		if preset.AtmosphereHaze then
			atmo.Haze = preset.AtmosphereHaze
		end
		if preset.AtmosphereOffset then
			atmo.Offset = preset.AtmosphereOffset
		end
	end

	-- Bloom
	if preset.BloomIntensity then
		local bloom = getOrCreate("BloomEffect", "Bloom", Lighting) :: BloomEffect
		bloom.Intensity = preset.BloomIntensity
		if preset.BloomSize then
			bloom.Size = preset.BloomSize
		end
		if preset.BloomThreshold then
			bloom.Threshold = preset.BloomThreshold
		end
	end

	-- ColorCorrection
	if preset.ColorCorrectionBrightness then
		local cc = getOrCreate("ColorCorrectionEffect", "ColorCorrection", Lighting) :: ColorCorrectionEffect
		cc.Brightness = preset.ColorCorrectionBrightness
		if preset.ColorCorrectionContrast then
			cc.Contrast = preset.ColorCorrectionContrast
		end
		if preset.ColorCorrectionSaturation then
			cc.Saturation = preset.ColorCorrectionSaturation
		end
		if preset.ColorCorrectionTintColor then
			cc.TintColor = preset.ColorCorrectionTintColor
		end
	end

	-- SunRays
	if preset.SunRaysIntensity then
		local sr = getOrCreate("SunRaysEffect", "SunRays", Lighting) :: SunRaysEffect
		sr.Intensity = preset.SunRaysIntensity
		if preset.SunRaysSpread then
			sr.Spread = preset.SunRaysSpread
		end
	end

	-- DepthOfField
	if preset.DepthOfFieldFocusDistance then
		local dof = getOrCreate("DepthOfFieldEffect", "DepthOfField", Lighting) :: DepthOfFieldEffect
		dof.FocusDistance = preset.DepthOfFieldFocusDistance
		if preset.DepthOfFieldFarIntensity then
			dof.FarIntensity = preset.DepthOfFieldFarIntensity
		end
		if preset.DepthOfFieldInFocusRadius then
			dof.InFocusRadius = preset.DepthOfFieldInFocusRadius
		end
		if preset.DepthOfFieldNearIntensity then
			dof.NearIntensity = preset.DepthOfFieldNearIntensity
		end
	end
end

function LightingPresets.getPresetNames(): { string }
	local names = {}
	for name in PRESETS do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

return LightingPresets
