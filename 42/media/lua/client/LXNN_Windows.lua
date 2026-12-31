--[[
    LX_NextGenNPCSplit - las ventanas de Amy (estado, equipo, agenda), el hogar y la construccion con mando.

    El original dibuja sus ventanas a mano y en cada cuadro arma la lista de botones (panel.hits) para el mouse.
    Con mando se elige uno de esa lista: la cruceta salta al mas cercano, A lo aprieta y B cierra. El panel cree
    que el mouse esta encima del elegido, asi que lo resalta igual que siempre.
]]
require "LXNN_Core"
require "LXNN_Pad"
require "LLMNPC_Panel"
require "LLMNPC_Equip"
require "LLMNPC_ScheduleUI"
require "LLMNPC_Home"
require "LLMNPC_Build"

local T = LLMNPC_T

local function focusOn(num, element)
    if LXNN.hasPad(num) then setJoypadFocus(num, element) end
end

-- =====================================================================
-- Moverse por los botones
-- =====================================================================

-- Cuanto le falta a v para entrar en [from, from + size].
local function gap(v, from, size)
    if v < from then return from - v end
    if v > from + size then return v - from - size end
    return 0
end

-- El boton donde esta el mando: el que tiene el punto adentro, o el mas cercano si la lista cambio.
local function selected(panel)
    local best, least = nil, nil
    for _, h in ipairs(panel.hits) do
        local far = gap(panel.lxX, h.x, h.w) + gap(panel.lxY, h.y, h.h)
        if not least or far <= least then best, least = h, far end
    end
    return best
end

local function inside(v, from, size) return math.max(from + 1, math.min(from + size - 1, v)) end

local function place(panel, h) panel.lxX, panel.lxY = inside(panel.lxX, h.x, h.w), inside(panel.lxY, h.y, h.h) end

local function move(panel, dx, dy)
    local from = selected(panel)
    if not from then return end
    place(panel, from)
    local cx, cy = from.x + from.w / 2, from.y + from.h / 2
    local best, least, straight = nil, nil, false
    for _, h in ipairs(panel.hits) do
        local along = (h.x + h.w / 2 - cx) * dx + (h.y + h.h / 2 - cy) * dy
        if along > 4 then
            local off = dx ~= 0 and gap(cy, h.y, h.h) or gap(panel.lxX, h.x, h.w)
            local score = along + off * 3
            -- Arriba y abajo van fila por fila, salvo en el equipo, que son dos listas una al lado de la otra.
            if dy ~= 0 and not panel.lxLists then score = math.floor(along / 6) * 10000 + off end
            if not least or score < least then best, least, straight = h, score, off == 0 end
        end
    end
    -- En una lista mas larga que la ventana, al llegar al borde se corre.
    if dy ~= 0 and not straight and panel.lxLists and panel:onMouseWheel(dy) then return end
    if not best then return end
    if dx ~= 0 then panel.lxX = best.x + best.w / 2 end
    if dy ~= 0 then panel.lxY = best.y + best.h / 2 end
    place(panel, best)
end

-- Una ventana mas alta que la pantalla (muchos horarios) se corre para que se vea el boton elegido.
local function keepVisible(panel, h)
    local _, top, _, tall = LXNN.viewport(panel.lxNum)
    local low, high = math.min(top, top + tall - panel.height), math.max(top, top + tall - panel.height)
    if panel.height > tall then low, high = math.max(low, top + 10 - h.y), math.min(high, top + tall - 10 - h.y - h.h) end
    local y = math.floor(math.max(low, math.min(high, panel:getY())))
    if y ~= panel:getY() then panel:setY(y) end
end

local function takePad(panel, close)
    local num, accent = panel.lxNum, LLMNPC_Chat.NEAR.accent
    panel.lxX, panel.lxY = panel.width / 2, panel.height / 2
    panel.keepOnScreen = false -- si no, el juego no deja correr una mas alta que la pantalla
    panel.getMouseX = function(self) return self.lxX end
    panel.getMouseY = function(self) return self.lxY end
    panel.isMouseOver = function() return true end
    panel.onJoypadDirUp = function(self) move(self, 0, -1) end
    panel.onJoypadDirDown = function(self) move(self, 0, 1) end
    panel.onJoypadDirLeft = function(self) move(self, -1, 0) end
    panel.onJoypadDirRight = function(self) move(self, 1, 0) end
    panel.onJoypadDown = function(self, button)
        if button == Joypad.BButton then return close() end
        if button == Joypad.LBumper and self.lxLists then return self:onMouseWheel(-1) end
        if button == Joypad.RBumper and self.lxLists then return self:onMouseWheel(1) end
        local h = button == Joypad.AButton and selected(self)
        if h then
            place(self, h)
            LXNN.as(num, h.action)
            LXNN.fresh()
        end
    end
    local render = panel.render
    panel.render = function(self)
        render(self)
        local h = getJoypadFocus(num) == self and selected(self)
        if not h then return end
        place(self, h)
        keepVisible(self, h)
        self:drawRectBorder(h.x - 2, h.y - 2, h.w + 4, h.h + 4, 1, accent[1], accent[2], accent[3])
    end
