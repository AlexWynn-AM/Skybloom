--!strict
-- Client bootstrap script
-- Initializes all client-side controllers

local Players = game:GetService("Players")

local player = Players.LocalPlayer

-- Require every controller once. A failure in one controller is isolated so it
-- does not abort the whole bootstrap (which would silently disable every
-- controller after it).
local controllers: { { name: string, module: any } } = {}
for _, module in script.Controllers:GetChildren() do
	if module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok then
			table.insert(controllers, { name = module.Name, module = result })
		else
			warn("[Client] Failed to require controller", module.Name, "-", result)
		end
	end
end

-- Init phase
for _, entry in controllers do
	if entry.module.Init then
		local ok, err = pcall(entry.module.Init, player)
		if not ok then
			warn("[Client] Init failed for", entry.name, "-", err)
		end
	end
end

-- Start phase (each in its own thread so a yield/error in one does not block others)
for _, entry in controllers do
	if entry.module.Start then
		task.spawn(function()
			local ok, err = pcall(entry.module.Start)
			if not ok then
				warn("[Client] Start failed for", entry.name, "-", err)
			end
		end)
	end
end

print("[Client] All controllers initialized")
