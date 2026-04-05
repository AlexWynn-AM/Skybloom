--!strict
-- Server bootstrap script
-- Initializes all server-side services

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create RemoteEvent/RemoteFunction containers
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local Events = Instance.new("Folder")
Events.Name = "Events"
Events.Parent = Remotes

local Functions = Instance.new("Folder")
Functions.Name = "Functions"
Functions.Parent = Remotes

-- Require all services
local Services = ServerScriptService.Server.Services
for _, module in Services:GetChildren() do
	if module:IsA("ModuleScript") then
		local service = require(module)
		if service.Init then
			service.Init()
		end
	end
end

-- Start all services after initialization
for _, module in Services:GetChildren() do
	if module:IsA("ModuleScript") then
		local service = require(module)
		if service.Start then
			task.spawn(service.Start)
		end
	end
end

print("[Server] All services initialized")
