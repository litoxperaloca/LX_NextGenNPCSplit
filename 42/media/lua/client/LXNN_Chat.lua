--[[
    LX_NextGenNPCSplit - la barra de chat compacta.

    La del original mide 500 x 300 y queda fija aunque nadie hable: en pantalla partida tapa media mitad. Esta tiene tres
    estados: "quiet" no dibuja nada, "read" muestra solo lo que se acaba de decir y deja pasar el mouse, y "open" (al
    escribir, o con el mouse encima) suma su estado, el menu y la caja de texto. Lo demas (historial, ajustes, ordenes
    rapidas, radio) esta en el menu. Opciones -> MODS -> "LX NextGen NPC" elige cuando se usa.
]]
require "LXNN_Core"
require "LLMNPC_Chat"

local C, Parts = LLMNPC_Chat, LXNN.chatParts
if not C or not Parts then return end -- sin ese parche queda la barra del original

local T = LLMNPC_T
local TM = getTextManager()
local FS = TM:getFontHeight(UIFont.Small)
local PAD, GAP = 6, 4
local LINE, ICON, FACE, INPUT = FS + 1, FS + 3, FS + 5, FS + 9
local MOST_LINES = 6
local OPEN_MS, TAIL_MS, HOVER_MS, LINES_MS = 6000, 1000, 400, 300
local ZOOM = 0.85

-- =====================================================================
-- Cuando
-- =====================================================================

LXNN.chatMode = 1 -- 1: en pantalla partida; 2: siempre; 3: nunca

function LXNN.compactChat()
    if LXNN.chatMode ~= 1 then return LXNN.chatMode == 2 end
    return getPlayerScreenWidth(0) < getCore():getScreenWidth() or getPlayerScreenHeight(0) < getCore():getScreenHeight()
end

local function usable(self) return self.mode ~= "radio" or self.radioState == "ok" end

local function pointing()
    local L = LLMNPC_Link
    if L.aiming and L.aiming() then return true end
    local at = L.pointing and L.pointing()
    return at ~= nil and at ~= ""
end

local function voice() return VoiceInput and VoiceInput.status() or "idle" end

local function under(self)
    local x, y = self:getMouseX(), self:getMouseY()
    return x >= 0 and y >= 0 and x < self.width and y < self.height
end

local function stateOf(self, now)
    local writing = self.entry:isFocused()
    if self.lxWriting and not writing then self.lxHold = now + TAIL_MS end -- mando la linea, o apreto Escape
    self.lxWriting = writing
    if writing or self.entry:getText() ~= "" or self.dragging or voice() ~= "idle" or C.voiceNote() or pointing() then
        self.lxHold = math.max(self.lxHold or 0, now + TAIL_MS)
    end
    -- Pasar por encima peleando no la abre.
    if self.lxState ~= "quiet" and under(self) and not isMouseButtonDown(0) and not isMouseButtonDown(1) then
        self.lxOver = self.lxOver or now
        if now - self.lxOver >= HOVER_MS then self.lxHold = math.max(self.lxHold or 0, now + TAIL_MS) end
    else
        self.lxOver = nil
    end
    if now < (self.lxHold or 0) then return "open" end
    return #self.lxLines > 0 and "read" or "quiet"
end

-- =====================================================================
-- Medidas
-- =====================================================================

local function widthNow()
    local sw = LXNN.size(0)
    return math.floor(math.min(sw * 0.5, math.max(240, FS * 17)))
end

