--!strict
-- Shared type definitions used across client and server

export type PlayerData = {
	coins: number,
	level: number,
	xp: number,
	inventory: { string },
	settings: PlayerSettings,
}

export type PlayerSettings = {
	musicVolume: number,
	sfxVolume: number,
}

export type ItemData = {
	id: string,
	name: string,
	description: string,
	rarity: ItemRarity,
	icon: string,
}

export type ItemRarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary"

export type ZoneConfig = {
	name: string,
	displayName: string,
	ambientColor: Color3,
	fogEnd: number,
	musicId: string,
	spawnPoint: CFrame,
}

return nil
