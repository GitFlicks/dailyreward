local ESX = nil
local QBCore = nil
local Framework = nil

-- Auto-detect framework
CreateThread(function()
    if GetResourceState('es_extended') == 'started' then
        ESX = exports['es_extended']:getSharedObject()
        Framework = 'ESX'
        print('^2[Daily Rewards] ESX Framework detected^0')
    elseif GetResourceState('qb-core') == 'started' then
        QBCore = exports['qb-core']:GetCoreObject()
        Framework = 'QBCore'
        print('^2[Daily Rewards] QBCore Framework detected^0')
    else
        print('^1[Daily Rewards] No framework detected!^0')
    end
end)

-- Reward configuration for 30 days
local DailyRewards = {
    [1] = {type = 'money', amount = 1000, label = '$1,000', image = 'money.png'},
    [2] = {type = 'item', item = 'water', amount = 5, label = '5x Water', image = 'water.png'},
    [3] = {type = 'money', amount = 2500, label = '$2,500', image = 'money.png'},
    [4] = {type = 'item', item = 'water', amount = 10, label = '10x Water', image = 'water.png'},
    [5] = {type = 'money', amount = 5000, label = '$5,000', image = 'money.png'},
    [6] = {type = 'item', item = 'lockpick', amount = 3, label = '3x Lockpick', image = 'lockpick.png'},
    [7] = {type = 'money', amount = 7500, label = '$7,500', image = 'money.png'},
    [8] = {type = 'item', item = 'bandage', amount = 5, label = '5x Bandage', image = 'bandage.png'},
    [9] = {type = 'money', amount = 10000, label = '$10,000', image = 'money.png'},
    [10] = {type = 'item', item = 'phone', amount = 1, label = '1x Phone', image = 'phone.png'},
    [11] = {type = 'money', amount = 12500, label = '$12,500', image = 'money.png'},
    [12] = {type = 'item', item = 'radio', amount = 1, label = '1x Radio', image = 'radio.png'},
    [13] = {type = 'money', amount = 15000, label = '$15,000', image = 'money.png'},
    [14] = {type = 'money', amount = 1000, label = '$1,000', image = 'money.png'},
    [15] = {type = 'money', amount = 20000, label = '$20,000', image = 'money.png'},
    [16] = {type = 'money', amount = 1000, label = '$1,000', image = 'money.png'},
    [17] = {type = 'money', amount = 22500, label = '$22,500', image = 'money.png'},
    [18] = {type = 'money', amount = 1000, label = '$1,000', image = 'money.png'},
    [19] = {type = 'money', amount = 25000, label = '$25,000', image = 'money.png'},
    [20] = {type = 'item', item = 'weapon_pistol', amount = 1, label = '1x Pistol', image = 'weapon_pistol.png'},
    [21] = {type = 'money', amount = 30000, label = '$30,000', image = 'money.png'},
    [22] = {type = 'item', item = 'pistol_ammo', amount = 50, label = '50x Pistol Ammo', image = 'ammo-9.png'},
    [23] = {type = 'money', amount = 35000, label = '$35,000', image = 'money.png'},
    [24] = {type = 'money', amount = 1000, label = '$1,000', image = 'money.png'},
    [25] = {type = 'money', amount = 40000, label = '$40,000', image = 'money.png'},
    [26] = {type = 'money', amount = 1000, label = '$1,000', image = 'money.png'},
    [27] = {type = 'money', amount = 50000, label = '$50,000', image = 'money.png'},
    [28] = {type = 'money', amount = 1000, label = '$1,000', image = 'money.png'},
    [29] = {type = 'money', amount = 75000, label = '$75,000', image = 'money.png'},
    [30] = {type = 'money', amount = 100000, label = '$100,000 JACKPOT!', image = 'money.png'}
}

-- Create table on resource start
CreateThread(function()
    MySQL.Sync.execute([[
        CREATE TABLE IF NOT EXISTS daily_rewards (
            identifier VARCHAR(60) PRIMARY KEY,
            current_day INT DEFAULT 0,
            last_claim BIGINT DEFAULT 0,
            total_claims INT DEFAULT 0
        )
    ]])
    print('^2[Daily Rewards] Database table created/verified^0')
end)

