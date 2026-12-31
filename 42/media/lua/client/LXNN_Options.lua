--[[
    LX_NextGenNPCSplit - opciones. Menu principal -> Opciones -> MODS -> "LX NextGen NPC".

    Los valores llegan al jar (LXAmy) antes de que arranque el cerebro de Amy: el modo liviano decide si se carga el
    modelo de significado, y eso pasa una sola vez por partida.
]]
require "LXNN_Core"
require "LXNN_Join"
require "LXNN_Chat"
require "LXNN_Quick"
require "LXNN_Wishes"

local light, guests, kept, joins, chat, wishes, quick = nil, nil, nil, nil, nil, nil, nil

-- El juego lee lo guardado recien al abrir la pantalla de opciones: aca se lee tambien.
function LXNN.applyOptions()
    if PZAPI and PZAPI.ModOptions then pcall(function() PZAPI.ModOptions:load() end) end
    local isLight = light ~= nil and light:getValue() == true
    local filter = guests == nil or guests:getValue() ~= false
    local keep = kept and kept:getValue() or ""
    if type(keep) ~= "string" or keep == "nil" then keep = "" end -- una caja vacia se guarda como "nil"
    LXNN.light = isLight
    LXNN.chatMode = chat and chat:getValue() or 1
    LXNN.wishesOn = wishes == nil or wishes:getValue() ~= false
    LXNN.quickKey = quick and quick:getValue() or 0
    LXNN.joins = joins == nil or joins:getValue() ~= false
    if LXAmy then
        LXAmy.light(isLight)
        LXAmy.guests(filter, keep)
    end
    if LXNN.changed("opciones", tostring(isLight) .. "|" .. tostring(filter) .. "|" .. keep) then
        LXNN.log("modo liviano " .. (isLight and "si" or "no") .. "; los otros mods " .. (filter and "no corren" or "corren")
            .. " para ella en cada cuadro" .. (keep ~= "" and (", salvo " .. keep) or ""))
    end
end

if PZAPI and PZAPI.ModOptions then
    local opts = PZAPI.ModOptions:create("LXNextGenNPCSplit", getText("UI_LXNN_options"))
    opts:addDescription(getText("UI_LXNN_options_desc"))
    opts:addSeparator()
    joins = opts:addTickBox("JOINS", getText("UI_LXNN_joins"), true, getText("UI_LXNN_joins_tip"))
    wishes = opts:addTickBox("WISHES", getText("UI_LXNN_wishes"), true, getText("UI_LXNN_wishes_tip"))
    quick = opts:addKeyBind("QUICK", getText("UI_LXNN_quick_key"), Keyboard.KEY_COMMA, getText("UI_LXNN_quick_key_tip"))
    chat = opts:addComboBox("CHAT", getText("UI_LXNN_chat"), getText("UI_LXNN_chat_tip"))
    chat:addItem("UI_LXNN_chat_split", true)
    chat:addItem("UI_LXNN_chat_always", false)
    chat:addItem("UI_LXNN_chat_never", false)
    light = opts:addTickBox("LIGHT", getText("UI_LXNN_light"), false, getText("UI_LXNN_light_tip"))
    guests = opts:addTickBox("GUESTS", getText("UI_LXNN_guests"), true, getText("UI_LXNN_guests_tip"))
    kept = opts:addTextEntry("KEEP", getText("UI_LXNN_keep"), "", getText("UI_LXNN_keep_tip"))
    opts.apply = function() LXNN.applyOptions() end
end
