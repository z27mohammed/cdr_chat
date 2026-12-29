fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'cdr_chat'
author 'Cedar Scripts'
description 'Chat theme and roleplay chat for the built-in FiveM chat. Three looks, right-to-left text, /me /do /ooc /announce. Qbox / QBCore / ESX / standalone. EN / IT / AR / DE / FR / ES / PT-BR / TR / PL / NL. Support: discord.gg/N7MJxzhPAS'
version '1.0.0'
license 'MIT'

shared_scripts {
    'config.lua',
    'shared/text.lua',
    'shared/check.lua',
}

client_script 'client/main.lua'

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
}

files {
    'locales/*.json',
    'theme/chat.js',
    'theme/base.css',
    'theme/looks/*.css',
    'theme/fonts/*.woff2',
}

-- The built-in chat reads this. theme/chat.js then loads base.css and the look from config.lua.
chat_theme 'cdr_chat' {
    script = 'theme/chat.js',
    msgTemplates = {
        default = '<div class="cdr cdr-chat"><div class="cdr-who">{0}</div><div class="cdr-txt">{1}</div></div>',
        defaultAlt = '<div class="cdr cdr-plain"><div class="cdr-txt">{0}</div></div>',
        print = '<div class="cdr cdr-print"><div class="cdr-txt">{0}</div></div>',
    },
}
