--!strict
-- Skybloom type definitions

export type AffinityType = "Flora" | "Crystal" | "Aqua" | "Luminance"

export type BiomeType = "hearth" | "verdant_rise" | "crystal_depths" | "coral_shallows" | "starlight_canopy"

export type VisualStage = number -- 0=Barren, 1=Sprouting, 2=Growing, 3=Thriving, 4=Radiant

export type BloomPointState = {
	currentBloom: number,
	affinity: string,
	lastPlantedBy: number,
	lastPlantedAt: number,
}

export type IslandState = {
	bloomPoints: { [string]: BloomPointState },
	totalBloom: number,
	maxBloom: number,
}

export type WorldState = {
	version: number,
	islands: { [string]: IslandState },
	biomesUnlocked: { [string]: boolean },
	totalBloomEver: number,
	uniqueGardeners: number,
}

export type PlayerData = {
	essence: number,
	affinity: string,
	totalEssencePlanted: number,
	bloomContributions: { [string]: number },
	tutorialComplete: boolean,
	biomesVisited: { [string]: boolean },
	settings: PlayerSettings,
	firstJoinTimestamp: number,
	lastPlayedTimestamp: number,
	playTimeSeconds: number,
}

export type PlayerSettings = {
	musicVolume: number,
	sfxVolume: number,
	particleQuality: string,
}

export type IslandConfig = {
	id: string,
	biome: BiomeType,
	position: Vector3,
	radius: number,
	thickness: number,
	shapeSeed: number,
	surfaceDetailCount: number,
	stalactiteCount: number,
	bloomPointCount: number,
	essenceSpawnCount: number,
}

export type AffinityDef = {
	id: AffinityType,
	displayName: string,
	color: Color3,
	colorSecondary: Color3,
	particleRecipe: string,
	growthMaterial: Enum.Material,
	description: string,
}

export type BloomPointArchetype = {
	name: string,
	affinity: AffinityType | "Any",
	maxBloom: number,
	growthStages: number,
	baseEssenceCost: number,
	description: string,
}

export type BiomeUnlockCondition = {
	biome: BiomeType,
	prerequisiteBiome: BiomeType,
	bloomThreshold: number,
}

return nil
