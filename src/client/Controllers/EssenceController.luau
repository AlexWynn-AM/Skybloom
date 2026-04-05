--!strict
-- EssenceController: Renders essence orbs with floating animation and handles collection

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local EssenceController = {}

local COLLECT_RANGE = 8 -- Visual prompt range (slightly less than server range for responsiveness)
local BOB_SPEED = 2 -- oscillation speed
local BOB_HEIGHT = 0.8 -- studs up/down
local ROTATION_SPEED = 1 -- radians per second

local player: Player = nil :: any
local orbBasePositions: { [string]: Vector3 } = {}
local collectPromptShowing = false
local nearestOrb: BasePart? = nil

function EssenceController.Init(plr: Player)
	player = plr
end

function EssenceController.Start()
	local events = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Events")

	-- Track orb spawns
	events.EssenceOrbSpawned.OnClientEvent:Connect(function(data: any)
		local orbId = data.orbId
		local position = data.position
		if orbId and position then
			orbBasePositions[orbId] = position
		end
	end)

	-- Track orb collections
	events.EssenceOrbCollected.OnClientEvent:Connect(function(data: any)
		local orbId = data.orbId
		if orbId then
			orbBasePositions[orbId] = nil

			-- Play collection VFX
			-- TODO: Particle burst at orb position
		end
	end)

	-- Animate orbs every frame
	RunService.RenderStepped:Connect(function(dt: number)
		local t = tick()
		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?

		nearestOrb = nil
		local nearestDist = COLLECT_RANGE

		-- Animate all visible orbs
		local worldFolder = workspace:FindFirstChild("World")
		if not worldFolder then
			return
		end

		for _, child in worldFolder:GetChildren() do
			if not child:IsA("BasePart") then
				continue
			end

			local orbId = child:GetAttribute("EssenceOrbId") :: string?
			if not orbId then
				continue
			end

			local basePos = orbBasePositions[orbId] or child.Position
			orbBasePositions[orbId] = basePos

			-- Bob animation
			local bobOffset = math.sin(t * BOB_SPEED + (basePos.X + basePos.Z) * 0.1) * BOB_HEIGHT
			local rotation = t * ROTATION_SPEED

			child.CFrame = CFrame.new(basePos.X, basePos.Y + bobOffset, basePos.Z)
				* CFrame.Angles(0, rotation, 0)

			-- Check proximity for collection
			if rootPart then
				local dist = (rootPart.Position - basePos).Magnitude
				if dist < nearestDist then
					nearestDist = dist
					nearestOrb = child :: BasePart
				end
			end
		end
	end)

	-- Handle click/tap to collect nearest orb
	local UserInputService = game:GetService("UserInputService")
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			if nearestOrb then
				local orbId = nearestOrb:GetAttribute("EssenceOrbId") :: string?
				if orbId then
					events.CollectEssence:FireServer(orbId)
				end
			end
		end
	end)

	-- Also collect with 'E' key
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.E and nearestOrb then
			local orbId = nearestOrb:GetAttribute("EssenceOrbId") :: string?
			if orbId then
				events.CollectEssence:FireServer(orbId)
			end
		end
	end)
end

return EssenceController
