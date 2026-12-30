fx_version 'cerulean'
game 'gta6'
lua54 'yes'

name 'ascend-multicharacter'
author 'Sanyo'
description 'Several characters for each player, for ascend-base on ZexM'
version '2.0.0'

shared_scripts {
    '@ascend-base/bridge/qb/names.lua', -- keep first
    '@ox_lib/init.lua',
    '@ascend-base/shared/locale.lua',
    'locales/en.lua', -- keep before the others: they fall back on it
    'locales/*.lua',
    'config.lua'
}

client_scripts {
    'client/scene.lua', -- keep first: it makes the Characters table the other file uses
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/characters.lua', -- keep first: it makes the Characters table the other files use
    'server/looks.lua',
    'server/main.lua',
    'server/commands.lua'
}

ui_page 'html/index.html'

files {
    'data/countries.json',
    'html/index.html',
    'html/style.css',
    'html/app.js'
}

dependencies {
    'oxmysql',
    'ascend-base',
    'ox_lib'
}

provide 'qb-multicharacter'
