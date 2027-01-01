--[[
    LX_NextGenNPCSplit - lo que Amy le pregunta a un modelo mas grande.

    El que la lleva tiene que contestar en un segundo y es chico. Para pensar de verdad hay tiempo: el puente local tiene
    otros dos modelos ("bueno" y "profundo") y el juego no espera por ellos (jar, LXAsk).
      - Plan: que hacemos ahora, con la salud, lo que llevan, la hora y los lugares cercanos.
      - Mirar: una captura de la mitad de quien lo pide.
      - Mochilas: que dejar, que guardar y quien lleva que.
]]
require "LXNN_Core"
require "LXNN_Screen"
require "LXNN_Lead"

LXNN.Mind = {}
local Mind = LXNN.Mind
local MOST_THINGS, HEAR = 45, 30
local waiting = nil -- { id, num, done, shotAt }

local function her()
    local npc = LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc() or nil
    return npc and not npc:isDead() and npc or nil
end

local function note(num, key, ...)
    local p = getSpecificPlayer(num)
    if p then p:setHaloNote(getText(key, ...), 200, 210, 230, 400) end
end

function LXNN.language()
    local ok, name = pcall(function() return Translator.getLanguage():name() end)
    return ok and ({ ES = "Spanish", AR = "Rioplatense Spanish (vos)", RU = "Russian", EN = "English" })[name] or "the language of their words, English if unsure"
end

