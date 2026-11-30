-- Simpan progres pemain. DataStore kalau tersedia, fallback memory di place lokal.
local DataStoreService = game:GetService("DataStoreService")

local SaveManager = {}
local cache = {}

local ok, store = pcall(function()
    return DataStoreService:GetDataStore("PawsRanchSave_v1")
end)
if not ok then
    store = nil
end

local function defaults()
    return {
        streak = 0,
        lastDay = "",
        dailyCoins = 0,
        claimed = {},
        tokens = 0,
        petIndex = 1,
        stats = { hunger = 50, happiness = 50, cleanliness = 50, growth = 0 },
    }
end

function SaveManager.load(player)
    local key = "p_" .. player.UserId
    local okLoad, data = false, nil
    if store then
        okLoad, data = pcall(function()
            return store:GetAsync(key)
        end)
    end

    if okLoad and type(data) == "table" then
        data.claimed = data.claimed or {}
        data.dailyCoins = data.dailyCoins or 0
        data.tokens = data.tokens or 0
        data.streak = data.streak or 0
        data.lastDay = data.lastDay or ""
        data.petIndex = data.petIndex or 1
        data.stats = data.stats or {}
        data.stats.hunger = data.stats.hunger or 50
        data.stats.happiness = data.stats.happiness or 50
        data.stats.cleanliness = data.stats.cleanliness or 50
        data.stats.growth = data.stats.growth or 0
        cache[player] = data
        return data
    end

    local data = defaults()
    cache[player] = data
    return data
end

function SaveManager.get(player)
    return cache[player] or defaults()
end

function SaveManager.save(player)
    local data = cache[player]
    if not data or not store then return end

    pcall(function()
        store:SetAsync("p_" .. player.UserId, data)
    end)
end

return SaveManager
