local RES = GetCurrentResourceName()
local LANGUAGES = { [0] = 'en', [1] = 'fr', [2] = 'de', [3] = 'it', [4] = 'es', [5] = 'pt-br', [6] = 'pl', [11] = 'es' } -- GetCurrentLanguage

------------------------------------------------------------------------------------------------------------------------
-- Language
------------------------------------------------------------------------------------------------------------------------
local function strings(code)
    return code and json.decode(LoadResourceFile(RES, ('locales/%s.json'):format(code:lower())) or 'null')
end
local wanted = Config.Locale ~= 'auto' and Config.Locale or GetConvar('ox:locale', '')
local L = strings(wanted ~= '' and wanted or LANGUAGES[GetCurrentLanguage()]) or strings('en')

--- One line for this player only
local function line(kind, text, extra)
    local message = Message(kind, '', text)
    message.cdr = extra
    TriggerEvent('chat:addMessage', message)
end

RegisterNetEvent('cdr_chat:notice', function(key, value)
    if L[key] then line('error', L[key]:format(value)) end
end)

------------------------------------------------------------------------------------------------------------------------
-- Suggestions, only for commands that are really ours
------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('cdr_chat:commands', function(mine)
    for kind, allowed in pairs(mine) do
        local name = '/' .. Config.Commands[kind].name
        if allowed then
            TriggerEvent('chat:addSuggestion', name, L[kind .. '_help'], { { name = L.text, help = L.text_help:format(Config.MaxLength) } })
        else
            TriggerEvent('chat:removeSuggestion', name)
        end
    end
end)

------------------------------------------------------------------------------------------------------------------------
-- The player's own settings
------------------------------------------------------------------------------------------------------------------------
local ORDER = { 'size', 'place', 'background', 'time', 'motion' }
local POSSIBLE = { size = 'small, normal, big', place = 'top, bottom, left, right', background = '0-100', time = 'on, off', motion = 'on, off' }
local SETTINGS = 'size, place, background, time, motion, reset'
local function word(v) if type(v) == 'boolean' then return v and 'on' or 'off' end return tostring(v) end

local mine
local function load()
    mine = {}
    local ok, saved = pcall(json.decode, GetResourceKvpString('look') or '{}')
    if not ok or type(saved) ~= 'table' then saved = {} end
    for _, k in ipairs(ORDER) do
        local good = Setting(k, Config.Defaults[k], saved[k])
        if good == nil then good = Config.Defaults[k] end
        mine[k] = good
    end
end
load()

local look = tostring(Config.Look)
if not look:match('^[%w_-]+$') or not LoadResourceFile(RES, ('theme/looks/%s.css'):format(look)) then look = 'hud' end

-- theme/chat.js asks for this when the chat loads the theme and after every change
RegisterNUICallback('look', function(_, cb)
    cb({ look = look, size = mine.size, place = mine.place, background = mine.background, time = mine.time, motion = mine.motion })
    TriggerServerEvent('cdr_chat:hello')
    if Config.LookCommand then
        TriggerEvent('chat:addSuggestion', '/' .. Config.LookCommand, L.look_help, { { name = L.setting, help = SETTINGS }, { name = L.value, help = 'small normal big / top bottom left right / 0-100 / on off' } })
    end
end)

local function change(_, args)
    local key, value = (args[1] or ''):lower(), table.concat(args, ' ', 2)
    if key == '' then
        local now = {}
        for i, k in ipairs(ORDER) do now[i] = k .. ' ' .. word(mine[k]) end
        line('system', L.look_now:format(table.concat(now, ', ')))
        return line('system', L.look_example:format(('/%s size big'):format(Config.LookCommand)))
    elseif key == 'reset' then
        DeleteResourceKvp('look')
        load()
        return line('system', L.look_reset, 'look')
    elseif not POSSIBLE[key] then
        return line('error', L.look_wrong:format(SETTINGS))
    end
    local good = Setting(key, mine[key], value)
    if good == nil then return line('error', L.look_wrong:format(POSSIBLE[key])) end
    mine[key] = good
    SetResourceKvp('look', json.encode(mine))
    line('system', L.look_saved:format(key .. ' ' .. word(good)), 'look')
end
for _, c in ipairs(Config.LookCommand and GetRegisteredCommands() or {}) do
    if c.name:lower() == Config.LookCommand:lower() and c.resource ~= RES then
        print(('^3/%s belongs to "%s", so cdr_chat leaves it alone.^0'):format(c.name, c.resource))
        Config.LookCommand = false
        break
    end
end
if Config.LookCommand then RegisterCommand(Config.LookCommand, change, false) end