-- Get player identifier
function GetIdentifier(source)
    if Framework == 'ESX' then
        local xPlayer = ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.identifier or nil
    elseif Framework == 'QBCore' then
        local Player = QBCore.Functions.GetPlayer(source)
        return Player and Player.PlayerData.citizenid or nil
    end
    return nil
end

-- Get player data
RegisterNetEvent('dailyrewards:requestData')
AddEventHandler('dailyrewards:requestData', function()
    local src = source
    local identifier = GetIdentifier(src)
    
    if not identifier then return end
    
    local result = MySQL.Sync.fetchAll('SELECT * FROM daily_rewards WHERE identifier = ?', {identifier})
    
    if result[1] then
        local data = result[1]
        
        TriggerClientEvent('dailyrewards:receiveData', src, {
            currentDay = data.current_day,
            lastClaim = data.last_claim,
            totalClaims = data.total_claims,
            rewards = DailyRewards
        })
    else
        MySQL.Sync.execute('INSERT INTO daily_rewards (identifier, current_day, last_claim, total_claims) VALUES (?, ?, ?, ?)', 
            {identifier, 0, 0, 0})
        
        TriggerClientEvent('dailyrewards:receiveData', src, {
            currentDay = 0,
            lastClaim = 0,
            totalClaims = 0,
            rewards = DailyRewards
        })
    end
end)

-- Claim reward
RegisterNetEvent('dailyrewards:claimReward')
AddEventHandler('dailyrewards:claimReward', function(day)
    local src = source
    local identifier = GetIdentifier(src)
    
    if not identifier then return end
    
    local result = MySQL.Sync.fetchAll('SELECT * FROM daily_rewards WHERE identifier = ?', {identifier})
    
    if not result[1] then return end
    
    local data = result[1]
    local currentTime = os.time()
    local lastClaim = data.last_claim
    local currentDay = data.current_day
    
    -- Check if trying to claim correct day
    if day ~= currentDay + 1 then
        TriggerClientEvent('dailyrewards:notify', src, 'You can only claim day ' .. (currentDay + 1) .. '!', 'error')
        return
    end
    
    -- Check if already claimed today
    if (currentTime - lastClaim) < 86400 then
        TriggerClientEvent('dailyrewards:notify', src, 'You already claimed today! Come back tomorrow.', 'error')
        return
    end
    
    -- Check if day exists
    if not DailyRewards[day] then return end
    
    local reward = DailyRewards[day]
    
    -- Give reward
    if Framework == 'ESX' then
        local xPlayer = ESX.GetPlayerFromId(src)
        if reward.type == 'money' then
            xPlayer.addMoney(reward.amount)
        elseif reward.type == 'item' then
            xPlayer.addInventoryItem(reward.item, reward.amount)
        end
    elseif Framework == 'QBCore' then
        local Player = QBCore.Functions.GetPlayer(src)
        if reward.type == 'money' then
            Player.Functions.AddMoney('cash', reward.amount)
        elseif reward.type == 'item' then
            Player.Functions.AddItem(reward.item, reward.amount)
        end
    end
    
    -- Update database
    MySQL.Sync.execute('UPDATE daily_rewards SET current_day = ?, last_claim = ?, total_claims = total_claims + 1 WHERE identifier = ?', 
        {day, currentTime, identifier})
    
    -- Reset to day 0 if completed all 30 days
    if day >= 30 then
        MySQL.Sync.execute('UPDATE daily_rewards SET current_day = 0 WHERE identifier = ?', {identifier})
    end
    
    TriggerClientEvent('dailyrewards:notify', src, 'Claimed: ' .. reward.label, 'success')
    TriggerClientEvent('dailyrewards:requestData', src)
end)

-- Command to open UI
RegisterCommand('dailyreward', function(source)
    TriggerClientEvent('dailyrewards:openUI', source)
end)

RegisterCommand('dailyrewards', function(source)
    TriggerClientEvent('dailyrewards:openUI', source)
end)