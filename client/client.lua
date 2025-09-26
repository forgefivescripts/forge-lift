local hasSnus = false
local shakeThread = nil
local snusTimer = nil

local function startSnusEffect()
    if shakeThread then return end
    shakeThread = true

    CreateThread(function()
        while hasSnus do
            ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 0.08)
            Wait(5000)
        end
        shakeThread = nil
    end)
end

local function startSnusTimer()
    if snusTimer then return end
    snusTimer = true

    CreateThread(function()
        Wait(600000)
        if hasSnus then
            hasSnus = false
            lib.notify({type = 'info', description = Config.Locales.snus_auto_removed})
        end
        snusTimer = nil
    end)
end

function useSnus(data, slot)
    if hasSnus then
        lib.notify({type = 'error', description = Config.Locales.use_snus_check})
        return
    end

    local result = lib.callback.await('forge-lift:useSnus', false, data.name, data.slot)
    if not result.success then
        lib.notify({type = 'error', description = result.msg})
        return
    end

    if lib.progressBar({
        duration = 3000,
        label = Config.Locales.take_snus_out_box,
        useWhileDead = false,
        canCancel = true,
        disable = {car = true, move = true, combat = true},
        anim = {
            dict = 'amb@prop_human_bum_bin@idle_b',
            clip = 'idle_d'
        }
    }) then
        if lib.progressBar({
            duration = 4000,
            label = Config.Locales.putting_snus_under_lip,
            useWhileDead = false,
            canCancel = true,
            disable = {car = true, move = true, combat = true},
            anim = {
                dict = 'mp_suicide',
                clip = 'pill'
            }
        }) then
            hasSnus = true
            lib.notify({type = 'success', description = result.msg})

            startSnusEffect()
            startSnusTimer()
        end
    end
end
exports('useSnus', useSnus)

RegisterCommand('snus', function()
    if not hasSnus then
        lib.notify({type = 'error', description = Config.Locales.you_dont_have_snus})
        return
    end

    local result = lib.callback.await('forge-lift:removeSnus', false)
    if result.success then
        hasSnus = false
        snusTimer = nil
        lib.notify({type = 'success', description = result.msg})
    end
end)