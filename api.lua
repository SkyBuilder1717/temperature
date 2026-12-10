local S = ...

local armor_defined = core.get_modpath("3d_armor")
local armor_defined_mcl = core.get_modpath("mcl_armor")
local mtg_default = core.get_modpath("default")

local water_nodes = {
    ["default:water_source"] = true,
    ["default:river_water_source"] = true,
    ["default:water_flowing"] = true,
    ["default:river_water_flowing"] = true,
    ["mcl_core:water_source"] = true,
    ["mcl_core:river_water_source"] = true,
    ["mcl_core:water_flowing"] = true,
    ["mcl_core:river_water_flowing"] = true
}

local temp_effects = {
    {max = -10, status = "minus_3", effect = "temperature_freeze.png^[opacity:255", speed = 0.1},
    {max = 0, status = "minus_3", effect = "temperature_freeze.png^[opacity:234", speed = 0.25},
    {max = 5, status = "minus_2", effect = "temperature_freeze.png^[opacity:145", speed = 0.5},
    {max = 10, status = "minus_1", effect = "temperature_freeze.png^[opacity:75", speed = 0.75},
    {max = 25, status = "0", effect = "temperature_freeze.png^[opacity:0", speed = 1},
    {max = 30, status = "1", effect = "temperature_sun_attack.png^[opacity:10", speed = 0.975},
    {max = 35, status = "2", effect = "temperature_sun_attack.png^[opacity:25", speed = 0.95},
    {max = 40, status = "3", effect = "temperature_sun_attack.png^[opacity:75", speed = 0.8},
    {max = math.huge, status = "3", effect = "temperature_sun_attack.png^[opacity:100", speed = 0.8}
}

local armor_parts = {
    helmet = "head",
    chestplate = "torso",
    leggings = "legs",
    boots = "feet"
}

local armor_recipes = {
    helmet = {
        {"M", "M", "M"},
        {"M", "", "M"}
    },
    chestplate = {
        {"M", "", "M"},
        {"M", "M", "M"},
        {"M", "M", "M"}
    },
    leggings = {
        {"M", "M", "M"},
        {"M", "", "M"},
        {"M", "", "M"}
    },
    boots = {
        {"M", "", "M"},
        {"M", "", "M"}
    }
}

local function get_craft_armor_recipe(part, material)
    local recipe = armor_recipes[part]
    if not recipe then
        return nil
    end

    local result = {}

    for y, row in ipairs(recipe) do
        result[y] = {}

        for x, ingredient in ipairs(row) do
            result[y][x] = ingredient == "M" and material or ""
        end
    end

    return result
end

function temperature.register_armor(name, def)
    for part, names in pairs(temperature.armor_types) do
        local tpe = names[1]
        if not armor_defined and not armor_defined_mcl then
            return
        end
        local iname = "temperature:"..tpe.."_"..name
        local groups = {armor_heal=0, armor_use=500}

        if armor_defined then
            groups[part] = 1
            armor:register_armor(iname, {
                description = def.description[tpe],
                inventory_image = "temperature_inv_"..tpe.."_"..name.."_armor.png",
                groups = groups,
                armor_groups = {fleshy=def.defend},
                damage_groups = {cracky=1, snappy=1, choppy=1, crumbly=2, level=0},
            })
        elseif armor_defined_mcl then
            mcl_armor.register_set({
                name = name.."_armor",
                descriptions = {
                    head = def.description["helmet"],
                    torso = def.description["chestplate"],
                    legs = def.description["leggings"],
                    feet = def.description["boots"]
                },
                durability = 80,
                durabilities = {
                    head = 200,
                    torso = 200,
                    legs = 200,
                    feet = 200,
                },
                enchantability = 0,
                points = {
                    head = 1,
                    torso = 1,
                    legs = 1,
                    feet = 1,
                },
                toughness = 0,
                groups = groups,
                textures = {
                    head = "3d_armor_helmet_"..name..".png",
                    torso = "3d_armor_chestplate_"..name..".png",
                    legs = "3d_armor_leggings_"..name..".png",
                    feet = "3d_armor_boots_"..name.."_mcl.png",
                },
            })
        end
        local m = def.material
        local recipe = get_craft_armor_recipe(tpe, m)
        core.register_craft({
            output = iname,
            recipe = recipe,
        })
    end

    temperature.registered_armor[name] = def
end

function temperature.get(player)
    local meta = player:get_meta()
    if meta:get("temperature:temp") == "" then
        return 25
    end
    return meta:get_int("temperature:temp")
end

function temperature.add(player, amount)
    temperature.set(player, temperature.get(player) + amount)
end

function temperature.set(player, value)
    player:get_meta():set_int("temperature:temp", value)
end

