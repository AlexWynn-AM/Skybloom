--!strict
-- EssenceController: Renders essence orbs with floating animation and handles collection

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local EssenceController = {}

local ORB_TAG = "EssenceOrb" -- server-side CollectionService tag on each orb part
local COLLECT_RANGE = 8 -- Visual prompt range (slightly less than server range for responsiveness)
local BOB_SPEED = 2 -- oscillation speed
local BOB_HEIGHT = 0.8 -- studs up/down
local ROTATION_SPEED = 1 -- radians per second

local player: Player = nil :: any
-- Base (un-animated) position per orb, keyed by orbId. Maintained by spawn/collect
-- events and the CollectionService tag lifecycle rather than a per-frame world scan.
local orbBasePositions: { [string]: Vector3 } = {}
-- Live set of tagged orb parts, keyed by orbId.
local orbParts: { [string]: BasePart } = {}
local nearestOrb: BasePart? = nil

local function registerOrb(orb: Instance)
	if not orb:IsA("BasePart") then
		return
	end
	local orbId = orb:GetAttribute("EssenceOrbId") :: string?
	if not orbId then
		return
	end
	orbParts[orbId] = orb
	if orbBasePositions[orbId] == nil then
		orbBasePositions[orbId] = orb.Position
	end
end

local function unregisterOrb(orbId: string?)
	if not orbId then
		return
	end
	orbParts[orbId] = nil
	orbBasePositions[orbId] = nil
end

function EssenceController.Init(plr: Player)
	player = plr
end

function EssenceController.Start()
	local events = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Events")

	-- Seed the orb set from any orbs already present, then track tag add/remove.
	for _, orb in CollectionService:GetTagged(ORB_TAG) do
		registerOrb(orb)
	end
	CollectionService:GetInstanceAddedSignal(ORB_TAG):Connect(registerOrb)
	CollectionService:GetInstanceRemovedSignal(ORB_TAG):Connect(function(orb: Instance)
		unregisterOrb(orb:GetAttribute("EssenceOrbId") :: string?)
	end)

	-- Track orb spawns (records the authoritative base position before the part bobs)
	events.EssenceOrbSpawned.OnClientEvent:Connect(function(data: any)
		local orbId = data.orbId
		local position = data.position
		if orbId and position then
			orbBasePositions[orbId] = position
		end
	end)

	-- Track orb collections
	events.EssenceOrbCollected.OnClientEvent:Connect(function(data: any)
		unregisterOrb(data.orbId)

		-- Play collection VFX
		-- TODO: Particle burst at orb position
	end)

	-- Animate orbs every frame (iterates the maintained set, not a world scan)
	RunService.RenderStepped:Connect(function()
		local t = tick()
		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?

		nearestOrb = nil
		local nearestDist = COLLECT_RANGE

		for orbId, orb in orbParts do
			if not orb.Parent then
				continue
			end

			local basePos = orbBasePositions[orbId] or orb.Position
			orbBasePositions[orbId] = basePos

			-- Bob animation
			local bobOffset = math.sin(t * BOB_SPEED + (basePos.X + basePos.Z) * 0.1) * BOB_HEIGHT
			local rotation = t * ROTATION_SPEED

			orb.CFrame = CFrame.new(basePos.X, basePos.Y + bobOffset, basePos.Z) * CFrame.Angles(0, rotation, 0)

			-- Check proximity for collection
			if rootPart then
				local dist = (rootPart.Position - basePos).Magnitude
				if dist < nearestDist then
					nearestDist = dist
					nearestOrb = orb
				end
			end
		end
	end)

	-- Single InputBegan handler: click/tap OR 'E' key collects the nearest orb.
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end

		local isCollectInput = input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.E
		if not isCollectInput then
			return
		end

		if nearestOrb then
			local orbId = nearestOrb:GetAttribute("EssenceOrbId") :: string?
			if orbId then
				events.CollectEssence:FireServer(orbId)
			end
		end
	end)
end

return EssenceController
