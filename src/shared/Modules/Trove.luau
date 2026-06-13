--!strict
-- Trove: Cleanup utility for managing instance lifecycles
-- Collects objects, connections, and functions for batch cleanup

local Trove = {}
Trove.__index = Trove

export type Trove = typeof(setmetatable(
	{} :: {
		_items: { any },
	},
	Trove
))

function Trove.new(): Trove
	return setmetatable({
		_items = {},
	}, Trove)
end

function Trove:Add(item: any): any
	table.insert(self._items, item)
	return item
end

function Trove:Connect(signal: RBXScriptSignal, callback: (...any) -> ()): RBXScriptConnection
	local connection = signal:Connect(callback)
	table.insert(self._items, connection)
	return connection
end

function Trove:AddPromise(promise: any): any
	table.insert(self._items, promise)
	return promise
end

function Trove:Clean()
	for _, item in self._items do
		if typeof(item) == "RBXScriptConnection" then
			item:Disconnect()
		elseif typeof(item) == "Instance" then
			item:Destroy()
		elseif type(item) == "function" then
			item()
		elseif type(item) == "table" then
			if item.Destroy then
				item:Destroy()
			elseif item.Disconnect then
				item:Disconnect()
			elseif item.DisconnectAll then
				item:DisconnectAll()
			end
		end
	end
	table.clear(self._items)
end

function Trove:Destroy()
	self:Clean()
end

return Trove
