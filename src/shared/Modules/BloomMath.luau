--!strict
-- BloomMath: Pure math functions for bloom calculations

local BloomMath = {}

-- Visual stage thresholds
local STAGE_THRESHOLDS = { 0, 0.01, 0.25, 0.50, 0.75 }
-- Stage 0: Barren (0%)
-- Stage 1: Sprouting (1-24%)
-- Stage 2: Growing (25-49%)
-- Stage 3: Thriving (50-74%)
-- Stage 4: Radiant (75-100%)

local STAGE_NAMES = { "Barren", "Sprouting", "Growing", "Thriving", "Radiant" }

-- Calculate bloom percentage (0 to 1) from total and max bloom
function BloomMath.calculateBloomPercent(totalBloom: number, maxBloom: number): number
	if maxBloom <= 0 then
		return 0
	end
	return math.clamp(totalBloom / maxBloom, 0, 1)
end

-- Get visual stage (0-4) from bloom percentage (0-1)
function BloomMath.getVisualStage(bloomPercent: number): number
	local stage = 0
	for i = #STAGE_THRESHOLDS, 1, -1 do
		if bloomPercent >= STAGE_THRESHOLDS[i] then
			stage = i - 1
			break
		end
	end
	return stage
end

-- Get stage display name
function BloomMath.getStageName(stage: number): string
	return STAGE_NAMES[stage + 1] or "Unknown"
end

-- Calculate bloom together multiplier from unique affinity count
function BloomMath.getBloomMultiplier(uniqueAffinityCount: number): number
	if uniqueAffinityCount <= 1 then
		return 1.0
	end
	return 1.0 + (uniqueAffinityCount - 1) * 0.5
	-- 2 affinities = 1.5x, 3 = 2.0x, 4 = 2.5x
end

-- Calculate biome-wide bloom percentage from a table of island states
function BloomMath.calculateBiomeBloom(islandStates: { { totalBloom: number, maxBloom: number } }): number
	local totalBloom = 0
	local totalMax = 0
	for _, island in islandStates do
		totalBloom += island.totalBloom
		totalMax += island.maxBloom
	end
	return BloomMath.calculateBloomPercent(totalBloom, totalMax)
end

-- Interpolation factor for visual transitions (0 to 1)
-- Maps bloom percent to a visual intensity with easing
function BloomMath.visualIntensity(bloomPercent: number): number
	-- Quadratic ease-in: slow start, accelerates as bloom increases
	-- Makes early restoration feel meaningful, late restoration feel spectacular
	return bloomPercent * bloomPercent
end

-- Color lerp helper (gray to vivid based on bloom)
local BARREN_GRAY = Color3.fromRGB(120, 115, 110)

function BloomMath.getBloomColor(vividColor: Color3, bloomPercent: number): Color3
	local t = BloomMath.visualIntensity(bloomPercent)
	return BARREN_GRAY:Lerp(vividColor, t)
end

BloomMath.BARREN_GRAY = BARREN_GRAY

return BloomMath