end

-- =====================================================================
-- Cada ventana es de quien la abrio
-- =====================================================================

local function center(panel, num)
    local left, top, w, h = LXNN.viewport(num)
    panel:setX(math.floor(left + math.max(0, (w - panel.width) / 2)))
    panel:setY(math.floor(top + math.max(0, (h - panel.height) / 2)))
end

local function own(window)
    local open, close = window.open, window.close

    function window.close()
        local panel = window.instance
        if not panel or not panel.lxNum then return close() end
        local num, held = panel.lxNum, isJoypadFocusOnElementOrDescendant(panel.lxNum, panel)
        LXNN.as(num, close)
        if held then focusOn(num, panel.lxBack and panel.lxBack:isReallyVisible() and panel.lxBack or nil) end
    end

    function window.open()
        local num = LXNN.num()
        if window.instance and window.instance.lxNum ~= num then window.close() end
        local fresh = window.instance == nil
        local panel = open()
        if not panel then return nil end
        if fresh then
            panel.lxNum, panel.lxLists = num, window == LLMNPC_Equip
            center(panel, num)
            local before = LXNN.hasPad(num) and getJoypadFocus(num) or nil
            panel.lxBack = before and before.lxNum and before or nil
            if LXNN.hasPad(num) then takePad(panel, window.close) end
        end
        focusOn(num, panel)
        return panel
    end

    function window.toggle()
        local panel = window.instance
        if panel and panel.lxNum == LXNN.num() then window.close() else window.open() end
    end
end

own(LLMNPC_Panel)
own(LLMNPC_Equip)
own(LLMNPC_ScheduleUI)

-- Del estado se pasa a otra ventana del juego (sus cosas, la revision medica): con mando no puede quedar atras.
function LXNN.leave(panel, loot)
    local num = panel.lxNum
    if not num or not LXNN.hasPad(num) then return end
    LLMNPC_Panel.close()
    if not loot then return end
    getPlayerInventory(num):setVisible(true)
    setJoypadFocus(num, getPlayerLoot(num))
end

-- =====================================================================
-- La agenda: la lista de tareas y el pedido con palabras propias
-- =====================================================================

local UI, Pick = LLMNPC_ScheduleUI, LLMNPC_SchedulePick

local function rows(pick)
    local S = LLMNPC_Schedule
    return pick.lxCol == "job" and S.ORDER or S.JOBS[pick.job].tasks
end

local function indexOf(list, value)
    for i, v in ipairs(list) do if v == value then return i end end
    return 1
end

local function takePick(pick, owner)
    pick.lxNum, pick.lxOwner, pick.lxCol = owner.lxNum, owner, "job"
    pick.lxRow = indexOf(LLMNPC_Schedule.ORDER, pick.job)
    pick.getMouseX = function(self) return self.lxCol == "job" and 10 or 16 + self.jw end
    pick.getMouseY = function(self)
        for y = 6, self.height do
            local _, row = self:rowAt(self:getMouseX(), y)
            if row == self.lxRow then return y + 2 end
        end
        return 8
    end
    local function step(self, by) self.lxRow = (self.lxRow - 1 + by) % #rows(self) + 1 end
    pick.onJoypadDirUp = function(self) step(self, -1) end
    pick.onJoypadDirDown = function(self) step(self, 1) end
    pick.onJoypadDirRight = function(self)
        if self.lxCol == "task" then return end
        self.job = LLMNPC_Schedule.ORDER[self.lxRow]
        self.lxCol, self.lxRow = "task", 1
    end
    pick.onJoypadDirLeft = function(self) self.lxCol, self.lxRow = "job", indexOf(LLMNPC_Schedule.ORDER, self.job) end
    pick.onJoypadDown = function(self, button)
        if button == Joypad.BButton then return Pick.shut() end
        if button ~= Joypad.AButton then return end
        if self.lxCol == "job" then return self:onJoypadDirRight() end
        self:onMouseUp(self:getMouseX(), self:getMouseY())
    end
    local left, _, w = LXNN.viewport(pick.lxNum)
    pick:setX(math.max(left, math.min(left + w - pick.width, pick:getX())))
    focusOn(pick.lxNum, pick)
end

local openPicker, shut, askWords = UI.openPicker, Pick.shut, UI.askWords

function Pick.shut()
    local pick = Pick.instance
    shut()
    if pick and pick.lxOwner then focusOn(pick.lxNum, pick.lxOwner) end
end

