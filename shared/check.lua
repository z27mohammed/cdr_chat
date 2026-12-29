-- Looks at config.lua once, on both sides. What cannot work is named in the server console and left out.
local function wrong(text)
    if IsDuplicityVersion() then print(('^3config.lua: %s^0'):format(text)) end
end

------------------------------------------------------------------------------------------------------------------------
-- The settings a player can change
------------------------------------------------------------------------------------------------------------------------
local SIZES, SWITCH = { small = 'small', normal = 'normal', big = 'big' }, { on = true, off = false }
local CHECK = {
    size = function(_, x) return SIZES[x] end,
    place = function(old, words)
        local v, h = old:match('^(%a+)-(%a+)$')
        for w in words:gmatch('%a+') do
            if w == 'top' or w == 'bottom' then v = w elseif w == 'left' or w == 'right' then h = w else return end
        end
        return words:find('%a') and v .. '-' .. h
    end,
    background = function(_, x) local n = tonumber((x:gsub('%%', ''))); return n and n >= 0 and n <= 100 and math.floor(n) or nil end,
    time = function(_, x) return SWITCH[x] end,
    motion = function(_, x) return SWITCH[x] end,
}

--- What is typed, stored or configured -> a value that is allowed, or nil. old = the value so far (place changes only one side)
function Setting(key, old, value)
    if type(value) == 'boolean' then value = value and 'on' or 'off' end
    return CHECK[key] and CHECK[key](old, tostring(value):lower())
end

local given, defaults = type(Config.Defaults) == 'table' and Config.Defaults or {}, { size = 'normal', place = 'top-left', background = 80, time = false, motion = true }
for key, value in pairs(given) do
    local good = Setting(key, defaults[key], value)
    if good == nil then wrong(('Defaults.%s = %s does not work and is ignored.'):format(key, value)) else defaults[key] = good end
end
Config.Defaults = defaults

------------------------------------------------------------------------------------------------------------------------
-- Commands and numbers
------------------------------------------------------------------------------------------------------------------------
local KINDS = { 'me', 'do', 'ooc', 'announce' }
local entries, commands, used = type(Config.Commands) == 'table' and Config.Commands or {}, {}, {}
for _, kind in ipairs(KINDS) do
    local c = entries[kind]
    local name = type(c) == 'table' and c.name
    if not c or type(c) == 'table' and name == false then -- switched off
    elseif type(name) ~= 'string' or not name:match('^[^%s/]+$') then
        wrong(('Commands["%s"] needs a name without slash and spaces, or name = false. It is off.'):format(kind))
    elseif used[name:lower()] then
        wrong(('Commands["%s"] and Commands["%s"] are both called /%s. The second one is off.'):format(used[name:lower()], kind, name))
    elseif kind == 'announce' and type(c.ace) ~= 'string' then
        wrong('Commands["announce"] needs an ace, or everybody could use it. It is off.')
    elseif kind ~= 'announce' and c.distance ~= false and not (type(c.distance) == 'number' and c.distance > 0) then
        wrong(('Commands["%s"] needs distance = metres, or false for everyone. It is off.'):format(kind))
    else
        used[name:lower()] = kind
        commands[kind] = { name = name, distance = kind ~= 'announce' and c.distance, ace = kind == 'announce' and c.ace }
    end
    entries[kind] = nil
end
for key in pairs(entries) do wrong(('Commands["%s"] is ignored, there are only me, do, ooc and announce.'):format(key)) end
Config.Commands = commands

local function number(key, min, max, default)
    local n = Config[key]
    if type(n) == 'number' and n >= min and n <= max then Config[key] = math.floor(n) return end
    wrong(('%s = %s does not work, %d is used.'):format(key, n, default))
    Config[key] = default
end
number('MaxLength', 1, 1000, 200)
number('Cooldown', 0, 3600000, 1000)

if Config.LookCommand and not (type(Config.LookCommand) == 'string' and Config.LookCommand:match('^[^%s/]+$')) then
    wrong('LookCommand needs a name without slash and spaces, or false. It is off.')
    Config.LookCommand = false
end
if type(Config.Locale) ~= 'string' then Config.Locale = 'auto' end
