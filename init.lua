local modname = core.get_current_modname()
local modpath = core.get_modpath(modname)
local S = core.get_translator(modname)

temperature = {
    -- Items
    armor_types = {
        armor_head = {"helmet", "Helmet"},
        armor_torso = {"chestplate", "Chestplate"},
        armor_legs = {"leggings", "Leggings"},
        armor_feet = {"boots", "Boots"}
    },
    registered_armor = {},

    -- Files
    files = {
        "api",
        "loops",
        "armor"
    },

    -- HUD
    status = {
        type = "image",
        position = {x = 1, y = 0.9},
        offset = {x = -218, y = 0},
        text = "",
        scale = { x = 7, y = 7},
        alignment = { x = 1, y = 0 },
        z_index = -11
    },
    freeze = {
        type = "image",
        position = {x = 0, y = 0.5},
        offset = {x = 0, y = 0},
        text = "temperature_freeze.png^[opacity:0",
        scale = { x = 6, y = 6},
        alignment = { x = 1, y = 0 },
        z_index = -10
    },
    biome = {
        type = "text",
        position = {x = 0.998, y = 0.95},
        offset = {x = -220, y = 0},
        text = S("Temperature: @1", "-"),
        number = 0xFFFFFF,
        scale = { x = 7, y = 7},
        alignment = { x = 1, y = 0 },
        z_index = -9
    },
    body = {
        type = "text",
        position = {x = 0.99, y = 0.965},
        offset = {x = -220, y = 0},
        text = S("Your temperature: @1", "-"),
        number = 0xFFFFFF,
        scale = { x = 7, y = 7},
        alignment = { x = 1, y = 0 },
        z_index = -9
    },
    icon = {
        type = "image",
        position = {x = 1, y = 0.9},
        offset = {x = -190, y = 0},
        text = "[combine:8x8:-8,-8=character.png",
        scale = { x = 7, y = 7},
        alignment = { x = 1, y = 0 },
        z_index = -12
    }
}

for _, path in ipairs(temperature.files) do
    loadfile(modpath.."/"..path..".lua")(S)
end

core.register_privilege("temperature_bypass", {
    description = S("Reflects the attack of cold or sun."),
    give_to_singleplayer = false,
})

core.register_chatcommand("set_temp", {
    params = S("<player> <value>"),
    description = S("Sets player's temperature."),
    privs = {temperature_bypass = true},
    func = function(name, param)
        local target, value = param:match("^(%S+)%s+(%-?%d+)$")
        if not target or not value then
            return false, S("Usage: /set_temp <player> <value>")
        end

        local player = core.get_player_by_name(target)
        if not player then
            return false, S("Player @1 is not online.", target)
        end

        value = tonumber(value)
        temperature.set(player, value)
        temperature.run(player)

        core.chat_send_player(name, S("Temperature of @1 now is @2.", target, value .. "°C"))
        if name ~= target then
            core.chat_send_player(target, S("Your temperature now is @1.", value.."°C"))
        end
        return true
    end,
})