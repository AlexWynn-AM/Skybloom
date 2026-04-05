--!strict
-- HearthBuilder: Builds The Hearth hub island with tutorial landmarks
-- The Hearth is always partially bloomed (30% baseline) and serves as the starting area

local HearthBuilder = {}

local BARREN_GRAY = Color3.fromRGB(120, 115, 110)

local function makePart(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material?): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part:SetAttribute("BiomeColor", color)
	part.Color = BARREN_GRAY
	part.Parent = parent
	return part
end

function HearthBuilder.Enhance(islandModel: Model, islandConfig: any)
	local pos = islandConfig.position
	local folder = Instance.new("Folder")
	folder.Name = "HearthStructures"
	folder.Parent = islandModel

	-- Central garden pedestal (raised platform in the center)
	local pedestal = makePart(folder, "GardenPedestal",
		Vector3.new(16, 2, 16),
		CFrame.new(pos.X, pos.Y + islandConfig.thickness / 2 + 1, pos.Z),
		Color3.fromRGB(200, 180, 140),
		Enum.Material.Marble
	)

	-- Garden archway (entrance marker)
	local archL = makePart(folder, "ArchLeft",
		Vector3.new(2, 12, 2),
		CFrame.new(pos.X - 8, pos.Y + islandConfig.thickness / 2 + 6, pos.Z + 20),
		Color3.fromRGB(180, 160, 120),
		Enum.Material.Marble
	)

	local archR = makePart(folder, "ArchRight",
		Vector3.new(2, 12, 2),
		CFrame.new(pos.X + 8, pos.Y + islandConfig.thickness / 2 + 6, pos.Z + 20),
		Color3.fromRGB(180, 160, 120),
		Enum.Material.Marble
	)

	local archTop = makePart(folder, "ArchTop",
		Vector3.new(20, 2, 3),
		CFrame.new(pos.X, pos.Y + islandConfig.thickness / 2 + 13, pos.Z + 20),
		Color3.fromRGB(200, 180, 140),
		Enum.Material.Marble
	)

	-- Welcome sign on the arch
	local sign = Instance.new("Part")
	sign.Name = "WelcomeSign"
	sign.Size = Vector3.new(16, 3, 0.5)
	sign.CFrame = CFrame.new(pos.X, pos.Y + islandConfig.thickness / 2 + 10, pos.Z + 20.5)
	sign.Anchored = true
	sign.Material = Enum.Material.Neon
	sign.Color = Color3.fromRGB(255, 220, 100)
	sign:SetAttribute("BiomeColor", Color3.fromRGB(255, 220, 100))
	sign.Parent = folder

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.Parent = sign

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = "SKYBLOOM"
	textLabel.TextColor3 = Color3.fromRGB(60, 40, 20)
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Parent = surfaceGui

	-- Viewing platforms (lookout points toward each biome)
	local directions = {
		{ name = "VerdantLookout", offset = Vector3.new(40, 3, 0), label = "The Verdant Rise" },
		{ name = "CrystalLookout", offset = Vector3.new(0, 3, 40), label = "The Crystal Depths" },
		{ name = "CoralLookout", offset = Vector3.new(-40, 3, 0), label = "The Coral Shallows" },
		{ name = "StarlightLookout", offset = Vector3.new(0, 3, -40), label = "The Starlight Canopy" },
	}

	for _, lookout in directions do
		local lookoutPos = pos + lookout.offset + Vector3.new(0, islandConfig.thickness / 2, 0)
		local platform = makePart(folder, lookout.name,
			Vector3.new(8, 1, 8),
			CFrame.new(lookoutPos),
			Color3.fromRGB(180, 170, 150),
			Enum.Material.SmoothPlastic
		)

		-- Railing posts
		for _, dx in { -3.5, 3.5 } do
			for _, dz in { -3.5, 3.5 } do
				makePart(folder, lookout.name .. "Post",
					Vector3.new(0.5, 3, 0.5),
					CFrame.new(lookoutPos.X + dx, lookoutPos.Y + 1.5, lookoutPos.Z + dz),
					Color3.fromRGB(160, 150, 130)
				)
			end
		end
	end

	-- Spawn location (where players appear)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "MainSpawn"
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(pos.X, pos.Y + islandConfig.thickness / 2 + 0.5, pos.Z + 12)
	spawn.Anchored = true
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Color = Color3.fromRGB(255, 240, 200)
	spawn.Transparency = 0.5
	spawn.CanCollide = true
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = islandModel
end

return HearthBuilder
