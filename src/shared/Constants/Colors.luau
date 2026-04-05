--!strict
-- Color palette constants for consistent visual design
-- Based on the 60/30/10 rule: 60% primary, 30% secondary, 10% accent

local Colors = {}

-- Affinity colors
Colors.Affinity = {
	Flora = Color3.fromRGB(80, 200, 80),
	Crystal = Color3.fromRGB(180, 100, 255),
	Aqua = Color3.fromRGB(60, 170, 255),
	Luminance = Color3.fromRGB(255, 210, 80),
}

-- Biome accent colors (for UI, not geometry)
Colors.Biome = {
	hearth = Color3.fromRGB(255, 220, 180),
	verdant_rise = Color3.fromRGB(120, 200, 100),
	crystal_depths = Color3.fromRGB(160, 120, 220),
	coral_shallows = Color3.fromRGB(100, 190, 220),
	starlight_canopy = Color3.fromRGB(180, 170, 240),
}

-- Bloom visual states
Colors.Bloom = {
	Barren = Color3.fromRGB(120, 115, 110),
	Essence = Color3.fromRGB(255, 240, 150),
	EssenceGlow = Color3.fromRGB(255, 255, 200),
}

-- Rarity colors (standard Roblox convention)
Colors.Rarity = {
	Common = Color3.fromRGB(180, 180, 180),
	Uncommon = Color3.fromRGB(80, 200, 80),
	Rare = Color3.fromRGB(60, 120, 255),
	Epic = Color3.fromRGB(180, 60, 255),
	Legendary = Color3.fromRGB(255, 180, 30),
}

-- UI colors
Colors.UI = {
	Background = Color3.fromRGB(20, 20, 25),
	BackgroundLight = Color3.fromRGB(35, 35, 45),
	Surface = Color3.fromRGB(45, 45, 55),
	Border = Color3.fromRGB(60, 60, 70),
	Text = Color3.fromRGB(240, 240, 245),
	TextMuted = Color3.fromRGB(150, 150, 160),
	Primary = Color3.fromRGB(60, 130, 255),
	PrimaryHover = Color3.fromRGB(80, 150, 255),
	Success = Color3.fromRGB(50, 200, 100),
	Warning = Color3.fromRGB(255, 180, 40),
	Error = Color3.fromRGB(240, 60, 60),
	Disabled = Color3.fromRGB(80, 80, 90),
}

-- Health/Status colors
Colors.Status = {
	HealthFull = Color3.fromRGB(50, 220, 80),
	HealthMid = Color3.fromRGB(255, 200, 40),
	HealthLow = Color3.fromRGB(240, 50, 50),
	Shield = Color3.fromRGB(60, 160, 255),
	Mana = Color3.fromRGB(100, 80, 255),
	XP = Color3.fromRGB(255, 220, 50),
}

-- Team colors
Colors.Teams = {
	Red = Color3.fromRGB(230, 50, 50),
	Blue = Color3.fromRGB(50, 100, 230),
	Green = Color3.fromRGB(50, 200, 80),
	Yellow = Color3.fromRGB(240, 210, 40),
}

-- Utility: lerp between two colors based on a 0-1 value
function Colors.lerp(a: Color3, b: Color3, t: number): Color3
	return a:Lerp(b, math.clamp(t, 0, 1))
end

-- Utility: get health bar color based on health percentage (0-1)
function Colors.healthColor(percent: number): Color3
	if percent > 0.6 then
		return Colors.Status.HealthFull
	elseif percent > 0.3 then
		return Colors.lerp(Colors.Status.HealthMid, Colors.Status.HealthFull, (percent - 0.3) / 0.3)
	else
		return Colors.lerp(Colors.Status.HealthLow, Colors.Status.HealthMid, percent / 0.3)
	end
end

return Colors
