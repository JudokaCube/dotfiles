-- Load the distro uosc package when a user-local copy is not installed.
local utils = require 'mp.utils'
local local_uosc = mp.command_native({'expand-path', '~~/scripts/uosc/main.lua'})
local system_uosc = '/usr/share/mpv/scripts/uosc/main.lua'
if not utils.file_info(local_uosc) and utils.file_info(system_uosc) then
    mp.commandv('load-script', system_uosc)
end