-- Lo que hay que resolver con la radio antes de poder hablar: renglones y botones.
local function radioCard(self)
    local r, state, room = self.radio or {}, self.radioState, self.lxW - PAD * 2 - 4
    if state == "off" then
        return C.wrapText(T("Your walkie-talkie is off."), UIFont.Small, room),
            { { text = T("Turn it on"), pick = function() LLMNPC_Link.turnOnRadio(); self.ticks = 0 end } }
    elseif state == "dead" then
        local lines = C.wrapText(r.battery and T("The battery is dead.") or T("There is no battery in it."), UIFont.Small, room)
        for _, line in ipairs(C.wrapText(T("Right-click the walkie-talkie to put a fresh one in."), UIFont.Small, room)) do lines[#lines + 1] = line end
        return lines, {}
    elseif state == "far" then
        return C.wrapText(T("No signal: she is out of range,") .. " " .. T("or her walkie-talkie is off."), UIFont.Small, room), {}
    end
    local channel = r.channel or 0
    local entry, strength = Parts.signal(r)
    if entry and entry.channel == channel then
        return { T("%1's channel", entry.name) }, { { text = T("Talk"), pick = function() self.forceTuner = false; self.ticks = 0; self:lxWake() end } }
    end
    local heard = strength > 0.75 and T("A voice, breaking up...") or (strength > 0.4 and T("Something faint under the static") or T("Only static"))
    return { C.fitText(heard .. " " .. string.rep("|", math.floor(strength * 10 + 0.5)), room) },
        { { icon = "back", pick = function() self:tuneTo(channel - 200) end }, { icon = "send", pick = function() self:tuneTo(channel + 200) end } }
end

local layout = C.layout
function C:layout()
    if not self.lxCompact then return layout(self) end
    if self.view == "settings" then self.view = "chat" end
    self.lxW = widthNow()
    local w, h = self.lxW, 1
    local state, lines = self.lxState or "open", #(self.lxLines or {})
    if self.view == "history" then
        local sw, sh = LXNN.size(0)
        w, h = math.min(self.historyW, math.floor(sw * 0.6)), math.min(self.historyH, math.floor(sh * 0.5))
    elseif state == "quiet" then
        w = 1
    elseif state == "read" then
        w, h = self.lxRead or w, GAP * 2 + lines * LINE
    elseif usable(self) then
        h = PAD + FACE + (lines > 0 and GAP + lines * LINE or 0) + GAP + INPUT + PAD
    else
        local text, buttons = radioCard(self)
        h = PAD + FACE + GAP + #text * LINE + (#buttons > 0 and GAP + INPUT or 0) + PAD
    end
    self.panelX, self.panelY, self.panelH = 0, 0, h
    self:setWidth(w)
    self:setHeight(h)
    self:place()
    self.entry:setVisible(self.view == "chat" and state == "open" and usable(self))
    self.entry:setX(PAD + 8)
    self.entry:setY(h - PAD - INPUT + math.floor((INPUT - self.entry:getHeight()) / 2))
    -- Mientras solo se lee, los clics son para el juego.
    self.javaObject:setConsumeMouseEvents(self.view == "history" or state == "open")
end

-- =====================================================================
-- La ventana
-- =====================================================================

local new = C.new
function C:new()
    local o = new(self)
    o.lxCompact = LXNN.compactChat()
    o.lxLines, o.lxState = {}, "quiet"
    return o
end

local createChildren = C.createChildren
function C:createChildren()
    if not self.lxCompact then return createChildren(self) end
    self.lxW = widthNow()
    self.entry = ISTextEntryBox:new("", 0, 0, self.lxW - PAD * 2 - 14, FS + 6)
    self.entry:initialise()
    self.entry:instantiate()
    self.entry.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    self.entry.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    self.entry.onCommandEntered = function() C.instance:send() end
    self.entry.onOtherKey = function(_, key) if key == Keyboard.KEY_ESCAPE then C.instance.entry:unfocus() end end
    self:addChild(self.entry)
    self:layout()
end

local function readLines(self, now)
    local L = LLMNPC_Link
    local speaking = L.speaking and L.speaking() or ""
    local mark = LXNN.historyMark(L.history()) .. ":" .. #speaking .. ":" .. self.lxW .. ":" .. math.floor(now / LINES_MS)
    if mark == self.lxMark then return end
    self.lxMark = mark
    self.lxLines = self:recentLines(self:colors(), self.lxW - PAD * 2 - 4, MOST_LINES)
    local most = 0
    for _, line in ipairs(self.lxLines) do most = math.max(most, TM:MeasureStringX(UIFont.Small, line.text)) end
    self.lxRead = math.min(self.lxW, most + PAD * 2 + 6)
end

local update = C.update
function C:update()
    update(self)
    if not self.lxCompact or self.view ~= "chat" then return end
    local now = getTimestampMs()
    readLines(self, now)
    local state = stateOf(self, now)
    local key = state .. ":" .. #self.lxLines .. ":" .. tostring(self.mode) .. ":" .. tostring(self.radioState) .. ":" .. (state == "read" and self.lxRead or 0)
    if key ~= self.lxKey then
        self.lxKey, self.lxState = key, state
        self:layout()
    end
end

-- La abre del todo, con el cursor en la caja si se le puede hablar.
function C:lxWake()
    if self.view ~= "chat" then self.view = "chat" end
    self.lxHold, self.lxState, self.lxKey = getTimestampMs() + OPEN_MS, "open", nil
    self:layout()
    if self.entry:isVisible() then self.entry:focus() end
end

local open = C.open
function C.open(at, quiet)
    local window = C.instance
    if window and (window.lxCompact == true) ~= LXNN.compactChat() then window:close() end -- entro o salio el otro jugador
    window = open(at, quiet)
    if window and window.lxCompact and not quiet then window:lxWake() end
    return window
end

local toggle = C.toggle
function C.toggle()
    local w = C.instance
    if w and w.lxCompact and w:isVisible() and w.view == "chat" and not w.entry:isFocused() and (usable(w) or w.lxState ~= "open") then
        return w:lxWake()
    end
    return toggle()
end

-- Mientras solo se lee, los clics son para el juego: para que pasen hay que contestar false, ademas de lo que hace layout.
local function letsThrough(self)
    return self.lxCompact and self.view == "chat" and self.lxState ~= "open" and not self.dragging and not self.pressed
end

-- Un clic sin arrastrar es para escribir.
local onMouseDown, onMouseUp = C.onMouseDown, C.onMouseUp
function C:onMouseDown(x, y)
    if letsThrough(self) then return false end
    self.lxFromX, self.lxFromY = getMouseX(), getMouseY()
    return onMouseDown(self, x, y)
end
function C:onMouseUp(x, y)
    if letsThrough(self) then return false end
    local click = self.lxCompact and self.dragging and self.view == "chat" and self.lxFromX == getMouseX() and self.lxFromY == getMouseY()
    local done = onMouseUp(self, x, y)
    if click then self:lxWake() end
    return done
end

-- =====================================================================
-- El menu
-- =====================================================================

local SETTINGS = {
    { "How much she talks", { { "quiet", "Quiet" }, { "normal", "Normal" }, { "chatty", "Chatty" } },
        function() return LLMNPC_Options.current().talk end, function(name) LLMNPC_Link.setTalk(name) end },
    { "How she fights", { { "passive", "Passive" }, { "default", "Active" }, { "aggressive", "Aggressive" } },
        function() return LLMNPC_Options.current().fight end, function(name) LLMNPC_Link.setFight(name) end },
    { "What she fights with", { { "melee", "Melee" }, { "gun", "Gun" } },
        function() return LLMNPC_Link.weapon() end, function(name) LLMNPC_Link.setWeapon(name) end },
}

function C:lxMenu(x, y)
    local context, player = LXNN.menuAt(x, y), LLMNPC_Base.player()
    if not context or not player then return end
    local joined = LLMNPC_Story.recruited()
    for _, quick in ipairs(joined and usable(self) and LLMNPC_ChatQuick or {}) do
        local line = T(type(quick) == "table" and (quick[2] or quick[1]) or quick)
        context:addOption(line, self, self.sendQuick, line)
    end
    LLMNPC_ChatMenu.fillInto(context, player)
    context:addOption(T("Earlier with %1", Parts.name()), self, self.setView, "history")
    for _, s in ipairs(joined and SETTINGS or {}) do
        local option, sub = context:addOption(T(s[1])), ISContextMenu:getNew(context)
        context:addSubMenu(option, sub)
        local ok, now = pcall(s[3])
        for _, choice in ipairs(s[2]) do sub:setOptionChecked(sub:addOption(T(choice[2]), choice[1], s[4]), ok and now == choice[1]) end
    end
    if self.mode == "radio" and self:canTune() then
        context:addOption(getText("UI_LXNN_tune"), self, function() self.forceTuner, self.ticks = true, 0 end)
    end
    return context
end

-- =====================================================================
-- Dibujo
-- =====================================================================

local function drawLines(self, c, y)
    for _, line in ipairs(self.lxLines) do
        local x, a, text = PAD + 2, line.alpha or 1, line.text
        if line.who then
            self:text(line.who, x, y, line.color, nil, a)
            x, text = x + TM:MeasureStringX(UIFont.Small, line.who) + 5, string.sub(text, #line.who + 2)
        end
        self:text(text, x, y, c.text, nil, a)
        y = y + LINE
    end
    return y
end

local function button(self, x, y, w, item, c)
    local over = self:mouseIn(x, y, w, INPUT)
    self:box("pill", x, y, w, INPUT, over and c.buttonOn or c.button)
    self:box("pill_line", x, y, w, INPUT, c.accent)
    if item.icon then self:icon(item.icon, x + w / 2, y + INPUT / 2, FS - 3, c.text)
    else self:drawTextCentre(item.text, x + w / 2, y + (INPUT - FS) / 2, c.text[1], c.text[2], c.text[3], 1, UIFont.Small) end
    self:hit(x, y, w, INPUT, item.pick)
end

local function drawHeader(self, c)
    local w, y = self.width, PAD
    self:disc(PAD, y, FACE, c.border)
    if not self:drawFace(PAD + 1, y + 1, FACE - 2) then self:text(string.sub(Parts.name(), 1, 1), PAD + FACE / 2 - 4, y + 2, c.her) end
    local closeX = w - PAD - ICON
    local menuX = closeX - GAP - ICON
    local x, ty = PAD + FACE + PAD, y + (FACE - FS) / 2
    if pointing() then
        self:text(C.fitText(T("Pointing mode on") .. "  x", menuX - PAD - x), x, ty, c.you)
        self:hit(x, y, menuX - PAD - x, FACE, function() LLMNPC_Link.clearPointing() end)
    else
        local name = Parts.name()
        if self.mode == "radio" and self.radio then name = name .. " " .. string.format("%.1f", (self.radio.channel or 0) / 1000) end
        self:text(name, x, ty, c.her)
        x = x + TM:MeasureStringX(UIFont.Small, name) + 7
        local status, muted = C.fitText(Parts.status(self), (menuX - PAD - x) / ZOOM), self.mode == "none" and c.accent or c.muted
        self:drawTextZoomed(status, x, ty + FS * (1 - ZOOM) * 0.6, ZOOM, muted[1], muted[2], muted[3], 1, UIFont.Small)
    end
    self:iconButton(menuX, y + 1, ICON, "menu", false, c, function() self:lxMenu(self:getAbsoluteX() + menuX, self:getAbsoluteY() + y + ICON + 3) end)
    self:iconButton(closeX, y + 1, ICON, "close", false, c, function() self:close() end)
    return y + FACE + GAP
end

local function drawInput(self, c)
    local x, w, y = PAD, self.width - PAD * 2, self.height - PAD - INPUT
    self:box("round8", x, y, w, INPUT, c.input)
    local state, note = voice(), C.voiceNote()
    if state == "listening" then
        local halo = FS + (VoiceInput.level() or 0) * 10
        self:disc(x + w - INPUT / 2 - halo / 2, y + INPUT / 2 - halo / 2, halo, c.accent, 0.35)
        self:icon("mic", x + w - INPUT / 2, y + INPUT / 2, FS - 3, c.accent)
    end
    if self.entry:getText() ~= "" or self.entry:isFocused() and state == "idle" then return end
    local hint = state == "listening" and T("Listening... let go to send") or state == "working" and T("Writing down what you said...") or note
        or (self.mode == "radio" and T("Say over the radio") or T("Say something to %1", Parts.name()))
    self:text(C.fitText(hint, w - 16 - INPUT), x + 8, y + (INPUT - FS) / 2, state ~= "idle" and c.accent or c.muted)
end

local drawBar = C.drawBar
function C:drawBar(c)
    if not self.lxCompact then return drawBar(self, c) end
    local w, h, state = self.width, self.height, self.lxState
    if state == "quiet" then return end
    if state == "read" then
        local most = 0
        for _, line in ipairs(self.lxLines) do most = math.max(most, line.alpha or 1) end
        self:box("round8", 0, 0, w, h, c.panel, 0.6 * most)
        drawLines(self, c, GAP)
        return
    end
    self:box("round12", 0, 0, w, h, c.panel, 0.9)
    self:box("round12_line", 0, 0, w, h, c.border)
    local y = drawHeader(self, c)
    if usable(self) then
        drawLines(self, c, y)
        drawInput(self, c)
        return
    end
    local text, buttons = radioCard(self)
    for _, line in ipairs(text) do self:text(line, PAD + 2, y, c.text); y = y + LINE end
    local each = math.min(math.floor((w - PAD * 2 - GAP) / 2), FS * 8)
    for i, item in ipairs(buttons) do button(self, PAD + (i - 1) * (each + GAP), h - PAD - INPUT, each, item, c) end
end

-- =====================================================================
-- El aviso de mensajes sin leer, con el chat cerrado: su cara y cuantos hay
-- =====================================================================

local Pill = LLMNPC_ChatPill
local pillDraw, pillRefresh = Pill.prerender, Pill.refresh
function Pill:prerender()
    if not self.lxCompact then return pillDraw(self) end
    local c, size = C.NEAR, self.height
    C.disc(self, 0, 0, size, c.panel, c.panelA)
    C.disc(self, 0, 0, size, c.accent, 1, "circle_line")
    local still = C.restingFace()
    if still then self:drawTextureScaled(still, 2, 2, size - 4, size - 4, 1, 1, 1, 1) end
    self:drawText(tostring(self.count), size + 4, (size - FS) / 2, c.accent[1], c.accent[2], c.accent[3], 1, UIFont.Small)
end
function Pill.refresh()
    local before = Pill.instance
    pillRefresh()
    local pill = Pill.instance
    if not pill or pill == before then return end
    pill.lxCompact = LXNN.compactChat()
    if not pill.lxCompact then return end
    local bottom = pill:getY() + pill.height
    pill:setWidth(FACE * 2 + FS)
    pill:setHeight(FACE + PAD)
    pill:setY(bottom - pill.height)
end
