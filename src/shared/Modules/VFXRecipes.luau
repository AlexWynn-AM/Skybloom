--!strict
-- VFXRecipes: Pre-built particle effect configurations
-- Usage: local emitter = VFXRecipes.applyRecipe(part, "fire")

local VFXRecipes = {}

export type Recipe = {
	Rate: number?,
	Lifetime: NumberRange?,
	Speed: NumberRange?,
	Size: NumberSequence?,
	Transparency: NumberSequence?,
	Color: ColorSequence?,
	LightEmission: number?,
	LightInfluence: number?,
	SpreadAngle: Vector2?,
	Acceleration: Vector3?,
	Drag: number?,
	Rotation: NumberRange?,
	RotSpeed: NumberRange?,
	EmissionDirection: Enum.NormalId?,
	Texture: string?,
	Shape: Enum.ParticleEmitterShape?,
}

local RECIPES: { [string]: Recipe } = {
	fire = {
		Rate = 40,
		Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(3, 6),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 1.5),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(0.8, 0.6),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 50)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 100, 20)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 20, 10)),
		}),
		LightEmission = 1,
		LightInfluence = 0,
		SpreadAngle = Vector2.new(15, 15),
		EmissionDirection = Enum.NormalId.Top,
		Texture = "rbxasset://textures/particles/smoke_main.dds",
	},

	smoke = {
		Rate = 15,
		Lifetime = NumberRange.new(2, 4),
		Speed = NumberRange.new(1, 3),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 4),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(120, 120, 120)),
		LightEmission = 0,
		LightInfluence = 1,
		SpreadAngle = Vector2.new(30, 30),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-30, 30),
		EmissionDirection = Enum.NormalId.Top,
		Texture = "rbxasset://textures/particles/smoke_main.dds",
	},

	sparkle = {
		Rate = 20,
		Lifetime = NumberRange.new(0.5, 1.5),
		Speed = NumberRange.new(2, 5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 200)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 100)),
		}),
		LightEmission = 1,
		SpreadAngle = Vector2.new(180, 180),
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
	},

	dust = {
		Rate = 5,
		Lifetime = NumberRange.new(3, 6),
		Speed = NumberRange.new(0.2, 0.8),
		Size = NumberSequence.new(0.15, 0.3),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.7),
			NumberSequenceKeypoint.new(0.7, 0.7),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(200, 190, 170)),
		LightInfluence = 1,
		SpreadAngle = Vector2.new(180, 180),
		Drag = 2,
		Texture = "rbxasset://textures/particles/smoke_main.dds",
	},

	rain = {
		Rate = 100,
		Lifetime = NumberRange.new(0.5, 1),
		Speed = NumberRange.new(40, 60),
		Size = NumberSequence.new(0.05, 0.05),
		Transparency = NumberSequence.new(0.5),
		Color = ColorSequence.new(Color3.fromRGB(180, 200, 220)),
		LightInfluence = 1,
		EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(5, 5),
		Shape = Enum.ParticleEmitterShape.Box,
	},

	snow = {
		Rate = 30,
		Lifetime = NumberRange.new(4, 8),
		Speed = NumberRange.new(1, 3),
		Size = NumberSequence.new(0.1, 0.2),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 0.8),
		}),
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		LightInfluence = 1,
		EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(30, 30),
		Drag = 3,
		Shape = Enum.ParticleEmitterShape.Box,
	},

	impact = {
		Rate = 0, -- Burst only, use :Emit(count)
		Lifetime = NumberRange.new(0.2, 0.5),
		Speed = NumberRange.new(8, 15),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 200)),
		LightEmission = 0.8,
		SpreadAngle = Vector2.new(180, 180),
		Drag = 5,
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
	},

	heal = {
		Rate = 15,
		Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(2, 4),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.8),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 255, 100)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 255, 200)),
		}),
		LightEmission = 0.6,
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(30, 30),
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
	},

	-- Affinity bloom recipes (referenced by AffinityConfig.Affinities[*].particleRecipe).
	-- One per affinity, tuned to each aesthetic.

	bloom_flora = {
		-- Green leafy motes drifting upward.
		Rate = 18,
		Lifetime = NumberRange.new(1.5, 3),
		Speed = NumberRange.new(1, 3),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 220, 90)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 140, 60)),
		}),
		LightEmission = 0.3,
		LightInfluence = 0.5,
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(35, 35),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		Drag = 1.5,
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
	},

	bloom_crystal = {
		-- Sharp purple shards glinting outward.
		Rate = 16,
		Lifetime = NumberRange.new(0.8, 1.6),
		Speed = NumberRange.new(2, 5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.4),
			NumberSequenceKeypoint.new(0.6, 0.3),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 140, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 60, 200)),
		}),
		LightEmission = 0.8,
		LightInfluence = 0,
		SpreadAngle = Vector2.new(60, 60),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-80, 80),
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
	},

	bloom_aqua = {
		-- Blue water droplets rising and falling gently.
		Rate = 22,
		Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(1.5, 3.5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.4, 0.35),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 200, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 120, 200)),
		}),
		LightEmission = 0.4,
		LightInfluence = 0.7,
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(30, 30),
		Acceleration = Vector3.new(0, -6, 0),
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
	},

	bloom_luminance = {
		-- Warm gold light motes glowing softly.
		Rate = 20,
		Lifetime = NumberRange.new(1.2, 2.5),
		Speed = NumberRange.new(1, 2.5),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.45),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 230, 140)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 40)),
		}),
		LightEmission = 1,
		LightInfluence = 0,
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(45, 45),
		Drag = 1,
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
	},
}

