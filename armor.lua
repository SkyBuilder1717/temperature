local S = ...

if core.registered_items["mcl_core:packed_ice"] then
    temperature.register_armor("ice", {
        description = {
            ["helmet"] = S("Ice helmet"),
            ["chestplate"] = S("Ice chestplate"),
            ["leggings"] = S("Ice leggings"),
            ["boots"] = S("Ice boots"),
        },
        material = "mcl_core:packed_ice",
        defend = 2,
        add = -5,
    })
elseif core.registered_items["default:ice"] then
    temperature.register_armor("ice", {
        description = {
            ["helmet"] = S("Ice helmet"),
            ["chestplate"] = S("Ice chestplate"),
            ["leggings"] = S("Ice leggings"),
            ["boots"] = S("Ice boots"),
        },
        material = "default:ice",
        defend = 2,
        add = -5,
    })
end

if core.registered_items["mcl_mobitems:feather"] then
    temperature.register_armor("leather", {
        description = {
            ["helmet"] = S("Warm helmet"),
            ["chestplate"] = S("Warm chestplate"),
            ["leggings"] = S("Warm leggings"),
            ["boots"] = S("Warm boots"),
        },
        material = "mcl_mobitems:feather",
        defend = 1,
        add = 5,
    })
elseif core.registered_items["mobs:leather"] then
    temperature.register_armor("leather", {
        description = {
            ["helmet"] = S("Leather helmet"),
            ["chestplate"] = S("Leather chestplate"),
            ["leggings"] = S("Leather leggings"),
            ["boots"] = S("Leather boots"),
        },
        material = "mobs:leather",
        defend = 1,
        add = 5,
    })
end