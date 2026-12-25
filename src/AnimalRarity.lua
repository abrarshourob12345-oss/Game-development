--!strict
-- AnimalRarity.lua
-- Weighted rarity and animal selection for Roblox Luau.

local AnimalRarity = {}

export type RarityDefinition = {
    Name: string,
    Weight: number,
}

export type AnimalDefinition = {
    Name: string,
    Rarity: string,
    Weight: number,
}

local function isValidWeight(value: number): boolean
    return value == value and value > 0 and value < math.huge
end

local function validateRarities(rarities: { RarityDefinition })
    assert(type(rarities) == "table" and #rarities > 0, "rarities must be a non-empty array")

    local seen: { [string]: boolean } = {}
    for index, rarity in ipairs(rarities) do
        assert(type(rarity.Name) == "string" and rarity.Name ~= "", string.format("rarities[%d].Name must be a non-empty string", index))
        assert(not seen[rarity.Name], "duplicate rarity name: " .. rarity.Name)
        assert(isValidWeight(rarity.Weight), string.format("rarities[%d].Weight must be finite and greater than zero", index))
        seen[rarity.Name] = true
    end
end

local function chooseIndex(weights: { number }, random: Random): number
    local total = 0
    for _, weight in ipairs(weights) do
        assert(isValidWeight(weight), "weights must be finite and greater than zero")
        total += weight
    end
    assert(isValidWeight(total), "total weight must be finite and greater than zero")

    local roll = random:NextNumber(0, total)
    local cumulative = 0
    for index, weight in ipairs(weights) do
        cumulative += weight
        if roll < cumulative then
            return index
        end
    end

    return #weights
end

function AnimalRarity.ValidateDefinitions(
    rarities: { RarityDefinition },
    animals: { AnimalDefinition }
): (boolean, string?)
    local ok, message = pcall(function()
        validateRarities(rarities)
        assert(type(animals) == "table" and #animals > 0, "animals must be a non-empty array")

        local knownRarities: { [string]: boolean } = {}
        for _, rarity in ipairs(rarities) do
            knownRarities[rarity.Name] = true
        end

        local seenAnimals: { [string]: boolean } = {}
        for index, animal in ipairs(animals) do
            assert(type(animal.Name) == "string" and animal.Name ~= "", string.format("animals[%d].Name must be a non-empty string", index))
            assert(not seenAnimals[animal.Name], "duplicate animal name: " .. animal.Name)
            assert(knownRarities[animal.Rarity], "unknown rarity for animal: " .. animal.Name)
            assert(isValidWeight(animal.Weight), string.format("animals[%d].Weight must be finite and greater than zero", index))
            seenAnimals[animal.Name] = true
        end
    end)

    if ok then
        return true, nil
    end
    return false, tostring(message)
end

function AnimalRarity.ChooseRarity(
    rarities: { RarityDefinition },
    random: Random?
): string
    validateRarities(rarities)

    local weights: { number } = {}
    for _, rarity in ipairs(rarities) do
        table.insert(weights, rarity.Weight)
    end

    local generator = random or Random.new()
    return rarities[chooseIndex(weights, generator)].Name
end

function AnimalRarity.ChooseAnimal(
    animals: { AnimalDefinition },
    rarityName: string,
    random: Random?
): AnimalDefinition?
    assert(type(animals) == "table", "animals must be a table")
    assert(type(rarityName) == "string" and rarityName ~= "", "rarityName must be a non-empty string")

    local candidates: { AnimalDefinition } = {}
    local weights: { number } = {}

    for _, animal in ipairs(animals) do
        if animal.Rarity == rarityName then
            table.insert(candidates, animal)
            table.insert(weights, animal.Weight)
        end
    end

    if #candidates == 0 then
        return nil
    end

    local generator = random or Random.new()
    return candidates[chooseIndex(weights, generator)]
end

function AnimalRarity.Roll(
    rarities: { RarityDefinition },
    animals: { AnimalDefinition },
    random: Random?
): AnimalDefinition?
    local valid, validationError = AnimalRarity.ValidateDefinitions(rarities, animals)
    assert(valid, validationError or "invalid animal definitions")

    local generator = random or Random.new()
    local rarityName = AnimalRarity.ChooseRarity(rarities, generator)
    return AnimalRarity.ChooseAnimal(animals, rarityName, generator)
end

return AnimalRarity
