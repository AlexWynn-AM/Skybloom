--!strict
-- Lightweight Signal implementation
-- Use for custom events within modules (not cross-network)

export type Connection = {
	Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	Connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Fire: (self: Signal<T...>, T...) -> (),
	Wait: (self: Signal<T...>) -> T...,
	DisconnectAll: (self: Signal<T...>) -> (),
}

local Signal = {}
Signal.__index = Signal

type CallbackEntry = {
	callback: (...any) -> (),
	once: boolean,
}

function Signal.new<T...>(): Signal<T...>
	local self = setmetatable({
		_connections = {} :: { CallbackEntry },
	}, Signal)
	return self :: any
end

function Signal:Connect(callback: (...any) -> ()): Connection
	local entry: CallbackEntry = { callback = callback, once = false }
	table.insert(self._connections, entry)

	return {
		Disconnect = function(_self: Connection)
			local index = table.find(self._connections, entry)
			if index then
				table.remove(self._connections, index)
			end
		end,
	}
end

function Signal:Once(callback: (...any) -> ()): Connection
	local entry: CallbackEntry = { callback = callback, once = true }
	table.insert(self._connections, entry)

	return {
		Disconnect = function(_self: Connection)
			local index = table.find(self._connections, entry)
			if index then
				table.remove(self._connections, index)
			end
		end,
	}
end

function Signal:Fire(...: any)
	local i = 1
	while i <= #self._connections do
		local entry = self._connections[i]
		task.spawn(entry.callback, ...)
		if entry.once then
			table.remove(self._connections, i)
		else
			i += 1
		end
	end
end

function Signal:Wait(): ...any
	local thread = coroutine.running()
	self:Once(function(...)
		coroutine.resume(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:DisconnectAll()
	table.clear(self._connections)
end

return Signal
