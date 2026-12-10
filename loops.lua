local S = ...

local function check_bypass(player)
    return not core.check_player_privs(player, {temperature_bypass=true})
end

local function ui_update(player)
    local meta = player:get_meta()
    local heat = math.round(core.get_biome_data(player:get_pos()).heat / 2)
    local temp = temperature.get(player)
    if check_bypass(player) then
        temperature.run(player)
    end
    player:hud_change(meta:get_int("temperature:biome"), "text", S("Temperature: @1", heat .. "°C"))
    player:hud_change(meta:get_int("temperature:body"), "text", S("Your temperature: @1", temp .. "°C"))
end

local function loop()
    core.after(1,function()
        for _, player in ipairs(core.get_connected_players()) do
            ui_update(player)
        end
        loop()
    end)
end
local function looptemp()
    core.after(2.5, function()
        for _, player in ipairs(core.get_connected_players()) do
            if check_bypass(player) then
                temperature.temp_change(player)
            end
        end
        looptemp()
    end)
end
local function loopdamage()
    core.after(6, function()
        for _, player in ipairs(core.get_connected_players()) do
            if check_bypass(player) then
                temperature.check_damage(player)
            end
        end
        loopdamage()
    end)
end
loop()
looptemp()
loopdamage()

core.register_on_respawnplayer(function(player)
    if player and player:is_player() then
        temperature.set(player, 25)
        ui_update(player)
    end
end)