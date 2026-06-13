# Tests

Unit specs for Skybloom shared modules, written for [TestEZ](https://github.com/Roblox/testez).

There is no headless Luau runtime wired up for this project, so specs run inside
Roblox Studio against the built place.

## Layout

- `BloomMath.spec.luau` — covers the pure functions in
  `src/shared/Modules/BloomMath.luau`.

Specs use the standard TestEZ module form:

```lua
return function()
    describe("...", function()
        it("...", function()
            expect(...).to.equal(...)
        end)
    end)
end
```

## Running in Studio

The `tests/` folder is intentionally **not** part of `default.project.json`, so a
normal `rojo build` ignores it. To run the specs:

1. Add TestEZ to the place. Either:
   - add it to `[dev_dependencies]` in `wally.toml` and `wally install`, or
   - drop the TestEZ module into `ReplicatedStorage` manually.
2. Sync or build a place that includes both `src/` and this `tests/` folder. A
   quick approach is a throwaway project file that maps `tests/` into
   `ReplicatedStorage`, e.g.:

   ```json
   {
     "name": "SkybloomTests",
     "tree": {
       "$className": "DataModel",
       "ReplicatedStorage": {
         "$className": "ReplicatedStorage",
         "Shared": { "$path": "src/shared" },
         "Tests": { "$path": "tests" },
         "TestEZ": { "$path": "Packages/TestEZ" }
       }
     }
   }
   ```

3. In Studio, run TestEZ over the specs (Command Bar or a bootstrap Script):

   ```lua
   local TestEZ = require(game.ReplicatedStorage.TestEZ)
   TestEZ.TestBootstrap:run({ game.ReplicatedStorage.Tests })
   ```

Results print to the Output window.