function temperature.run(player)
    local meta = player:get_meta()
    local temp = temperature.get(player)
    local effect = temp_effects[#temp_effects]
    for _, data in ipairs(temp_effects) do
        if temp < data.max then
            effect = data
            break
        end
    end

    player:hud_change(meta:get_int("temperature:status"), "text", "temperature_" .. effect.status .. ".png")
    player:hud_change(meta:get_int("temperature:freeze"), "text", effect.effect)

    if core.global_exists("player_api") then
        local textures = player_api.get_textures(player)
        if textures and textures[1] then
            player:hud_change(
                meta:get_int("temperature:icon"),
                "text",
                "[combine:8x8:-8,-8=" .. textures[1]
            )
        end
    end

    if meta:get_float("temperature:last_speed") ~= effect.speed then
        player:set_physics_override({
            speed = effect.speed
        })
        meta:set_float("temperature:last_speed", effect.speed)
    end
end

local function damage(player, dmg)
    local hp = player:get_hp()
    player:set_hp(hp - dmg)
end

function temperature.check_damage(player)
    local temp = temperature.get(player)
    local damage = 0

    if temp < 0 then
        damage = 2
    elseif temp < 10 or temp > 40 then
        damage = 1
    end

    if damage > 0 then
        player:set_hp(player:get_hp() - damage)
    end
end

local function get_armor_inventory(player)
    local name = player:get_player_name()

    if armor_defined then
        return core.get_inventory({
            type = "detached",
            name = name .. "_armor"
        })
    elseif core.get_modpath("mcl_inventory") then
        return core.get_inventory({
            type = "player",
            name = name
        })
    end

    return nil
end

local function have_armor(player, itemname)
    local inv = get_armor_inventory(player)

    return inv and inv:contains_item("armor", itemname) or false
end

local function damage_armors(player, name, amount)
    local inv = get_armor_inventory(player)
    if not inv then
        return
    end

    local armor_list = inv:get_list("armor")
    if not armor_list then
        return
    end

    for i, itemstack in ipairs(armor_list) do
        if itemstack:get_name() == name then
            itemstack:set_wear(itemstack:get_wear() + amount)
            inv:set_stack("armor", i, itemstack)
        end
    end
end

local function find_node(player, name, radius)
    local pos = player:get_pos()
    local offset = {
        x = radius,
        y = radius,
        z = radius,
    }

    local nodes = core.find_nodes_in_area(
        vector.subtract(pos, offset),
        vector.add(pos, offset),
        {name}
    )

    return #nodes
end

local function get_time()
    local timeofday = core.get_timeofday()
	local time = math.floor(timeofday * 1440)
	local minute = time % 60
	local hour = (time - minute) / 60
	return hour, minute
end

local function check_night()
    local hour = math.floor(core.get_timeofday() * 24)
    return hour >= 20 or hour < 6
end

function temperature.temp_change(player)
    local pos = player:get_pos()
    local temp = temperature.get(player)
    local biome = core.get_biome_data(pos)
    local heat = math.round(biome.heat / 2)
    local btemp = heat

    if check_night() then
        btemp = btemp - 5
    end

    for armor_name, def in pairs(temperature.registered_armor) do
        for _, names in pairs(temperature.armor_types) do
            local part = names[1]
            local itemname = "temperature:" .. part .. "_" .. armor_name

            if armor_defined_mcl then
                itemname = itemname .. "_armor"
            end

            if have_armor(player, itemname) then
                damage_armors(player, itemname, math.abs(heat) * 4)
                btemp = btemp + def.add
            end
        end
    end

    local nodename = core.get_node(pos).name
    if water_nodes[nodename] then
        btemp = btemp - 3
    end

    local lava_namespace = core.get_modpath("mcl_core") and "mcl_core" or mtg_default and "default"
    if lava_namespace then
        btemp = btemp
            + find_node(player, lava_namespace .. ":lava_source", 4)
            + find_node(player, lava_namespace .. ":lava_flowing", 4)
    end

    local torch_namespace = core.get_modpath("mcl_torches") and "mcl_torches" or mtg_default and "default"
    if torch_namespace then
        btemp = btemp
            + find_node(player, torch_namespace .. ":torch", 1)
            + find_node(player, torch_namespace .. ":torch_wall", 1)
            + find_node(player, torch_namespace .. ":torch_ceiling", 1)
    end

    if btemp ~= temp then
        temperature.add(player, btemp > temp and 1 or -1)
    end
end

core.register_on_joinplayer(function(player)
    local meta = player:get_meta()
    meta:set_int("temperature:status", player:hud_add(temperature.status))
    meta:set_int("temperature:biome", player:hud_add(temperature.biome))
    meta:set_int("temperature:body", player:hud_add(temperature.body))
    meta:set_int("temperature:freeze", player:hud_add(temperature.freeze))
    meta:set_int("temperature:icon", player:hud_add(temperature.icon))
end)