--!strict
-- BloomAnimationController: Plays growth animations when seeds are planted
-- Particle bursts, scale tweens, camera shake, sound triggers

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local BloomAnimationController = {}

local AffinityConfig = require(ReplicatedStorage.Shared.Config.AffinityConfig)

-- Particle burst on bloom
local function createBloomBurst(position: Vector3, affinity: string)
	local affinityData = AffinityConfig.GetAffinity(affinity)
	local color = if affinityData then affinityData.color else Color3.fromRGB(200, 200, 200)

	-- Create temporary part for particle emission
	local emitPart = Instance.new("Part")
	emitPart.Size = Vector3.new(1, 1, 1)
	emitPart.Position = position
	emitPart.Anchored = true
	emitPart.CanCollide = false
	emitPart.Transparency = 1
	emitPart.Parent = workspace

	-- Growth burst particles
	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(0.5, 1.5)
	emitter.Speed = NumberRange.new(4, 10)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.5, 1.5),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.7, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
	})
	emitter.LightEmission = 0.8
	emitter.Drag = 3
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Parent = emitPart

	-- Emit burst
	emitter:Emit(25)

	-- Rising ring effect
	local ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.2, 2, 2)
	ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	ring.Anchored = true
	ring.CanCollide = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.3
	ring.CastShadow = false
	ring.Parent = workspace

	-- Expand and fade the ring
	TweenService:Create(ring, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.2, 15, 15),
		Transparency = 1,
		Position = position + Vector3.new(0, 5, 0),
	}):Play()

	-- Cleanup
	task.delay(2, function()
		emitPart:Destroy()
		ring:Destroy()
	end)
end

-- Camera shake effect.
-- Self-restoring: applies the shake via Humanoid.CameraOffset so it never fights the
-- camera script (which owns camera.CFrame). The offset always lerps back to zero on
-- completion, so there is no cumulative drift.
local function cameraShake(intensity: number, duration: number)
	local Players = game:GetService("Players")
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local startTime = tick()
	local connection: RBXScriptConnection
	connection = game:GetService("RunService").RenderStepped:Connect(function()
		local elapsed = tick() - startTime
		if elapsed > duration then
			humanoid.CameraOffset = Vector3.zero
			connection:Disconnect()
			return
		end

		local decay = 1 - (elapsed / duration)
		local shakeX = (math.random() - 0.5) * intensity * decay
		local shakeY = (math.random() - 0.5) * intensity * decay
		humanoid.CameraOffset = Vector3.new(shakeX, shakeY, 0)
	end)
end

function BloomAnimationController.Init(_player: Player)
	-- Nothing to init
end

function BloomAnimationController.Start()
	local events = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Events")

	events.BloomStateUpdated.OnClientEvent:Connect(function(data: any)
		local bloomPointId = data.bloomPointId
		local affinity = data.affinity or ""

		-- Find the bloom point in the world
		for _, marker in CollectionService:GetTagged("BloomPoint") do
			if marker:GetAttribute("BloomPointId") == bloomPointId then
				createBloomBurst(marker.Position, affinity)

				-- Gentle camera shake for local player only
				local Players = game:GetService("Players")
				local localPlayer = Players.LocalPlayer
				if data.planterUserId == localPlayer.UserId then
					cameraShake(0.15, 0.3)
				end

				-- Update bloom point visual
				if marker:IsA("BasePart") then
					local currentBloom = data.newBloom or 0
					local maxBloom = marker:GetAttribute("MaxBloom") :: number? or 100
					local percent = currentBloom / maxBloom

					-- Bloom point marker gets brighter as it fills
					local affinityData = AffinityConfig.GetAffinity(affinity)
					if affinityData and percent > 0 then
						TweenService:Create(marker, TweenInfo.new(0.5), {
							Color = affinityData.color,
							Transparency = 0.6 - (percent * 0.4), -- More opaque as it fills
						}):Play()
					end
				end

				break
			end
		end
	end)
end

return BloomAnimationController
