Config = {}

-- The look of the chat for the whole server: 'hud' | 'captions' | 'notepad',
-- or the name of your own file in theme/looks/ (without .css)
Config.Look = 'hud'

-- 'auto': the language from `setr ox:locale "de"` in server.cfg. Without that line, the language of each player's game.
-- Or fixed: 'en', 'it', 'ar', 'de', 'fr', 'es', 'pt-br', 'tr', 'pl', 'nl'
Config.Locale = 'auto'

------------------------------------------------------------------------------------------------------------------------
-- Roleplay commands. name = what players type, without the slash (false switches the command off).
-- distance = metres, false = everyone on the server.
-- A command that another script has belongs to that script, always. The server console says so once.
------------------------------------------------------------------------------------------------------------------------
Config.Commands = {
    ['me'] = { name = 'me', distance = 20.0 },
    ['do'] = { name = 'do', distance = 20.0 },
    ['ooc'] = { name = 'ooc', distance = 20.0 },
    ['announce'] = { name = 'announce', ace = 'cdr_chat.announce' }, -- server.cfg: add_ace group.admin cdr_chat.announce allow
}

Config.Names = 'character'            -- 'character' | 'player' (FiveM name). Without a framework always the FiveM name
Config.MaxLength = 200                -- characters per message
Config.Cooldown = 1000                -- ms a player waits between two of these messages

------------------------------------------------------------------------------------------------------------------------
-- What each player can change with /chatlook (saved on his PC). These are the values before he does.
------------------------------------------------------------------------------------------------------------------------
Config.LookCommand = 'chatlook'       -- false switches it off
Config.Defaults = {
    size = 'normal',                  -- 'small' | 'normal' | 'big'
    place = 'top-left',               -- 'top-left' | 'top-right' | 'bottom-left' | 'bottom-right' (bottom = above the minimap)
    background = 80,                  -- 0 to 100
    time = false,                     -- time in front of every message
    motion = true,                    -- false = nothing slides or fades
}
