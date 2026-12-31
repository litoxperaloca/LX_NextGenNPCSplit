--[[
    LX_NextGenNPCSplit - mensajes ya escritos para Amy, por tema.

    Cada uno se manda como si lo hubiera escrito ese jugador: ella contesta y decide igual que siempre. Estan en la rueda
    de gestos (bajo su nombre), en el menu de su chat, con clic derecho sobre ella y con una tecla (coma, se cambia en
    las opciones). Los textos son UI_LXNN_t_<tema> y UI_LXNN_q_<mensaje>, en textos.json.
]]
require "LXNN_Core"

local TOPICS = {
    { "help", { "come", "cover_me", "attack", "stop", "run", "quiet", "hold_fire" } },
    { "other", { "with", "check", "heal", "feed", "bandage" }, others = true },
    { "base", { "home_here", "go_home", "board", "unboard", "watch", "tidy", "clean", "lights", "generator" } },
    { "gear", { "best", "gun", "carrying", "repair", "heavy", "find_weapons", "find_tools", "ammo" } },
    { "food", { "cook", "find_food", "eat", "give_food", "water", "forage", "fish" } },
    { "health", { "how", "heal_me", "heal_self", "find_medical", "wash", "sleep" } },
    { "car", { "find_car", "get_in", "get_out", "siphon", "pump", "refuel", "find_can", "where_gas" } },
    { "past", { "who", "before", "dad", "trapped", "vet", "softball", "miss", "afraid" } },
    { "wish", { "want", "help_wish", "how_going", "next" } },
}
-- Estos hablan de la historia de Amy; con otro personaje no van.
local HERS = { dad = true, trapped = true, vet = true, softball = true }

local function isAmy() return LLMNPC_Packs ~= nil and LLMNPC_Packs.id() == "amy" end

local function add(context, num, id, name)
    local text = getText("UI_LXNN_q_" .. id, name)
    context:addOption(text, num, LXNN.say, text)
end

local function submenu(context, text)
    local option, sub = context:addOption(text), ISContextMenu:getNew(context)
    context:addSubMenu(option, sub)
    return sub
end

-- Los temas, cada uno con sus mensajes, en ese menu.
function LXNN.fillQuick(context, num)
    for _, topic in ipairs(TOPICS) do
        local id, lines = topic[1], topic[2]
        if topic.others then
            for _, p in ipairs(LXNN.people()) do
                if p:getPlayerNum() ~= num then
                    local name = LXNN.nameOf(p)
                    local sub = submenu(context, getText("UI_LXNN_t_" .. id, name))
                    for _, line in ipairs(lines) do add(sub, num, "other_" .. line, name) end
                end
            end
        else
            local sub = submenu(context, getText("UI_LXNN_t_" .. id))
            local wish = id == "wish" and LXNN.wishName and LXNN.wishName()
            if wish then sub:addOption(getText("UI_LXNN_wish_now", wish)).notAvailable = true end
            for _, line in ipairs(lines) do
                if not HERS[line] or isAmy() then add(sub, num, line) end
            end
        end
    end
end

local function ready(num)
    local p = getSpecificPlayer(num)
    return p ~= nil and not p:isDead() and LLMNPC_Story ~= nil and LLMNPC_Story.recruited() and LLMNPC_Link.npc() ~= nil
end

-- Abre los temas: en el centro de su mitad para quien juega con mando, junto al mouse para el teclado.
function LXNN.openQuick(num, x, y)
    if not ready(num) then return nil end
    local left, top, w, h = LXNN.viewport(num)
    local context = LXNN.as(num, LXNN.menuAt, x or left + w / 2, y or top + h / 2)
    if not context then return nil end
    LXNN.fillQuick(context, num)
    if LXNN.hasPad(num) and not x then
        context:setX(left + (w - context:getWidth()) / 2)
        context:setY(top + (h - context:getHeight()) / 2)
        context.mouseOver = 1
        setJoypadFocus(num, context)
    end
    return context
end

LLMNPC_ChatMenu.add("lxnn_quick", function(context, player)
    if not LLMNPC_Story.recruited() then return end
    LXNN.fillQuick(submenu(context, getText("UI_LXNN_quick")), player:getPlayerNum())
end, 5)

Events.OnKeyPressed.Add(function(key)
    if key ~= 0 and key == LXNN.quickKey and not isGamePaused() then LXNN.openQuick(0, getMouseX(), getMouseY()) end
end)
