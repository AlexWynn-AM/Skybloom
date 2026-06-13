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
	-- Server → Client (state replication)
	"BloomStateUpdated",
	"BloomStateBulk",
	"EssenceOrbSpawned",
	"EssenceOrbCollected",
	"EssenceUpdated",
	"AffinityAssigned",
	"IslandUnlocked",
	"BloomTogetherTriggered",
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

-- Explicit service order so Init/Start run leaf-first (dependencies before dependents)
-- rather than relying on arbitrary GetChildren() ordering. Any service module not
-- listed here is still loaded afterwards, so adding one cannot silently drop it.
local SERVICE_ORDER = {
	"PlayerDataService",
	"WorldStateService",
	"AffinityService",
	"EssenceService",
	"IslandUnlockService",
	"BloomTogetherService",
	"BloomService",
}

local Services = ServerScriptService.Server.Services

local orderedModules: { ModuleScript } = {}
local seen: { [string]: boolean } = {}
for _, name in SERVICE_ORDER do
	local module = Services:FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		table.insert(orderedModules, module)
		seen[name] = true
	else
		warn("[Skybloom] SERVICE_ORDER lists unknown service", name)
	end
end
for _, module in Services:GetChildren() do
	if module:IsA("ModuleScript") and not seen[module.Name] then
		warn("[Skybloom] Service", module.Name, "not in SERVICE_ORDER; loading last")
		table.insert(orderedModules, module)
	end
end

-- Initialize all services (Init phase — no cross-service calls)
local loadedServices = {}
local startOrder: { any } = {}

for _, module in orderedModules do
	local ok, result = pcall(require, module)
	if not ok then
		warn("[Skybloom] Failed to require service", module.Name, ":", result)
		continue
	end
	local service = result
	loadedServices[module.Name] = service
	table.insert(startOrder, service)
	if service.Init then
		local initOk, initErr = pcall(service.Init)
		if not initOk then
			warn("[Skybloom] Failed to Init service", module.Name, ":", initErr)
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

-- Start all services (Start phase — cross-service calls OK, world exists), in order
for _, service in startOrder do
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

-- Note: clients fetch initial world state themselves via the GetWorldState
-- RemoteFunction on join, so no fragile timed push is needed here. WorldStateService
-- broadcasts BloomStateBulk after a cross-server merge to keep everyone in sync.

print("[Skybloom] Server ready")
