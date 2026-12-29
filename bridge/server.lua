-- Framework bridge: what is the character of a player called. Edit freely.
Bridge = {}

local core = {} -- the shared objects are big: fetched once, and again after a restart of the framework
AddEventHandler('onResourceStop', function(name) core[name] = nil end)

local function character(src)
    if GetResourceState('qbx_core') == 'started' then
        local p = exports.qbx_core:GetPlayer(src)
        return p and p.PlayerData.charinfo
    elseif GetResourceState('qb-core') == 'started' then
        core['qb-core'] = core['qb-core'] or exports['qb-core']:GetCoreObject()
        local p = core['qb-core'].Functions.GetPlayer(src)
        return p and p.PlayerData.charinfo
    elseif GetResourceState('es_extended') == 'started' then
        core.es_extended = core.es_extended or exports.es_extended:getSharedObject()
        local p = core.es_extended.GetPlayerFromId(src)
        return p and { firstname = p.getName() }
    end
end

--- Character name, or the FiveM name without a framework or before a character is chosen
function Bridge.GetName(src)
    if Config.Names ~= 'player' then
        local ok, c = pcall(character, src)
        if ok and c and c.firstname then return ('%s %s'):format(c.firstname, c.lastname or '') end
        if not ok then print(('^3the framework gave no character name: %s^0'):format(c)) end
    end
    return GetPlayerName(tostring(src))
end
