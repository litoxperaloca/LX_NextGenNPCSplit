--[[
    LX_NextGenNPCSplit - la rueda de Amy.

    Todo lo de ella en un solo lugar, para teclado y para mando, cada jugador la suya. Con teclado se abre con una tecla
    (coma; se cambia en las opciones); con mando, desde su nombre en la rueda de gestos (cruceta abajo). Otro archivo puede
    sumar cosas: LXNN.Wheel.add("ordenes", function(num, out) out[#out + 1] = { texto, icono, funcion, ... } end).
    Los iconos estan en media/ui/LXNN.
]]
require "LXNN_Core"
require "LXNN_Pad"
require "LXNN_Quick"
require "LXNN_Fall"
require "LXNN_Arms"
require "LXNN_Screen"
require "LXNN_Lead"
require "LXNN_Mind"
require "LXNN_Return"
require "ISUI/ISEmoteRadialMenu"

LXNN.Wheel = {}
local Wheel = LXNN.Wheel
local T = LLMNPC_T
local pages, extra, icons = {}, {}, {}

local function text(key, ...) return getText("UI_LXNN_" .. key, ...) end

function Wheel.icon(name)
    if not name then return nil end
    if not icons[name] then icons[name] = getTexture("media/ui/LXNN/" .. name .. ".png") end
    return icons[name]
end

function Wheel.add(page, fill)
    extra[page] = extra[page] or {}
    table.insert(extra[page], fill)
end

local function her() return LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc() or nil end
local function joined() return LLMNPC_Story.recruited() end
local function alone() return #LXNN.people() == 1 end

-- Amy esta en el mundo y ya la conocen, o los espera en un lugar que todavia no esta cargado.
function LXNN.known()
    if LLMNPC_Story == nil or not LLMNPC_Story.met() then return false end
    local npc = her()
    if npc then return not npc:isDead() end
    return LXNN.whereAmy() ~= nil
end

-- =====================================================================
-- Paginas: cada renglon es { texto, icono, funcion, argumentos... }
-- =====================================================================

local function say(num, key, ...)
    local line = text(key, ...)
    return LXNN.say, num, line
end

local function window(num, open) LXNN.as(num, open) end

function pages.root(num)
    local out, down = {}, LXNN.Fall.down()
    if not her() then return { { text("w_where"), "where", LXNN.showWhere, num } } end -- de lejos solo se la puede buscar
    if not joined() then
        if LLMNPC_Story.met() and LLMNPC_Story.phase() == "waiting" then
            out[1] = { T("Ask her to come with you"), "come", LXNN.as, num, LLMNPC_Story.askAgain }
        end
        out[#out + 1] = { text("w_where"), "where", LXNN.showWhere, num }
        if down then out[#out + 1] = { text("w_down", tostring(LXNN.Fall.health())), "down", Wheel.open, num, "health" } end
        return out
    end
    if down then
        out[1] = { text("w_down", tostring(LXNN.Fall.health())), "down", Wheel.open, num, "health" }
    else
        out[1] = { text("w_orders"), "orders", Wheel.open, num, "orders" }
        if LXNN.Lead.active() then
            out[2] = { text("w_lead_stop", LXNN.Lead.place()), "stop", LXNN.say, num, T("Follow me") }
        else
            out[2] = { text("w_guide"), "guide", Wheel.open, num, "guide" }
        end
    end
    out[#out + 1] = { text("w_where"), "where", LXNN.showWhere, num }
    out[#out + 1] = { text("quick"), "message", LXNN.openQuick, num }
    out[#out + 1] = { text("talk"), "talk", Wheel.talk, num }
    if not down then
        out[#out + 1] = { text("w_mind"), "idea", Wheel.open, num, "mind" }
        out[#out + 1] = { text("w_health"), "health", Wheel.open, num, "health" }
        out[#out + 1] = { text("w_fight"), "fight", Wheel.open, num, "fight" }
    end
    out[#out + 1] = { text("w_windows"), "windows", Wheel.open, num, "windows" }
    out[#out + 1] = { text("more"), "more", LXNN.moreMenu, num }
    return out
end

function pages.orders(num)
    local out = {
        { text("q_come"), "come", say(num, "q_come") },
        { T("Follow me"), "follow", LXNN.say, num, T("Follow me") },
        { text("q_cover_me"), "cover", say(num, "q_cover_me") },
        { T("Wait here"), "wait", LXNN.say, num, T("Wait here") },
    }
    for _, p in ipairs(LXNN.people()) do
        if p:getPlayerNum() ~= num then
            local name = LXNN.nameOf(p)
            out[#out + 1] = { text("cover", name), "cover", LXNN.say, num, text("say_cover", name) }
        end
    end
    out[#out + 1] = { text("q_heal_me"), "bandage", say(num, "q_heal_me") }
    local front = LXNN.front(getSpecificPlayer(num))
    if front then out[#out + 1] = { text("this", front.label), "this", Wheel.open, num, "this" } end
    return out
end

pages["this"] = function(num)
    local front = LXNN.front(getSpecificPlayer(num))
    if not front then return {} end
    local function about(line)
        LXNN.point.set(front.cue)
        LXNN.say(num, line)
    end
    local out = { { T("Talk about this"), "talk", Wheel.talk, num, front } }
    if front.box then out[#out + 1] = { T("Search this"), "check", about, T("Search this") } end
    if front.floor then out[#out + 1] = { T("Pick this up"), "come", about, T("Pick this up") } end
    out[#out + 1] = { T("Wait there"), "wait", about, T("Go there and wait") }
    return out
end

function pages.guide(num)
    local out = {}
    for _, kind in ipairs(LXNN.Lead.PLACES) do
        if kind ~= "home" or (BrainLink.homeSpot() or "") ~= "" then out[#out + 1] = { text("p_" .. kind), kind, LXNN.Lead.ask, num, kind } end
    end
    return out
end

function pages.mind(num)
    local out = {
        { text("w_plan"), "plan", LXNN.Mind.plan, num },
        { text("w_look"), "eye", LXNN.Mind.look, num },
        { text("w_bags"), "equip", LXNN.Mind.bags, num },
    }
    if LXNN.Mind.steps() then out[#out + 1] = { text("w_steps"), "steps", LXNN.Mind.openSteps, num } end
    return out
end

function pages.health(num)
    local name, player = LLMNPC_Link.name(), getSpecificPlayer(num)
    if LXNN.Fall.down() then
        if LXNN.Carry.by() == num then return { { text("drop", name), "drop", LXNN.Carry.drop } } end
        return {
            { text("w_treat", tostring(#LXNN.Fall.wounds())), "bandage", LXNN.Fall.treat, num },
            { text("medicine", tostring(LXNN.Fall.health())), "medicine", LXNN.Fall.give, num },
            { text("carry", name), "carry", LXNN.Carry.start, num },
        }
    end
    return {
        { T("Treat %1", name), "check", LXNN.as, num, LLMNPC_Down.examine, player },
        { text("q_heal_self"), "heal_self", say(num, "q_heal_self") },
        { text("q_heal_me"), "bandage", say(num, "q_heal_me") },
        { text("q_sleep"), "rest", say(num, "q_sleep") },
        { text("q_how"), "health", say(num, "q_how") },
    }
end

local function now(current, label) return current and "> " .. label or label end

local function setWeapon(kind)
    LXNN.choseWeapon()
    LLMNPC_Link.setWeapon(kind)
end

function pages.fight(num)
    local stance, weapon = LLMNPC_Options.current().fight, LLMNPC_Link.weapon()
    local out = {
        { now(stance == "passive", T("Passive")), "passive", LLMNPC_Link.setFight, "passive" },
        { now(stance == "default", T("Active")), "active", LLMNPC_Link.setFight, "default" },
        { now(stance == "aggressive", T("Aggressive")), "aggressive", LLMNPC_Link.setFight, "aggressive" },
        { now(weapon == "melee", T("Melee")), "melee", setWeapon, "melee" },
    }
    if LLMNPC_Link.hasGun() then out[#out + 1] = { now(weapon == "gun", T("Gun")), "gun", setWeapon, "gun" } end
    out[#out + 1] = { text("q_hold_fire"), "hold", say(num, "q_hold_fire") }
    out[#out + 1] = { text("q_attack"), "fight", say(num, "q_attack") }
    return out
end

-- El historial esta en la barra de chat, que es del jugador 1 con teclado.
local function history()
    local chat = LXNN.byKeyboard(LLMNPC_Chat.open, nil, true)
    if chat then chat:setView("history") end
end

local function radio() LXNN.byKeyboard(LLMNPC_Chat.openRadio) end

function pages.windows(num)
    local name = LLMNPC_Link.name()
    local out = { { T("%1's status", name), "status", window, num, LLMNPC_Panel.open } }
    if LLMNPC_View and alone() then out[#out + 1] = { text("w_camera", name), "camera", LLMNPC_View.toggle } end
    out[#out + 1] = { text("w_equip"), "equip", window, num, LLMNPC_Equip.open }
    out[#out + 1] = { T("%1's schedule", name), "schedule", window, num, LLMNPC_ScheduleUI.open }
    if not LXNN.hasPad(num) then
        out[#out + 1] = { T("Earlier with %1", name), "history", history }
        out[#out + 1] = { text("w_radio"), "radio", radio }
    end
    if LXNN.wishName and LXNN.wishName() then out[#out + 1] = { text("wish_now", LXNN.wishName()), "wish", say(num, "q_how_going") } end
    local talk = LLMNPC_Options.current().talk
    for _, t in ipairs({ { "quiet", "Quiet" }, { "normal", "Normal" }, { "chatty", "Chatty" } }) do
        out[#out + 1] = { now(talk == t[1], text("w_talks", T(t[2]))), "talk_" .. t[1], LLMNPC_Link.setTalk, t[1] }
    end
    return out
end

-- =====================================================================
-- Mostrarla
-- =====================================================================

local BACK = { orders = "root", guide = "root", mind = "root", health = "root", fight = "root", windows = "root", ["this"] = "orders" }

local function pick(slice, num)
    local ok, err = pcall(slice[3], slice[4], slice[5], slice[6], slice[7])
    if not ok then LXNN.log("la rueda, " .. tostring(slice[1]) .. ": " .. tostring(err)) end
end

function Wheel.slices(num, page)
    local out = LXNN.as(num, pages[page], num)
    for _, fill in ipairs(extra[page] or {}) do LXNN.as(num, fill, num, out) end
    return out
end

function Wheel.open(num, page)
    page = page or "root"
    local player, menu = getSpecificPlayer(num), getPlayerRadialMenu(num)
    if not player or player:isDead() or not menu or not LXNN.known() then return false end
    menu:clear()
    for _, slice in ipairs(Wheel.slices(num, page)) do menu:addSlice(slice[1], Wheel.icon(slice[2]), pick, slice, num) end
    if BACK[page] then menu:addSlice(getText("IGUI_Emote_Back"), ISEmoteRadialMenu.icons and ISEmoteRadialMenu.icons["back"], Wheel.open, num, BACK[page]) end
    menu:center()
    menu:addToUIManager()
    if LXNN.hasPad(num) then
        menu:setHideWhenButtonReleased(Joypad.DPadDown)
        setJoypadFocus(num, menu)
        player:setJoypadIgnoreAimUntilCentered(true)
    end
    return true
end

-- Hablarle: con teclado, la caja del chat; con mando, el teclado en pantalla. front: de que (ver LXNN.front).
function Wheel.talk(num, front)
    if LXNN.hasPad(num) then return LXNN.Talk.open(num, front and { cue = front.cue, about = front.label } or nil) end
    if front then LXNN.point.set(front.cue) end
    LXNN.byKeyboard(LLMNPC_Chat.open, nil)
end

Events.OnKeyPressed.Add(function(key)
    if key == 0 or key ~= LXNN.wheelKey or isGamePaused() or LXNN.hasPad(0) then return end
    local menu = getPlayerRadialMenu(0)
    if menu and menu:isReallyVisible() then return menu:undisplay() end
    Wheel.open(0)
end)

function LXNN.wheelKeyName()
    local caps = { COMMA = ",", PERIOD = ".", SLASH = "/", SEMICOLON = ";", APOSTROPHE = "'", LBRACKET = "[", RBRACKET = "]", GRAVE = "`" }
    local name = LXNN.wheelKey and LXNN.wheelKey > 0 and getKeyName(LXNN.wheelKey) or nil
    return name and (caps[string.upper(name)] or name) or nil
end

-- Su nombre en la rueda de gestos del juego.
local fillMenu = ISEmoteRadialMenu.fillMenu
function ISEmoteRadialMenu:fillMenu(submenu)
    fillMenu(self, submenu)
    if submenu or not LXNN.known() then return end
    local name = LLMNPC_Story.nameKnown() and LLMNPC_Link.name() or T("Survivor")
    getPlayerRadialMenu(self.playerNum):addSlice(name, LLMNPC_Chat.restingFace() or Wheel.icon("talk"), Wheel.open, self.playerNum)
end
