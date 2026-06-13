--!strict
-- TestEZ spec for BloomMath pure functions.
-- Run via TestEZ inside Studio (see tests/README.md).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BloomMath = require(ReplicatedStorage.Shared.Modules.BloomMath)

return function()
	describe("calculateBloomPercent", function()
		it("returns 0 when maxBloom is zero", function()
			expect(BloomMath.calculateBloomPercent(50, 0)).to.equal(0)
		end)

		it("returns 0 when maxBloom is negative", function()
			expect(BloomMath.calculateBloomPercent(50, -10)).to.equal(0)
		end)

		it("returns 0 at no bloom", function()
			expect(BloomMath.calculateBloomPercent(0, 100)).to.equal(0)
		end)

		it("returns the ratio for partial bloom", function()
			expect(BloomMath.calculateBloomPercent(25, 100)).to.equal(0.25)
			expect(BloomMath.calculateBloomPercent(50, 100)).to.equal(0.5)
		end)

		it("returns 1 at full bloom", function()
			expect(BloomMath.calculateBloomPercent(100, 100)).to.equal(1)
		end)

		it("clamps overshoot to 1", function()
			expect(BloomMath.calculateBloomPercent(250, 100)).to.equal(1)
		end)
	end)

	describe("getVisualStage", function()
		it("returns stage 0 at exactly 0", function()
			expect(BloomMath.getVisualStage(0)).to.equal(0)
		end)

		it("returns stage 0 just below the sprouting threshold", function()
			-- (0, 0.01) boundary: 0.009 is still Barren.
			expect(BloomMath.getVisualStage(0.009)).to.equal(0)
		end)

		it("returns stage 1 at the sprouting threshold (0.01)", function()
			expect(BloomMath.getVisualStage(0.01)).to.equal(1)
		end)

		it("returns stage 2 at the growing threshold (0.25)", function()
			expect(BloomMath.getVisualStage(0.25)).to.equal(2)
		end)

		it("returns stage 3 at the thriving threshold (0.5)", function()
			expect(BloomMath.getVisualStage(0.5)).to.equal(3)
		end)

		it("returns stage 4 at the radiant threshold (0.75)", function()
			expect(BloomMath.getVisualStage(0.75)).to.equal(4)
		end)

		it("returns stage 4 at full bloom", function()
			expect(BloomMath.getVisualStage(1)).to.equal(4)
		end)

		it("stays in the prior stage just below each threshold", function()
			expect(BloomMath.getVisualStage(0.24)).to.equal(1)
			expect(BloomMath.getVisualStage(0.49)).to.equal(2)
			expect(BloomMath.getVisualStage(0.74)).to.equal(3)
		end)
	end)

	describe("getStageName", function()
		it("names each stage", function()
			expect(BloomMath.getStageName(0)).to.equal("Barren")
			expect(BloomMath.getStageName(1)).to.equal("Sprouting")
			expect(BloomMath.getStageName(2)).to.equal("Growing")
			expect(BloomMath.getStageName(3)).to.equal("Thriving")
			expect(BloomMath.getStageName(4)).to.equal("Radiant")
		end)

		it("returns Unknown for out-of-range stages", function()
			expect(BloomMath.getStageName(5)).to.equal("Unknown")
			expect(BloomMath.getStageName(-1)).to.equal("Unknown")
		end)
	end)

	describe("getBloomMultiplier", function()
		it("returns 1.0 for zero or one affinity", function()
			expect(BloomMath.getBloomMultiplier(0)).to.equal(1.0)
			expect(BloomMath.getBloomMultiplier(1)).to.equal(1.0)
		end)

		it("scales by 0.5 per additional affinity", function()
			expect(BloomMath.getBloomMultiplier(2)).to.equal(1.5)
			expect(BloomMath.getBloomMultiplier(3)).to.equal(2.0)
			expect(BloomMath.getBloomMultiplier(4)).to.equal(2.5)
		end)
	end)
end
