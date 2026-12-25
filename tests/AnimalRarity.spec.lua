--!strict
-- TestEZ-style tests for AnimalRarity.
-- Place this test where your TestEZ runner can resolve the module.

return function()
    local AnimalRarity = require(script.Parent.Parent.src.AnimalRarity)

    local rarities = {
        { Name = "Common", Weight = 80 },
        { Name = "Rare", Weight = 20 },
    }

    local animals = {
        { Name = "Rabbit", Rarity = "Common", Weight = 3 },
        { Name = "Deer", Rarity = "Common", Weight = 1 },
        { Name = "Fox", Rarity = "Rare", Weight = 1 },
    }

    describe("AnimalRarity", function()
        it("accepts valid definitions", function()
            local valid, message = AnimalRarity.ValidateDefinitions(rarities, animals)
            expect(valid).to.equal(true)
            expect(message).to.equal(nil)
        end)

        it("rejects an unknown rarity", function()
            local invalidAnimals = {
                { Name = "Mystery", Rarity = "Mythical", Weight = 1 },
            }
            local valid = AnimalRarity.ValidateDefinitions(rarities, invalidAnimals)
            expect(valid).to.equal(false)
        end)

        it("selects an animal from the configured rarity list", function()
            local result = AnimalRarity.Roll(rarities, animals, Random.new(12345))
            expect(result).never.to.equal(nil)
            if result then
                expect(result.Rarity == "Common" or result.Rarity == "Rare").to.equal(true)
            end
        end)

        it("returns nil when no animal has the requested rarity", function()
            local result = AnimalRarity.ChooseAnimal(animals, "Legendary", Random.new(1))
            expect(result).to.equal(nil)
        end)
    end)
end
