RegisterNetEvent('dailyrewards:openUI')
AddEventHandler('dailyrewards:openUI', function()
    TriggerServerEvent('dailyrewards:requestData')
end)

RegisterNetEvent('dailyrewards:receiveData')
AddEventHandler('dailyrewards:receiveData', function(data)
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openUI',
        data = data
    })
end)

RegisterNetEvent('dailyrewards:requestData')
AddEventHandler('dailyrewards:requestData', function(data)
    TriggerServerEvent('dailyrewards:requestData')
end)

RegisterNetEvent('dailyrewards:notify')
AddEventHandler('dailyrewards:notify', function(msg, type)
    -- Add your notification system here
    print(msg)
end)

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('claimReward', function(data, cb)
    TriggerServerEvent('dailyrewards:claimReward', data.day)
    cb('ok')
end)