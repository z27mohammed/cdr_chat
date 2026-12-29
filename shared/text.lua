-- Player text and the message kinds, used on both sides.

-- Every kind carries its own markup, so a message stays right when this script restarts.
-- The chat escapes the arguments. Never put player text into a template.
local WHO, TEXT = '<div class="cdr-who">{0}</div>', '<div class="cdr-txt">{1}</div>'
local ONLY = '<div class="cdr-txt">{0}</div>'
local INNER = { ['me'] = WHO .. TEXT, ['do'] = TEXT .. WHO, ['ooc'] = WHO .. TEXT, announce = ONLY, system = ONLY, error = ONLY }

--- @return table|nil message for chat:addMessage, nil for a kind that does not exist
function Message(kind, name, text)
    local inner = INNER[kind]
    if not inner then return end
    return { template = ('<div class="cdr cdr-%s">%s</div>'):format(kind, inner), args = inner == ONLY and { text } or { name, text } }
end

-- Characters nobody sees, taken out: soft hyphen, grapheme joiner, Arabic letter mark, Hangul and Khmer fillers, Mongolian
-- separator, zero width space, direction marks, overrides and isolates, byte order mark, annotation marks, more variation marks, tags.
local HIDDEN = { { 0xAD }, { 0x34F }, { 0x61C }, { 0x115F, 0x1160 }, { 0x17B4, 0x17B5 }, { 0x180B, 0x180F }, { 0x200B }, { 0x200E, 0x200F }, { 0x202A, 0x202E }, { 0x2060, 0x206F },
    { 0x3164 }, { 0xFEFF }, { 0xFFA0 }, { 0xFFF9, 0xFFFB }, { 0xE0000, 0xE01EF } }
-- Marks that sit on a letter (Latin, Cyrillic, Arabic, Thai, symbols): at most two each
local MARKS = { { 0x300, 0x36F }, { 0x483, 0x489 }, { 0x64B, 0x65F }, { 0x670 }, { 0xE31 }, { 0xE34, 0xE3A }, { 0xE47, 0xE4E }, { 0x1AB0, 0x1AFF }, { 0x1DC0, 0x1DFF }, { 0x20D0, 0x20FF }, { 0xFE20, 0xFE2F } }
-- Blank, but wanted between other characters: the joiners of Persian and emoji, emoji variation marks
local JOINERS = { { 0x200C, 0x200D }, { 0xFE00, 0xFE0F } }
local SPACES = { { 0, 32 }, { 0x7F, 0xA0 }, { 0x1680 }, { 0x2000, 0x200A }, { 0x2028, 0x2029 }, { 0x202F }, { 0x205F }, { 0x2800 }, { 0x3000 } }

local function within(list, c)
    for _, r in ipairs(list) do
        if c >= r[1] and c <= (r[2] or r[1]) then return true end
    end
end

--- One clean line: no control or hidden characters, no colour codes of the chat, at most two accents on one letter.
--- @return string|nil text nil = nothing is left, or it is no text at all
--- @return string|nil why key of the text for the player: 'err_empty' | 'err_long'
function Clean(s, max)
    if type(s) ~= 'string' then return nil, 'err_empty' end
    if #s > max * 8 then return nil, 'err_long' end
    if not utf8.len(s) then return nil, 'err_empty' end
    local out, marks, seen = {}, 0, false
    for _, c in utf8.codes(s) do
        if c > 32 and c < 0x7F then
            marks, seen = 0, true
            out[#out + 1] = string.char(c)
        elseif within(SPACES, c) then
            marks = 0
            out[#out + 1] = ' '
        elseif within(MARKS, c) then
            marks = marks + 1
            if marks <= 2 then out[#out + 1] = utf8.char(c) end
        elseif within(JOINERS, c) then
            out[#out + 1] = utf8.char(c)
        elseif not within(HIDDEN, c) then
            marks, seen = 0, true
            out[#out + 1] = utf8.char(c)
        end
    end
    if not seen then return nil, 'err_empty' end
    s = table.concat(out):gsub('%^+#%x?%x?%x?%x?%x?%x?', ''):gsub('%^+[%d%*_~=/r]', '')
    while s:find('~%l~') do s = s:gsub('~%l~', '') end
    s = s:gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '')
    if s == '' then return nil, 'err_empty' end
    if utf8.len(s) > max then return nil, 'err_long' end
    return s
end
