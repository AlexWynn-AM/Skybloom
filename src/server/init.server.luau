--!strict
-- Skybloom server bootstrap
-- Creates all Remotes, initializes services, builds the world

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create Remote containers
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local Events = Instance.new("Folder")
Events.Name = "Events"
Events.Parent = Remotes

local Functions = Instance.new("Folder")
Functions.Name = "Functions"
Functions.Parent = Remotes

-- Create all RemoteEvents
local eventNames = {
	-- Client → Server (player actions)
	"CollectEssence",
	"PlantSeed",
	"RequestAffinity",
	"CycleAffinity",
	"CompleteTutorial",
	-- Server → Client (state replication)
	"BloomStateUpdated",
	"BloomStateBulk",
	"EssenceOrbSpawned",
	"EssenceOrbCollected",
	"EssenceUpdated",
	"AffinityAssigned",
	"IslandUnlocked",
	"BloomTogetherTriggered",
	"TutorialStep",
	"Notification",
}

for _, name in eventNames do
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = Events
end

-- Create all RemoteFunctions
local functionNames = {
	"GetWorldState",
	"GetPlayerStats",
}

for _, name in functionNames do
	local remote = Instance.new("RemoteFunction")
	remote.Name = name
	remote.Parent = Functions
end

print("[Skybloom] Remotes created")

-- Initialize all services (Init phase — no cross-service calls)
local Services = ServerScriptService.Server.Services
local loadedServices = {}

for _, module in Services:GetChildren() do
	if module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if not ok then
			warn("[Skybloom] Failed to require service", module.Name, ":", result)
			continue
		end
		local service = result
		loadedServices[module.Name] = service
		if service.Init then
			local initOk, initErr = pcall(service.Init)
			if not initOk then
				warn("[Skybloom] Failed to Init service", module.Name, ":", initErr)
			end
		end
	end
end

print("[Skybloom] Services initialized")

-- Build the world (after services init, before services start)
local Builders = ServerScriptService.Server.Builders
local WorldBuilder = require(Builders.WorldBuilder)
local buildOk, buildErr = pcall(WorldBuilder.Build)
if not buildOk then
	warn("[Skybloom] WorldBuilder.Build() FAILED:", buildErr)
end

print("[Skybloom] World built")

-- Start all services (Start phase — cross-service calls OK, world exists)
for name, service in loadedServices do
	if service.Start then
		task.spawn(service.Start)
	end
end

-- Wire up RemoteFunction handlers
local WorldStateService = loadedServices.WorldStateService
local PlayerDataService = loadedServices.PlayerDataService
local AffinityService = loadedServices.AffinityService

local functions = ReplicatedStorage.Remotes.Functions

functions.GetWorldState.OnServerInvoke = function(_player: Player)
	if WorldStateService then
		return WorldStateService.GetSnapshot()
	end
	return nil
end

functions.GetPlayerStats.OnServerInvoke = function(plr: Player)
	local data = nil
	if PlayerDataService then
		data = PlayerDataService.GetData(plr)
	end
	local aff = ""
	if AffinityService then
		aff = AffinityService.GetAffinity(plr)
	end
	return {
		essence = data and data.essence or 0,
		affinity = aff,
		totalPlanted = data and data.totalEssencePlanted or 0,
		bloomContributions = data and data.bloomContributions or {},
	}
end

-- Send bulk bloom state to players on join
local Players = game:GetService("Players")
Players.PlayerAdded:Connect(function(player: Player)
	-- Brief delay for client to initialize
	task.wait(2)
	if WorldStateService and player.Parent then
		local events = ReplicatedStorage.Remotes.Events
		events.BloomStateBulk:FireClient(player, WorldStateService.GetSnapshot())
	end
end)

print("[Skybloom] Server ready")
