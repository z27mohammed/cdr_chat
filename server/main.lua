local RES = GetCurrentResourceName()
local LOOK = 'theme/looks/%s.css'
local ours, said, last, asked = {}, {}, {}, {} -- ours: command name in small letters -> kind

local function sayOnce(key, text)
    if not said[key] then said[key] = true; print(text) end
end

local function notice(src, key, value) TriggerClientEvent('cdr_chat:notice', src, key, value) end

--- The player himself and everyone within the distance, in the same routing bucket
local function near(src, distance)
    local out, ped, bucket = { src }, GetPlayerPed(src), GetPlayerRoutingBucket(src)
    if ped == 0 then return out end
    local here = GetEntityCoords(ped)
    for _, id in ipairs(GetPlayers()) do
        local other = tonumber(id) ~= src and GetPlayerRoutingBucket(id) == bucket and GetPlayerPed(id) or 0
        if other ~= 0 and #(here - GetEntityCoords(other)) <= distance then out[#out + 1] = tonumber(id) end
    end
    return out
end

local function speak(kind, src, raw)
    local cfg = Config.Commands[kind]
    if cfg.ace and not IsPlayerAceAllowed(src, cfg.ace) then return notice(src, 'err_denied') end
    local text, why = Clean(raw, Config.MaxLength)
    if not text then return notice(src, why, Config.MaxLength) end

    local now = GetGameTimer()
    if last[src] and now - last[src] < Config.Cooldown then return notice(src, 'err_slow') end
    last[src] = now

    local name = Bridge.GetName(src)
    if not GetPlayerName(src) then last[src] = nil; return end -- left while the framework answered
    local message = Message(kind, Clean(name, 60) or ('#' .. src), text)
    if not cfg.distance then return TriggerClientEvent('chat:addMessage', -1, message) end
    for _, id in ipairs(near(src, cfg.distance)) do TriggerClientEvent('chat:addMessage', id, message) end
end

-- FiveM hands a command that no script has registered to the chat, and the chat asks its message hooks. So we register no
-- command at all: every other script comes first, whenever it starts, and gets its command back without asking.
local function heard(src, message, ref)
    local text = type(message) == 'table' and type(message.args) == 'table' and message.args[#message.args]
    if type(src) ~= 'number' or src < 1 or type(text) ~= 'string' then return end
    local name, rest = text:match('^/(%S+)%s*(.*)$')
    local kind = name and ours[name:lower()]
    if not kind then return end
    ref.cancel()
    speak(kind, src, rest)
end

local hooked = false -- the chat forgets our hook when we stop. When the chat stops, it is gone with it
AddEventHandler('onResourceStop', function(name) if name == 'chat' then hooked = false end end)
local function hook()
    if hooked then return end
    if GetResourceState('chat') ~= 'started' then
        return sayOnce('chat', '^3the built-in "chat" is not running. cdr_chat dresses that one: add `ensure chat` to server.cfg.^0')
    end
    hooked = pcall(function() exports.chat:registerMessageHook(heard) end)
    if not hooked then sayOnce('hook', '^3this "chat" is too old for our commands (it has no registerMessageHook). The look works, /me, /do, /ooc and /announce are off.^0') end
end

--- Tells players which commands are ours, for the suggestions in their language. gone = kinds another script has just taken
local function tell(src, gone)
    local mine = gone or {}
    for _, kind in pairs(ours) do
        local ace = Config.Commands[kind].ace
        mine[kind] = not ace or IsPlayerAceAllowed(src, ace) and true or false
    end
    TriggerClientEvent('cdr_chat:commands', src, mine)
end

--- Which names are free, who else has one, is there another theme
local function look()
    hook()
    local owner, before = {}, ours
    for _, c in ipairs(GetRegisteredCommands()) do owner[c.name:lower()] = c.resource or '?' end
    ours = {}
    for kind, cfg in pairs(Config.Commands) do
        local name = cfg.name:lower()
        if owner[name] then
            sayOnce(name .. owner[name], ('^3/%s belongs to "%s", so cdr_chat leaves it alone. Want ours? Give it another name in config.lua.^0'):format(name, owner[name]))
        elseif hooked then
            ours[name] = kind
        end
    end
    for _, id in ipairs(GetPlayers()) do
        local gone = {}
        for name, kind in pairs(before) do if not ours[name] then gone[kind] = false end end
        tell(id, gone)
    end
    for i = 0, GetNumResources() - 1 do
        local res = GetResourceByFindIndex(i)
        if res and res ~= RES and GetResourceState(res) == 'started' and GetNumResourceMetadata(res, 'chat_theme') > 0 then
            sayOnce('theme' .. res, ('^3"%s" is a chat theme too. Two themes mix: stop one of them.^0'):format(res))
        end
    end
end

-- Again whenever a script has started or stopped, many at once only one time. Before the chat sends its own list (after 500 ms).
local waiting = false
local function later()
    if waiting then return end
    waiting = true
    SetTimeout(250, function() waiting = false; look() end)
end
AddEventHandler('onServerResourceStart', later)
AddEventHandler('onServerResourceStop', later)

-- A page of the chat has loaded the theme. No arguments: whatever a client sends along is ignored.
RegisterNetEvent('cdr_chat:hello', function()
    local src, now = source, GetGameTimer()
    if asked[src] and now - asked[src] < 500 then return end
    asked[src] = now
    tell(src)
end)

AddEventHandler('playerDropped', function()
    local src = source
    last[src], asked[src] = nil, nil
end)

--- exports.cdr_chat:Send(target, kind, name, text)
--- target: player id, list of ids, or -1. kind: 'me' | 'do' | 'ooc' | 'announce' | 'system' | 'error'
--- @return boolean sent at least one player got it. Players who have left are skipped
exports('Send', function(target, kind, name, text)
    text = Clean(text, 1000)
    local message, sent = text and Message(kind, Clean(name, 60) or '', text), false
    if not message then return false end
    for _, id in ipairs(type(target) == 'table' and target or { target }) do
        id = type(id) == 'string' and tonumber(id) or id -- GetPlayers() gives strings
        if math.type(id) == 'integer' and (id == -1 or GetPlayerName(id)) then
            TriggerClientEvent('chat:addMessage', id, message)
            sent = true
        end
    end
    return sent
end)

if not tostring(Config.Look):match('^[%w_-]+$') or not LoadResourceFile(RES, LOOK:format(Config.Look)) then
    print(('^3there is no look "%s" in theme/looks/, so the players see "hud".^0'):format(Config.Look))
end
later()
