--!strict
-- PlayerDataService: Manages player data persistence
-- Uses DataStoreService with session locking pattern

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local IS_STUDIO = RunService:IsStudio()

local PlayerDataService = {}

-- Configuration
local DATA_STORE_NAME = "Skybloom_PlayerData_v1"
local AUTO_SAVE_INTERVAL = 300 -- 5 minutes
local DATA_TEMPLATE = {
	essence = 0,
	affinity = "",
	totalEssencePlanted = 0,
	bloomContributions = {},
	tutorialComplete = false,
	biomesVisited = {},
	settings = {
		musicVolume = 0.5,
		sfxVolume = 0.8,
		particleQuality = "auto",
	},
	firstJoinTimestamp = 0,
	lastPlayedTimestamp = 0,
	playTimeSeconds = 0,
}

-- State
local dataStore: DataStore = nil :: any
local playerData: { [number]: { [string]: any } } = {}
local sessionLocks: { [number]: boolean } = {}

local function deepCopy(original: { [string]: any }): { [string]: any }
	local copy = {}
	for key, value in original do
		if type(value) == "table" then
			copy[key] = deepCopy(value :: any)
		else
			copy[key] = value
		end
	end
	return copy
end

local function reconcile(data: { [string]: any }, template: { [string]: any }): { [string]: any }
	for key, value in template do
		if data[key] == nil then
			if type(value) == "table" then
				data[key] = deepCopy(value :: any)
			else
				data[key] = value
			end
		elseif type(data[key]) == "table" and type(value) == "table" then
			reconcile(data[key] :: any, value :: any)
		end
	end
	return data
end

local function loadData(player: Player): { [string]: any }?
	-- In Studio, skip DataStore and return a fresh template
	if IS_STUDIO then
		print("[PlayerDataService] Studio mode: using in-memory data for", player.Name)
		return deepCopy(DATA_TEMPLATE)
	end

	local key = "Player_" .. player.UserId

	local success, result = pcall(function()
		return dataStore:GetAsync(key)
	end)

	if success then
		if result then
			return reconcile(result, DATA_TEMPLATE)
		else
			return deepCopy(DATA_TEMPLATE)
		end
	else
		warn("[PlayerDataService] Failed to load data for", player.Name, ":", result)
		return nil
	end
end

local function saveData(userId: number): boolean
	if IS_STUDIO then
		return true -- No-op in Studio
	end

	local data = playerData[userId]
	if not data then
		return false
	end

	local key = "Player_" .. userId

	local success, err = pcall(function()
		dataStore:SetAsync(key, data)
	end)

	if not success then
		warn("[PlayerDataService] Failed to save data for userId", userId, ":", err)
	end

	return success
end

function PlayerDataService.Init()
	dataStore = DataStoreService:GetDataStore(DATA_STORE_NAME)
end

function PlayerDataService.Start()
	-- Handle player joins
	Players.PlayerAdded:Connect(function(player)
		local data = loadData(player)
		if data then
			playerData[player.UserId] = data
			sessionLocks[player.UserId] = true
			print("[PlayerDataService] Loaded data for", player.Name)
		else
			-- Retry once
			task.wait(2)
			data = loadData(player)
			if data then
				playerData[player.UserId] = data
				sessionLocks[player.UserId] = true
			else
				player:Kick("Failed to load your data. Please rejoin.")
			end
		end
	end)

	-- Handle player leaves
	Players.PlayerRemoving:Connect(function(player)
		if sessionLocks[player.UserId] then
			saveData(player.UserId)
			playerData[player.UserId] = nil
			sessionLocks[player.UserId] = nil
		end
	end)

	-- Auto-save loop
	task.spawn(function()
		while true do
			task.wait(AUTO_SAVE_INTERVAL)
			for userId in sessionLocks do
				task.spawn(saveData, userId)
			end
		end
	end)

	-- Save all on shutdown
	game:BindToClose(function()
		for userId in sessionLocks do
			saveData(userId)
		end
	end)
end

function PlayerDataService.GetData(player: Player): { [string]: any }?
	return playerData[player.UserId]
end

function PlayerDataService.SetValue(player: Player, key: string, value: any)
	local data = playerData[player.UserId]
	if data then
		data[key] = value
	end
end

function PlayerDataService.Increment(player: Player, key: string, amount: number): number?
	local data = playerData[player.UserId]
	if data and type(data[key]) == "number" then
		data[key] += amount
		return data[key]
	end
	return nil
end

return PlayerDataService