function VFXRecipes.applyRecipe(parent: BasePart | Attachment, recipeName: string): ParticleEmitter?
	local recipe = RECIPES[recipeName]
	if not recipe then
		warn("[VFXRecipes] Unknown recipe:", recipeName)
		return nil
	end

	local emitter = Instance.new("ParticleEmitter")

	if recipe.Rate then
		emitter.Rate = recipe.Rate
	end
	if recipe.Lifetime then
		emitter.Lifetime = recipe.Lifetime
	end
	if recipe.Speed then
		emitter.Speed = recipe.Speed
	end
	if recipe.Size then
		emitter.Size = recipe.Size
	end
	if recipe.Transparency then
		emitter.Transparency = recipe.Transparency
	end
	if recipe.Color then
		emitter.Color = recipe.Color
	end
	if recipe.LightEmission then
		emitter.LightEmission = recipe.LightEmission
	end
	if recipe.LightInfluence then
		emitter.LightInfluence = recipe.LightInfluence
	end
	if recipe.SpreadAngle then
		emitter.SpreadAngle = recipe.SpreadAngle
	end
	if recipe.Acceleration then
		emitter.Acceleration = recipe.Acceleration
	end
	if recipe.Drag then
		emitter.Drag = recipe.Drag
	end
	if recipe.Rotation then
		emitter.Rotation = recipe.Rotation
	end
	if recipe.RotSpeed then
		emitter.RotSpeed = recipe.RotSpeed
	end
	if recipe.EmissionDirection then
		emitter.EmissionDirection = recipe.EmissionDirection
	end
	if recipe.Texture then
		emitter.Texture = recipe.Texture
	end
	if recipe.Shape then
		emitter.Shape = recipe.Shape
	end

	emitter.Parent = parent
	return emitter
end

function VFXRecipes.burst(parent: BasePart | Attachment, recipeName: string, count: number): ParticleEmitter?
	local emitter = VFXRecipes.applyRecipe(parent, recipeName)
	if emitter then
		emitter.Rate = 0
		emitter:Emit(count)
		-- Auto-cleanup after particles die
		task.delay(5, function()
			if emitter and emitter.Parent then
				emitter:Destroy()
			end
		end)
	end
	return emitter
end

function VFXRecipes.getRecipeNames(): { string }
	local names = {}
	for name in RECIPES do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

return VFXRecipes
