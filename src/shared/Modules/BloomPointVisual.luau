--!strict
-- BloomPointVisual: renders a bloom point marker's appearance from its bloom percentage.
-- Shared so the same rendering is used both when a player plants (BloomService) and when
-- persisted bloom is reapplied on server start / cross-server merge (WorldStateService),
-- keeping the per-point markers consistent with the island GrowthStage geometry.

local BloomPointVisual = {}

-- Apply the full marker appearance for the given bloom percentage (0-1) and affinity color.
function BloomPointVisual.render(marker: BasePart, bloomPercent: number, bloomColor: Color3)
	-- The marker grows up from its original spawn height; remember that height once.
	local baseY = marker:GetAttribute("BaseY") :: number?
	if not baseY then
		baseY = marker.Position.Y
		marker:SetAttribute("BaseY", baseY)
	end

	-- Base marker — a persistent, affinity-colored indicator that this point is blooming.
	marker.Color = bloomColor
	marker.Material = Enum.Material.Neon
	marker.Transparency = 0.3 - (bloomPercent * 0.3) -- 0.3 -> 0 (fully opaque)
	local baseWidth = 3 + bloomPercent * 4
	local baseHeight = 1 + bloomPercent * 3
	marker.Size = Vector3.new(baseWidth, baseHeight, baseWidth)
	marker.Position = Vector3.new(marker.Position.X, baseY + baseHeight / 2, marker.Position.Z)

	-- A single glowing "bloom head" that grows continuously with this point's bloom. Kept
	-- intentionally simple and affinity-colored so it COMPLEMENTS the biome-specific island
	-- geometry (trees, crystals, coral, lanterns) revealed by the GrowthStage system, instead
	-- of competing with it the way the old generic neon sprout/branch/crown did.
	if bloomPercent > 0.1 then
		local head = marker:FindFirstChild("BloomHead") :: Part?
		if not head then
			head = Instance.new("Part")
			head.Name = "BloomHead"
			head.Shape = Enum.PartType.Ball
			head.Anchored = true
			head.CanCollide = false
			head.CastShadow = false
			head.Material = Enum.Material.Neon
			head.Parent = marker

			local newLight = Instance.new("PointLight")
			newLight.Name = "BloomLight"
			newLight.Parent = head
		end

		local headSize = 2 + bloomPercent * 6
		head.Size = Vector3.new(headSize, headSize, headSize)
		head.Color = bloomColor
		head.Transparency = 0.35 - bloomPercent * 0.35
		head.Position = Vector3.new(marker.Position.X, baseY + baseHeight + headSize * 0.4, marker.Position.Z)

		local light = head:FindFirstChild("BloomLight") :: PointLight?
		if light then
			light.Color = bloomColor
			light.Brightness = bloomPercent * 2.5
			light.Range = 12 + bloomPercent * 18
		end
	end
end

return BloomPointVisual