local function who()
    local names = {}
    for _, p in ipairs(LXNN.people()) do names[#names + 1] = LXNN.nameOf(p) end
    return "You are " .. LLMNPC_Link.name() .. ", a survivor of the zombie outbreak in Kentucky, 1993 (the game Project Zomboid, build 42). You travel with "
        .. table.concat(names, " and ") .. ". You are warm, dry and practical. You speak in " .. LXNN.language()
        .. ", as a person talking, never as a program: no markdown, no lists unless asked, never mention a game, a screen, numbers of tiles or percentages."
end

-- ---------------------------------------------------------------- lo que sabe

local function things(character)
    local count, order, all = {}, {}, character:getInventory():getAllEvalRecurse(function() return true end)
    for i = 0, all:size() - 1 do
        local item = all:get(i)
        local name = item:getDisplayName()
        if not count[name] then count[name] = { n = 0, weight = 0 } order[#order + 1] = name end
        count[name].n, count[name].weight = count[name].n + 1, count[name].weight + item:getActualWeight()
    end
    table.sort(order, function(a, b) return count[a].weight > count[b].weight end)
    local out = {}
    for i = 1, math.min(#order, MOST_THINGS) do
        local c = count[order[i]]
        out[i] = order[i] .. (c.n > 1 and " x" .. c.n or "") .. string.format(" (%.1f)", c.weight)
    end
    return table.concat(out, ", ")
end

local function stat(character, name)
    local ok, value = pcall(function() return character:getStats():get(CharacterStat[name]) end)
    return ok and value or 0
end

local function state(character, name)
    local out = { name .. ": health " .. math.floor(character:getBodyDamage():getOverallBodyHealth()) .. "/100" }
    local bleeding = character:getBodyDamage():getNumPartsBleeding()
    if bleeding > 0 then out[#out + 1] = "bleeding from " .. bleeding .. " wounds" end
    if stat(character, "HUNGER") > 0.25 then out[#out + 1] = "hungry" end
    if stat(character, "THIRST") > 0.25 then out[#out + 1] = "thirsty" end
    if stat(character, "FATIGUE") > 0.6 then out[#out + 1] = "very tired" end
    local held = character:getPrimaryHandItem()
    out[#out + 1] = held and "holding " .. held:getDisplayName() or "nothing in the hands"
    out[#out + 1] = string.format("carrying %.0f of %.0f", character:getInventory():getCapacityWeight(), character:getMaxWeight())
    if character:getVehicle() then out[#out + 1] = "in a vehicle" end
    return table.concat(out, ", ")
end

local function situation(npc, bags)
    local time, out = getGameTime(), {}
    out[1] = string.format("It is day %d, %02d:%02d.%s", math.floor(time:getWorldAgeHours() / 24) + 1, time:getHour(), time:getMinutes(),
        getClimateManager():isRaining() and " It is raining." or "")
    local function add(character, name)
        local ok, line = pcall(state, character, name)
        if ok then out[#out + 1] = line end
        local fine, list = pcall(things, character)
        if bags and fine and list ~= "" then out[#out + 1] = name .. " carries (weight in brackets): " .. list end
    end
    for _, p in ipairs(LXNN.people()) do add(p, LXNN.nameOf(p)) end
    add(npc, "You")
    local zombies, close = getCell():getZombieList(), 0
    for i = 0, zombies:size() - 1 do
        local z = zombies:get(i)
        if not z:isDead() and math.abs(z:getX() - npc:getX()) <= 25 and math.abs(z:getY() - npc:getY()) <= 25 then close = close + 1 end
    end
    out[#out + 1] = close == 0 and "No dead in sight." or close .. " of the dead close by."
    local home = BrainLink.homeSpot() or ""
    out[#out + 1] = home ~= "" and "You have a home base (place: home)." or "You have no home base yet."
    local near = {}
    for i, one in ipairs(LXNN.Lead.near(npc:getX(), npc:getY())) do near[i] = string.format("%s (%d steps %s)", one[1], one[2], one[3]) end
    out[#out + 1] = "Nearest places you know the way to: " .. (#near > 0 and table.concat(near, ", ") or "none") .. "."
    return table.concat(out, "\n")
end

-- ---------------------------------------------------------------- preguntar

local WHY = { ["local"] = "UI_LXNN_mind_local", closed = "UI_LXNN_mind_closed" }

local function speak(num, text)
    local npc = her()
    if not npc then return end
    LXNN.showTo(num, 8000 + #text * 60)
    if LLMNPC_Bubble and LLMNPC_Bubble.say then LLMNPC_Bubble.say(text) else npc:addLineChatElement(text) end
    LLMNPC_Link.addHistory("her", text, false)
    LLMNPC_Link.noteExchange("you just told them, out loud: " .. text)
end

local function ready(num)
    local npc, p = her(), getSpecificPlayer(num)
    if not npc or not p or not LXAsk or npc:downPhase() ~= "up" then return nil end
    if waiting then note(num, "UI_LXNN_mind_busy", LLMNPC_Link.name()) return nil end
    if npc:DistTo(p) > HEAR then note(num, "UI_LXNN_mind_far", LLMNPC_Link.name()) return nil end
    return npc
end

local function ask(num, model, system, user, done, shot, area)
    waiting = { num = num, done = done, id = LXAsk.ask(LLMNPC_Options.get().endpoint, model, system, user, shot or "", area or "") }
    note(num, "UI_LXNN_mind_thinking", LLMNPC_Link.name())
end

LXNN.task("pensar", 250, function()
    if waiting.shotAt then
        if getTimestampMs() < waiting.shotAt then return end
        local was = waiting
        waiting = nil
        return was.go()
    end
    local answer = LXAsk.take(waiting.id)
    if not answer then return end
    local was = waiting
    waiting = nil
    local text = string.match(answer, "^ok|(.*)$")
    if text then return was.done(text) end
    local why = string.sub(answer, 4)
    LXNN.log("el modelo grande no contesto: " .. why)
    note(was.num, WHY[why] or "UI_LXNN_mind_failed", LLMNPC_Link.name())
end, function() return waiting ~= nil end)

function Mind.busy() return waiting ~= nil end

-- ---------------------------------------------------------------- el plan

local PLAN = "\n\nThey ask you what to do now. Think it through with what you are told and propose a plan: first what keeps you all alive today, then what gets you further."
    .. " Use only the places you are given. Answer in exactly this form and nothing else:\nSAY what you tell them, two or three short spoken sentences\n"
    .. "STEP place | what to do there, at most 12 words\n(three to five STEP lines; place is one word of the places given, home, or here)"

function Mind.read(text)
    local say, steps = nil, {}
    for line in string.gmatch(text .. "\n", "([^\n]*)\n") do
        local said = string.match(line, "^%s*SAY:?%s+(.+)$")
        local place, what = string.match(line, "^%s*STEP:?%s+([%a_]+)%s*|%s*(.+)$")
        if said then say = said elseif what and #steps < 5 then steps[#steps + 1] = { place = string.lower(place), text = what } end
    end
    return say, steps
end

function Mind.plan(num)
    local npc = ready(num)
    if not npc then return end
    ask(num, "profundo", who() .. PLAN, situation(npc, true), function(text)
        local say, steps = Mind.read(text)
        LLMNPC_Link.saved().lxPlan = #steps > 0 and { steps = steps, hours = getGameTime():getWorldAgeHours() } or nil
        speak(num, say or text)
        if #steps > 0 then note(num, "UI_LXNN_plan_ready") end
    end)
end

-- Los pasos del ultimo plan; los que son en un lugar que conoce se eligen y ella guia.
function Mind.steps()
    local plan = LLMNPC_Link.saved().lxPlan
    return plan and plan.steps or nil
end

function Mind.openSteps(num)
    local steps = Mind.steps()
    if not steps then return end
    local left, top, w, h = LXNN.viewport(num)
    local context = LXNN.as(num, LXNN.menuAt, left + w / 2, top + h / 2)
    if not context then return end
    local known = {}
    for _, place in ipairs(LXNN.Lead.PLACES) do known[place] = true end
    for i, step in ipairs(steps) do
        local option = context:addOption(i .. ". " .. step.text, num, known[step.place] and LXNN.Lead.ask or nil, step.place)
        if not known[step.place] then option.notAvailable = true end
    end
    LXNN.centerMenu(num, context)
end

-- ---------------------------------------------------------------- mirar

local LOOK = "\n\nThey ask you what you see. The picture is the place around you from above, at a slant; %s is in the middle. Tell them, in two or three short spoken sentences, only what matters:"
    .. " the dead and where they come from, ways in and out, things worth taking, anything odd. Say left, right, ahead or behind. Ignore menus, text and icons. If it is too dark to tell, say so."

function Mind.look(num)
    local npc = ready(num)
    if not npc then return end
    local left, top, w, h = LXNN.viewport(num)
    -- Un momento para que se vaya la rueda de la pantalla.
    waiting = { num = num, shotAt = getTimestampMs() + 400, go = function()
        local shot = "lxnn_" .. tostring(math.floor(getTimestampMs())) .. ".png"
        getCore():TakeFullScreenshot(shot)
        ask(num, "bueno", who() .. string.format(LOOK, LXNN.nameOf(getSpecificPlayer(num))), situation(npc, false),
            function(text) speak(num, text) end, shot, string.format("%d,%d,%d,%d", left, top, w, h))
    end }
end

-- ---------------------------------------------------------------- las mochilas

local BAGS = "\n\nThey ask you to go through everybody's bags. With what each one carries, the weight, the wounds and the places near, tell them in three or four short spoken sentences:"
    .. " what to leave behind first, what never to drop, and what one should hand to the other (by name). Name the things as they are called in the list."

function Mind.bags(num)
    local npc = ready(num)
    if not npc then return end
    ask(num, "bueno", who() .. BAGS, situation(npc, true), function(text) speak(num, text) end)
end