function UI:openPicker(x, y, h)
    openPicker(self, x, y, h)
    if Pick.instance and self.lxNum and LXNN.hasPad(self.lxNum) then takePick(Pick.instance, self) end
end

function UI:askWords()
    local box = self.wordsBox
    if not (self.lxNum and LXNN.hasPad(self.lxNum) and box) or box:getText() ~= "" then return askWords(self) end
    LXNN.Talk.open(self.lxNum, { back = self, title = getText("UI_LXNN_chore_words", LLMNPC_Schedule.clock(self.addAt)), done = function(text)
        box:setText(text)
        LXNN.as(self.lxNum, askWords, self)
    end })
end

-- =====================================================================
-- El hogar: se marca con un cursor como el de construir, que camina con el jugador
-- =====================================================================

local H = LLMNPC_Home
local Cursor = nil

-- Las clases de cursores del juego se cargan despues que los archivos de client.
local function cursorClass()
    if Cursor then return Cursor end
    Cursor = ISBuildingObject:derive("LXNN_HomeCursor")

    function Cursor:new(player, tool)
        local o = {}
        setmetatable(o, self)
        self.__index = self
        o:init()
        o.character, o.player, o.tool = player, player:getPlayerNum(), tool
        o.noNeedHammer, o.skipBuildAction, o.isYButtonResetCursor = true, true, true
        return o
    end

    function Cursor:isValid() return true end
    function Cursor:tryBuild() end

    function Cursor:render()
        if H.tool ~= self.tool then return getCell():setDrag(nil, self.player) end
        local x, y = self.character:getXi(), self.character:getYi()
        if self.wasX then self.xJoypad, self.yJoypad = self.xJoypad + x - self.wasX, self.yJoypad + y - self.wasY end
        self.wasX, self.wasY = x, y
        self.tool:onMouseMoveOutside()
    end

    function Cursor:deactivate()
        if H.tool == self.tool then self.tool:close() end
    end

    function Cursor:onJoypadPressButton(joypadIndex, joypadData, button)
        local tool = self.tool
        if button == Joypad.AButton then
            if tool.startX then tool:onMouseUpOutside() else tool:onMouseDownOutside() end
            ISWorldObjectContextMenu.disableWorldMenu = false
        elseif button == Joypad.BButton then
            if tool.startX then tool.startX = nil else tool:close() end
        elseif button == Joypad.YButton then
            self.xJoypad, self.yJoypad = self.character:getXi(), self.character:getYi()
        end
    end

    function Cursor:getAPrompt()
        if self.tool.mode == "remove" then return T("Unmark home") end
        return getText(self.tool.startX and "UI_LXNN_corner_last" or "UI_LXNN_corner_first")
    end
    function Cursor:getBPrompt() return self.tool.startX and getText("UI_Cancel") or T("Done") end
    function Cursor:getLBPrompt() return nil end
    function Cursor:getRBPrompt() return nil end
    return Cursor
end

local openTool = H.openTool
function H.openTool(player, mode)
    openTool(player, mode)
    local tool, num = H.tool, player:getPlayerNum()
    local left, top, w = LXNN.viewport(num)
    tool:setX(math.floor(left + (w - tool.width) / 2))
    tool:setY(top + 60)
    if not LXNN.hasPad(num) then return end
    local cursor = cursorClass():new(player, tool)
    tool.lxPad = true
    tool.pick = function() return cursor.xJoypad or player:getXi(), cursor.yJoypad or player:getYi(), math.floor(player:getZ()) end
    tool.close = function(self)
        H.Tool.close(self)
        if getCell():getDrag(num) == cursor then getCell():setDrag(nil, num) end
    end
    getCell():setDrag(cursor, num)
end

function LXNN.homeHint(tool) return tool.lxPad and getText("UI_LXNN_home_hint") or nil end

-- =====================================================================
-- "Que lo haga Amy": X con el cursor de construir o de pintar en la mano
-- =====================================================================

local function canAsk()
    local npc = LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc()
    return npc ~= nil and not npc:isDead() and LLMNPC_Story ~= nil and LLMNPC_Story.recruited()
end

local function letHerBuild(class)
    if not class or rawget(class, "lxnnHer") then return end
    class.lxnnHer = true
    local press, prompt = class.onJoypadPressButton, class.getXPrompt
    function class:getXPrompt()
        if canAsk() then return getText("UI_LXNN_build_her", LLMNPC_Link.name()) end
        return prompt and prompt(self) or nil
    end
    function class:onJoypadPressButton(joypadIndex, joypadData, button)
        if button == Joypad.XButton and canAsk() then return LXNN.as(joypadData.player, LLMNPC_Build.mark) end
        return press(self, joypadIndex, joypadData, button)
    end
end

Events.OnGameStart.Add(function()
    letHerBuild(ISBuildIsoEntity)
    letHerBuild(ISPaintCursor)
    letHerBuild(ISPaperCursor)
end)
