--!strict
-- PlayerDataService: Manages player data persistence via ProfileStore.
-- ProfileStore provides real cross-server session locking, periodic auto-saving,
-- reconciliation against the template, and BindToClose handling — replacing the
-- previous hand-rolled DataStore + boolean "session lock" which could lose data
-- on rejoin or concurrent-server writes.

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)

local PlayerDataService = {}

local DATA_STORE_NAME = "Skybloom_PlayerData_v1"

-- The canonical shape of a player's saved data. Reconcile() fills any missing
-- keys on load, so adding a field here is backward-compatible.
export type PlayerData = {
	essence: number,
	affinity: string,
	totalEssencePlanted: number,
	hasGardened: boolean,
	bloomContributions: { [string]: number },
	tutorialComplete: boolean,
	biomesVisited: { [string]: boolean },
	settings: {
		musicVolume: number,
		sfxVolume: number,
		particleQuality: string,
	},
	firstJoinTimestamp: number,
	lastPlayedTimestamp: number,
	playTimeSeconds: number,
}

local DATA_TEMPLATE: PlayerData = {
	essence = 0,
	affinity = "",
	totalEssencePlanted = 0,
	hasGardened = false,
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

local playerStore = ProfileStore.New(DATA_STORE_NAME, DATA_TEMPLATE)
-- Profiles for the currently-connected players, keyed by player.
local profiles: { [Player]: any } = {}

local function onPlayerAdded(player: Player)
	local profile = playerStore:StartSessionAsync(`Player_{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		-- Only reached when the server is shutting down or the session could not start.
		player:Kick("Failed to load your data. Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId) -- GDPR association
	profile:Reconcile() -- fill in any keys added to DATA_TEMPLATE since last save

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your data session ended. Please rejoin.")
	end)

	if player.Parent == Players then
		profiles[player] = profile
		profile.Data.lastPlayedTimestamp = os.time()
		if profile.Data.firstJoinTimestamp == 0 then
			profile.Data.firstJoinTimestamp = os.time()
		end
		print("[PlayerDataService] Loaded data for", player.Name)
	else
		-- Player left before the session finished starting.
		profile:EndSession()
	end
end

function PlayerDataService.Init() end

function PlayerDataService.Start()
	-- Catch players who joined before this connection was made.
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)

	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			profile:EndSession() -- final save + release the session lock
		end
	end)
	-- Note: ProfileStore handles periodic auto-saving and BindToClose internally.
end

function PlayerDataService.GetData(player: Player): PlayerData?
	local profile = profiles[player]
	if profile then
		return profile.Data
	end
	return nil
end

function PlayerDataService.SetValue(player: Player, key: string, value: any)
	local data = PlayerDataService.GetData(player)
	if data then
		(data :: any)[key] = value
	end
end

function PlayerDataService.Increment(player: Player, key: string, amount: number): number?
	local data = PlayerDataService.GetData(player)
	if data and type((data :: any)[key]) == "number" then
		(data :: any)[key] += amount
		return (data :: any)[key]
	end
	return nil
end

return PlayerDataService
