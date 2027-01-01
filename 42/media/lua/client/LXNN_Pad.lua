--[[
    LX_NextGenNPCSplit - Amy con mando y en pantalla dividida.

    Con mando no hay chat ni clic derecho: todo sale de su rueda (LXNN_Wheel).
    Aca tambien estan las ayudas que usan los parches de ventanas para quedar en la mitad de cada jugador.
]]
require "LXNN_Core"
require "ISUI/ISPanelJoypad"
require "ISUI/ISTextEntryBox"
require "LLMNPC_Bridge"
require "LLMNPC_Notice"
require "LLMNPC_Marker"
require "LXNN_Screen"

local T = LLMNPC_T

local function her() return LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc() end
local function herName() return LLMNPC_Link.name() end

function LXNN.say(num, text) LXNN.as(num, LLMNPC_Link.send, text) end

local function note(num, text)
    local p = getSpecificPlayer(num)
    if p then p:setHaloNote(text, 220, 220, 220, 250) end
end

-- =====================================================================
-- En la mitad de quien
-- =====================================================================

-- Quienes la tienen al alcance de la mano: cambia cuando alguien se acerca o se va.
function LXNN.reachMark(inReach)
    local mark = ""
    for _, p in ipairs(LXNN.people()) do
        local num = p:getPlayerNum()
        if LXNN.as(num, inReach) then mark = mark .. num end
    end
    return mark
end

-- Una escena es con quien esta al lado de ella; mientras dura el acercamiento no cambia de mitad.
local sceneNum = 0
function LXNN.sceneNum()
    local M, npc = LLMNPC_Moments, her()
    if not (M and (M.zoomWas or M.pulling)) then
        local p = npc and LXNN.nearest(npc) or LXNN.player()
        if p and not LXNN.sees(p:getPlayerNum()) then p = LXNN.principal() end
        sceneNum = p and p:getPlayerNum() or 0
    end
    return sceneNum
end

-- Un aviso por jugador.
local show, close, others, building = LLMNPC_Notice.show, LLMNPC_Notice.close, {}, false
function LLMNPC_Notice.close()
    if building then return end
    for _, n in ipairs(others) do n:removeFromUIManager() end
    others = {}
    close()
