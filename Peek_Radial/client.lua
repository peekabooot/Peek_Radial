ESX = exports["es_extended"]:getSharedObject()

lib.addRadialItem({
    {
        id = 'function',
        label = 'Funktioner',
        icon = 'fa-solid fa-hands',
        menu = 'functions_menu'
    },
    {
        id = 'interactions',
        label = 'Interaktioner',
        icon = 'user-ninja',
        menu = 'interaktioner_menu'
    },
    {
        id = 'tøj',
        label = 'Tøj',
        icon = 'fa-solid fa-shirt',
        menu = 'tøj_menu'
    },
})



lib.registerRadial({
    id = 'functions_menu',
    items = {
        { 
            label = "Tilgå Multi Job",
            icon = 'fa-solid fa-people-roof',
            num = '2',
            onSelect = function()
                ExecuteCommand('jobs')
            end
        },
        {
            label = "Animationer",
            icon = 'fa-solid fa-person-walking',
            num = '3',
            onSelect = function()
                ExecuteCommand('emotemenu')
            end
        },
        {
            label = "Vis Oplysninger",
            icon = 'fa-solid fa-circle-info',
            num = '1',
            onSelect = function()
                TriggerEvent('getInfo')
            end
        }
    }
})

lib.registerRadial({
    id = 'interaktioner_menu',
    items = {
        {
            label = "Giv Strips på",
            value = 'ziptie_on',
            icon = 'handcuffs',
            onSelect = function()
                crimeFunctions('ziptie_on')
            end
        },
        {
            label = "Tag Strips af",
            value = 'ziptie_off',
            icon = 'unlock',
            onSelect = function()
                crimeFunctions('ziptie_off')
            end
        },
        {
            label = "Sæt i bil",
            value = 'put_vehicle',
            icon = 'car',
            onSelect = function()
                crimeFunctions('put_vehicle')
            end
        },
        {
            label = "Fjern fra bil",
            value = 'takeout_vehicle',
            icon = 'car',
            onSelect = function()
                crimeFunctions('takeout_vehicle')
            end
        },
        {
            label = "Blindfold af/på",
            value = 'blindfold_toggle',
            icon = "eye-slash",
            onSelect = function()
                commonFunctions('blindfold_toggle')
            end
        },
        {
            label = "Tjek lommer",
            value = 'check_pockets',
            icon = 'search',
            onSelect = function()
                crimeFunctions('check_pockets')
            end
        },
        {
            label = "Eskorter",
            value = 'drag_person',
            icon = 'hands',
            onSelect = function()
                crimeFunctions('drag_person')
            end
        }

    }
})

lib.registerRadial({
    id = 'tøj_menu',
    items = {
        {
            label = "Tag trøje af",
            value = 'Shirt_off',
            icon = 'fa-solid fa-shirt',
            onSelect = function()
                ExecuteCommand('shirt')
            end
        },
        {
            label = "Tag bukser af",
            value = 'Pants_off',
            icon = 'fa-solid fa-pants',
            onSelect = function()
                ExecuteCommand('pants')
            end
        },
    }
})

RegisterNetEvent('getInfo')
AddEventHandler('getInfo', function()
    lib.callback('pk_personalmenu:getServerData', false, function(cash, bank, dirty, job, grade, gradename, firstname, lastname, sex, dob, height)
        local contextOptions = {
            {
                title = '',
            },
            {
                title = 'Personlige Oplysninger:',
                description = '' ..firstname.. ' ' ..lastname..  '\n Telefonnummer: Ikke registreret',
                icon = 'user',
            },
            {
                title = '',
            },
            {
                title = 'Økonomi:',
                description = 'Bank Konto: '  .. bank..  ' DKK\n Kontant: ' .. cash.. ' DKK \n Sorte Kontanter: ' .. dirty.. ' DKK',
                icon = 'briefcase',
            },
            {
                title = '',
            },
            {
                title = 'Beskæftligelse:',
                description = "Arbejde hos ".. job.. "\n (" ..grade.. ")",
                icon = 'briefcase',
            },
        }

        lib.registerContext({
            id = 'info_menu',
            title = 'Oversigt over '..firstname.. ' ' ..lastname..  '',
            options = contextOptions,
        })
        lib.showContext('info_menu')

    end)
end)


--################################################
--##               Interaktioner                ##
--################################################

function crimeFunctions(value)
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
    spiller = GetPlayerPed(ESX.Game.GetClosestPlayer())
    if closestPlayer ~= -1 and closestDistance <= 3.0 then
        if value == 'ziptie_on' then
            if not IsPedInAnyVehicle(GetPlayerPed(GetPlayerServerId(closestPlayer)), false) then
                TriggerServerEvent('srp_thiefmenu:handcuff', GetPlayerServerId(closestPlayer))
            else
                lib.notify({
                    title = '',
                    description = 'Du kan ikke give strips på en, som sidder i en bil.',
                    type = 'error'
                })
            end
        elseif value == 'ziptie_off' then
            if not IsPedInAnyVehicle(GetPlayerPed(GetPlayerServerId(closestPlayer)), false) then
                TriggerServerEvent('srp_thiefmenu:handcuff2', GetPlayerServerId(closestPlayer))
            else
                lib.notify({
                    title = '',
                    description = 'Du kan ikke give strips af en, som sidder i en bil.',
                    type = 'error'
                })
            end
        elseif value == 'put_vehicle' then
            TriggerServerEvent('srp_thiefmenu:putInVehicle', GetPlayerServerId(closestPlayer))
        elseif value == 'takeout_vehicle' then
            TriggerServerEvent('srp_thiefmenu:OutVehicle', GetPlayerServerId(closestPlayer))
        elseif value == 'drag_person' then
            TriggerServerEvent('srp_thiefmenu:drag', GetPlayerServerId(closestPlayer))


        elseif value == 'check_pockets' then
            local target_id = GetPlayerServerId(closestPlayer)
            local dead = lib.callback.await("pp:checkdead", false, GetPlayerServerId(closestPlayer))
            if dead then
                lib.notify({
                    title = '',
                    description = 'Du kan ikke visitere personen da han er død.',
                    type = 'error'
                })
                return
            end
            exports.ox_inventory:openInventory('player', target_id)
        end
    else
        exports['mythic_notify']:DoHudText('error', 'Ingen personer i nærheden', 5000)
    end
end








