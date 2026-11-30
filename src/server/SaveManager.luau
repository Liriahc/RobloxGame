-- Simpan progres pemain. Pakai DataStore kalau tersedia, fallback ke memory di Studio.
local DataStoreService = game:GetService("DataStoreService")

local SaveManager = {}
local cache = {}

-- GetDataStore gagal di place lokal yang belum di-publish; pakai fallback memory.
local ok, store = pcall(function()
    return DataStoreService:GetDataStore("PawsSave_v1")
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
    }
end

function SaveManager.load(player)
    local key = "p_" .. player.UserId
    local ok, data = false, nil
    if store then
        ok, data = pcall(function()
            return store:GetAsync(key)
        end)
    end

    if ok and type(data) == "table" then
        data.claimed = data.claimed or {}
        data.dailyCoins = data.dailyCoins or 0
        data.tokens = data.tokens or 0
        data.streak = data.streak or 0
        data.lastDay = data.lastDay or ""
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
    if not data then return end

    if not store then return end

    pcall(function()
        store:SetAsync("p_" .. player.UserId, data)
    end)
end

return SaveManager