end
function LLMNPC_Notice.show(title, lines)
    LLMNPC_Notice.close()
    building = true
    local first = nil
    for _, p in ipairs(LXNN.people()) do
        LXNN.noticeFor = p:getPlayerNum()
        local ok, n = false, nil
        if LXNN.sees(LXNN.noticeFor) then ok, n = pcall(show, title, lines) end
        if ok and n then
            if first then others[#others + 1] = n else first = n end
        end
    end
    building, LXNN.noticeFor, LLMNPC_Notice.instance = false, nil, first
    return first
end

-- Una marca por jugador.
local markers = {}
function LLMNPC_Marker.set(who, on)
    for _, m in ipairs(markers) do m:removeFromUIManager() end
    markers = {}
    if not (on and who) then return end
    for _, p in ipairs(LXNN.people()) do
        local m = LXNN.sees(p:getPlayerNum()) and LLMNPC_Marker:new()
        if m then
            m.lxNum, m.who = p:getPlayerNum(), who
            m:initialise()
            m:addToUIManager()
            m:setAlwaysOnTop(true)
            markers[#markers + 1] = m
        end
    end
end

function LXNN.talkKeys()
    local p = LXNN.principal()
    if p and LXNN.hasPad(p:getPlayerNum()) then return { getText("UI_LXNN_wheel") } end
    local key = LXNN.wheelKeyName and LXNN.wheelKeyName()
    return key and { key } or nil
end

function LXNN.statusHint() return getText("UI_LXNN_notice_more") end

-- =====================================================================
-- La ventana de dialogo (LLMNPC_Choice)
-- =====================================================================

function LXNN.choicePlayer()
    local npc = her()
    local p = npc and LXNN.nearest(npc) or LXNN.player()
    return p and p:getPlayerNum() or 0
end

local function writeWithPad(num, entry)
    local joypadData = JoypadState.players[num + 1]
    if joypadData then entry:onJoypadDown(Joypad.AButton, joypadData) end
end

function LXNN.choicePad(panel, Choice)
    local num = panel.lxNum
    if not LXNN.hasPad(num) then return end

    local function selected(self)
        if self.lxFor ~= self.options then self.lxFor, self.lxSel = self.options, 1 end
        return self.lxSel
    end
    panel.lxSelected = selected

    local function step(self, by)
        if not self.options then return end
        self.lxSel = (selected(self) - 1 + by) % #self.options + 1
    end
    panel.onJoypadDirUp = function(self) step(self, -1) end
    panel.onJoypadDirDown = function(self) step(self, 1) end

    panel.onJoypadDown = function(self, button)
        if button == Joypad.YButton and self.entry and self:lineDone() then return writeWithPad(num, self.entry) end
        if button ~= Joypad.AButton then return end
        if not self:lineDone() then
            self.lineAt = getTimestampMs() - 600000 -- muestra el resto de la linea de una
        elseif self.options then
            local option = self.options[selected(self)]
            Choice.close()
            if option and option.pick then LXNN.as(num, option.pick) end
        elseif self.entry then
            self:sendName()
        elseif self.onContinue then
            local go = self.onContinue
            self.onContinue = nil
            LXNN.as(num, go)
        end
    end

    panel.render = function(self)
        ISPanel.render(self)
        if self.entry and self:lineDone() then
            self:drawText(getText("UI_LXNN_write_other"), self.okX + self.okW + 14, self.fieldY + 10, 0.7, 0.68, 0.64, 1, UIFont.Small)
        end
    end
    setJoypadFocus(num, panel)
end

function LXNN.choiceOver(panel, option, mouse)
    if not panel.lxSelected then return mouse end
    return panel.options[panel:lxSelected()] == option
end

-- Con mando el nombre ya viene puesto: el del personaje.
function LXNN.choiceName(panel, entry)
    if not panel.lxSelected then return end
    local p = getSpecificPlayer(panel.lxNum)
    local desc = p and p:getDescriptor()
    entry:setText(desc and desc:getForename() or "")
end

function LXNN.goOnHint(panel) return panel.lxSelected and getText("UI_LXNN_go_on") or nil end

function LXNN.tellHint(panel, label) return panel.lxSelected and "A: " .. label or label end

function LXNN.choiceClosed(panel)
    if panel.lxSelected and isJoypadFocusOnElementOrDescendant(panel.lxNum, panel) then setJoypadFocus(panel.lxNum, nil) end
end

-- =====================================================================
-- Hablarle: el teclado en pantalla del juego, en la mitad de ese jugador
-- =====================================================================

local Box = ISPanelJoypad:derive("LXNN_TalkBox")
local PAD = 10

function Box:createChildren()
    local font = getTextManager():getFontHeight(UIFont.Small)
    self.entry = ISTextEntryBox:new("", PAD, PAD + font + 6, self.width - PAD * 2, font + 8)
    self.entry:initialise()
    self.entry:instantiate()
    self:addChild(self.entry)
end

function Box:prerender()
    ISPanelJoypad.prerender(self)
    self:drawText(self.title, PAD, PAD, 0.95, 0.76, 0.55, 1, UIFont.Small)
end

LXNN.Talk = {}
local Talk = LXNN.Talk

local OVERRIDES = { "accept", "hide", "setX", "setY" }

-- El teclado del juego es mas ancho que media pantalla de 1280: se le angostan las teclas mientras se usa.
local function squeeze(osk, width)
    local k, was = width / osk.width, {}
    if k >= 1 then return was end
    local function narrow(element)
        local x, w = element:getX(), element:getWidth()
        was[#was + 1] = { element, x, w }
        element:setX(math.floor(x * k))
        element:setWidth(math.floor(w * k))
    end
    for _, key in pairs(osk.keyPanel:getChildren()) do narrow(key) end
    narrow(osk.keyPanel)
    narrow(osk.entry)
    narrow(osk)
    return was
end

local function finish(box, osk)
    for _, name in ipairs(OVERRIDES) do osk[name] = nil end
    for _, was in ipairs(box.keys) do
        was[1]:setX(was[2])
        was[1]:setWidth(was[3])
    end
    local text = box.send and box.entry:getText() or ""
    box.entry:unfocus()
    box:setVisible(false)
    box:removeFromUIManager()
    Talk.box = nil
    setJoypadFocus(box.num, box.ask.back)
    if string.gsub(text, "%s", "") == "" then return end
    if box.ask.done then return box.ask.done(text) end
    if box.ask.cue then LXNN.point.set(box.ask.cue) end
    LXNN.say(box.num, text)
end

-- ask, opcional: cue y about (de que habla, ver LXNN.front), o title, done(texto) y back (a que ventana vuelve el mando).
function Talk.open(num, ask)
    ask = ask or {}
    local joypadData = JoypadState.players[num + 1]
    if not joypadData then return end
    if Talk.box or OnScreenKeyboard.IsVisible() then return note(num, getText("UI_LXNN_keyboard_busy")) end
    local left, top, w, h = LXNN.viewport(num)
    local font = getTextManager():getFontHeight(UIFont.Small)
    local width = math.min(560, w - 40)
    local box = Box:new(left + (w - width) / 2, top + 50, width, font * 2 + PAD * 2 + 16)
    box.num, box.ask = num, ask
    box.title = ask.title or ask.about and getText("UI_LXNN_talk_about", herName(), ask.about) or getText("UI_LXNN_talk_to", herName())
    box.backgroundColor = { r = 0.12, g = 0.12, b = 0.11, a = 0.95 }
    box:initialise()
    box:instantiate()
    box:addToUIManager()
    Talk.box = box

    local osk = OnScreenKeyboard.Show(num, box.entry, joypadData)
    box.keys = squeeze(osk, w - 8)
    osk.accept = function(o)
        box.send = true
        ISOnScreenKeyboard.accept(o)
    end
    osk.hide = function(o)
        ISOnScreenKeyboard.hide(o)
        finish(box, o)
    end
    -- El juego lo centra en la pantalla entera
    local full = getCore():getScreenHeight()
    osk.setX = function(o) ISUIElement.setX(o, math.max(0, math.min(getCore():getScreenWidth() - o.width, left + (w - o.width) / 2))) end
    osk.setY = function(o, y) ISUIElement.setY(o, y - full + top + h) end
    osk.prevFocus = box
    joypadData.focus = osk
end

-- =====================================================================
-- "Esto": lo que el personaje tiene enfrente, en vez del mouse
-- =====================================================================

-- { cue, label, box, floor }, o nil.
function LXNN.front(player)
    if not LXNN.point then return nil end
    local fx, fy = player:getForwardDirectionX(), player:getForwardDirectionY()
    for _, far in ipairs({ 1, 0, 2 }) do
        local square = getCell():getGridSquare(math.floor(player:getX() + fx * far), math.floor(player:getY() + fy * far), math.floor(player:getZ()))
        if square then
            local objects, label, box = {}, nil, false
            for _, object in ipairs(LXNN.point.things(square)) do
                local ok, name = pcall(LXNN.point.name, object)
                if ok and name and name ~= "" then
                    objects[#objects + 1] = object
                    label = label or name
                    if object:getContainer() then box = true end
                end
            end
            if square:getVehicleContainer() then label = label or getText("UI_LXNN_vehicle") end
            if label then
                local floor = square:getWorldObjects()
                return { cue = LXNN.point.at(square, objects), label = label, box = box, floor = floor ~= nil and floor:size() > 0 }
            end
        end
    end
    return nil
end

-- =====================================================================
-- El menu entero (la rueda esta en LXNN_Wheel)
-- =====================================================================

function LXNN.centerMenu(num, context)
    local left, top, w, h = LXNN.viewport(num)
    context:setX(left + (w - context:getWidth()) / 2)
    context:setY(top + (h - context:getHeight()) / 2)
    if not LXNN.hasPad(num) then return end
    context.mouseOver = 1
    setJoypadFocus(num, context)
end

function LXNN.moreMenu(num)
    local left, top, w, h = LXNN.viewport(num)
    local context = ISContextMenu.get(num, left + w / 2, top + h / 2)
    LXNN.asMenu(num, LLMNPC_ChatMenu.fillInto, context, getSpecificPlayer(num))
    if context:isEmpty() then
        context:setVisible(false)
        return note(num, T("Nothing to do here right now"))
    end
    LXNN.centerMenu(num, context)
end

-- =====================================================================
-- Al empezar
-- =====================================================================

Events.OnGameStart.Add(function()
    LXNN.playing = true
    if LXAmy then LXAmy.reset() else LXNN.log("falta la parte Java: Amy trata solo con el jugador 1") end
    LXNN.measuring = LXAmy ~= nil and LXAmy.measuring()
    -- Lo que un jugador le pone o le saca corre como suyo (regalos, comentarios, quien fue).
    if ISInventoryTransferAction and not ISInventoryTransferAction.lxnnWho then
        ISInventoryTransferAction.lxnnWho = true
        for _, name in ipairs({ "isValid", "transferItem" }) do
            local original = ISInventoryTransferAction[name]
            ISInventoryTransferAction[name] = function(self, ...)
                local num = LXNN.otherNum(self.character)
                if not num then return original(self, ...) end
                return LXNN.as(num, original, self, ...)
            end
        end
    end
end)
