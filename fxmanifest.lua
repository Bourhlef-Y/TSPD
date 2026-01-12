fx_version 'cerulean'
game 'gta5'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client/functions.lua',
    'client/main.lua',
    'client/vestiaires.lua',
    'client/garages.lua',
    'client/armureries.lua',
    'client/interaction.lua',
    'client/peds.lua',
    'client/handcuff.lua'
}

server_script 'server/main.lua'

ui_page 'web/dist/index.html'

files {
    'web/dist/index.html',
    'web/dist/assets/*.js',
    'web/dist/assets/*.css',
    'web/dist/grades/**/*.png',
    'web/dist/grades/**/*.jpg',
    'web/dist/grades/**/*.svg'
}