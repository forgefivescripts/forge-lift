local ox_inventory = exports.ox_inventory

lib.callback.register('forge-lift:useSnus', function(source, itemName, slot)
    local src = source
    if not Config.Snus[itemName] then
        return {success = false, msg = Config.Locales.invalid_item}
    end

    local item = ox_inventory:GetSlot(src, slot)
    if not item then
        return {success = false, msg = Config.Locales.item_not_found}
    end

    local meta = item.metadata or {}
    local pouches = meta.pouches or Config.Snus[itemName].maxPouches

    if pouches <= 0 then
        ox_inventory:RemoveItem(src, itemName, 1, nil, slot)
        return {success = false, msg = Config.Locales.box_empty}
    end

    pouches = pouches - 1
    ox_inventory:SetMetadata(src, slot, {
        pouches = pouches,
        description = string.format(Config.Locales.snus_description, pouches)
    })

    return {success = true, msg = Config.Locales.snus_used}
end)

lib.callback.register('forge-lift:removeSnus', function(source)
    return {success = true, msg = Config.Locales.snus_removed}
end)

AddEventHandler('ox_inventory:createdItem', function(source, item, count, slot)
    local src = source
    if not src then return end

    if Config.Snus[item.name] then
        ox_inventory:SetMetadata(src, slot, {
            pouches = Config.Snus[item.name].maxPouches,
            description = string.format(
                Config.Locales.snus_description,
                Config.Snus[item.name].maxPouches
            )
        })
    end
end)