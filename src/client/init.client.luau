--!strict
-- Client bootstrap script
-- Initializes all client-side controllers

local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")

local player = Players.LocalPlayer

-- Require all controllers
local Controllers = script.Controllers
for _, module in Controllers:GetChildren() do
	if module:IsA("ModuleScript") then
		local controller = require(module)
		if controller.Init then
			controller.Init(player)
		end
	end
end

-- Start all controllers after initialization
for _, module in Controllers:GetChildren() do
	if module:IsA("ModuleScript") then
		local controller = require(module)
		if controller.Start then
			task.spawn(controller.Start)
		end
	end
end

print("[Client] All controllers initialized")
