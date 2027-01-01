--[[
    LX_NextGenNPCSplit - lo que quiere Amy.

    El original no le da metas: hace lo que le piden. Aca tiene un deseo propio a la vez, sacado de su historia (la ficha
    del personaje) y compatible con lo que ya le pasa ahi con su papa. Lo comenta cuando viene al caso, lo busca por su
    cuenta en un momento tranquilo, y cuando se cumple se nota: en lo que dice, en su animo y en cuanto confia.

    Cada deseo: want y why van a su cerebro, en ingles como todo lo suyo; el nombre que ve el jugador es UI_LXNN_w_<id>.
      met(npc, wish)   ya se cumplio
      level            confianza minima para que lo cuente
      look             lo puede encontrar revisando muebles: que buscar
]]
require "LXNN_Core"

LXNN.wishesOn = true

local FIRST_HOURS, REST_HOURS = 2, { 12, 24 }   -- horas del juego: hasta el primero, y entre uno y el siguiente
local LOOK_HOURS = 2                            -- entre una busqueda por su cuenta y otra
local TRUST = 30
local WEST_POINT = { 11050, 6550, 12450, 7250 }

local function hours() return getGameTime():getWorldAgeHours() end

local function has(npc, kinds)
    local bag = npc:getInventory()
    for _, kind in ipairs(kinds) do
        if bag:containsTypeRecurse("Base." .. kind) then return true end
    end
    return false
end

local function shooting(npc) return npc:getPerkLevel(Perks.Aiming) end

local WISHES = {
    { id = "journal", want = "a notebook and a pen of your own", why = "you want to write things down before you forget how it all was",
      look = "a notebook, a journal, a pen or a pencil",
      met = function(npc) return has(npc, { "Journal", "Notebook", "Notepad", "Diary1", "Diary2" }) and has(npc, { "Pen", "BluePen", "RedPen", "GreenPen", "Pencil" }) end },
    { id = "kit", want = "a proper first aid kit", why = "you were going to be a vet: patching someone up is the one thing you know how to do right",
      look = "a first aid kit, bandages, disinfectant",
      met = function(npc) return has(npc, { "FirstAidKit", "FirstAidKit_New", "FirstAidKit_NewPro", "FirstAidKit_Camping", "FirstAidKit_Camping_New", "FirstAidKit_Military" }) end },
    { id = "ball", want = "a baseball or a tennis ball to throw around", why = "you played softball in college and you miss it more than you say",
      look = "a baseball, a tennis ball", met = function(npc) return has(npc, { "Baseball", "TennisBall" }) end },
    { id = "bag", want = "a good backpack of your own", why = "everything you own fits in your pockets, and you hate feeling like you could lose it all in a second",
      look = "a backpack or a school bag", met = function(npc) return npc:getClothingItem_Back() ~= nil end },
    { id = "home", want = "one place to call home, somewhere you all keep coming back to", why = "you have been sleeping light in other people's houses since July",
      met = function() return (BrainLink.homeSpot() or "") ~= "" end },
    { id = "meal", want = "a real hot meal, sitting down with everybody", why = "it has been cold cans since your dad left, and he always cooked on Sundays" },
    { id = "animals", want = "to look after a living animal again", why = "it is the closest thing to the life you had planned" },
    { id = "music", want = "to hear some music, or watch anything at all on a TV", why = "it is too quiet, and quiet is when you start thinking" },
    { id = "aim", level = 2, want = "to get better with a gun", why = "you are a poor shot, and you are scared of missing when it matters",
      start = shooting, met = function(npc, wish) return wish.from ~= nil and shooting(npc) > wish.from end },
    { id = "drive", level = 2, want = "to go for a drive that is not running away from anything", why = "windows down, a town getting smaller behind you, just once",
      met = function(npc, wish)
          local car = npc:getVehicle()
          wish.ride = car and math.abs(car:getCurrentSpeedKmHour()) > 25 and (wish.ride or 0) + 1 or 0
          return wish.ride >= 10
      end },
    { id = "west_point", level = 4, want = "to go back to West Point, to your house", why = "in case your dad made it back there, or left word for you",
      ready = function() local own = ModData.getOrCreate("LLMNPC").amy; return not (own and own.father) end, -- lo de su papa ya empezo: lo cuenta el original
      met = function(npc) local x, y = npc:getX(), npc:getY(); return x >= WEST_POINT[1] and y >= WEST_POINT[2] and x <= WEST_POINT[3] and y <= WEST_POINT[4] end,
      after = "You are back in West Point for the first time since you left to look for your dad. There is no sign of him and no word. It is your town and it is not. Say what it does to you, a few plain words." },
}
local BY_ID = {}
for _, w in ipairs(WISHES) do BY_ID[w.id] = w end

-- =====================================================================
-- El deseo de ahora
-- =====================================================================

local function record() return LLMNPC_Link.saved() end

local function on()
    return LXNN.wishesOn and LLMNPC_Packs ~= nil and LLMNPC_Packs.id() == "amy" and LLMNPC_Story.recruited()
end

local function current()
    local wish = on() and record().lxWish
    return wish and BY_ID[wish.id] and wish or nil
end

function LXNN.wishName()
    local wish = current()
    return wish and getText("UI_LXNN_w_" .. wish.id) or nil
end

local function trust() return LLMNPC_Affinity and LLMNPC_Affinity.level() or 0 end

local function choose(npc)
    local r, open = record(), {}
    r.lxWished = r.lxWished or {}
    for _, w in ipairs(WISHES) do
        if not r.lxWished[w.id] and trust() >= (w.level or 0) and not (w.ready and not w.ready()) and not (w.met and w.met(npc, {})) then open[#open + 1] = w end
    end
    if #open == 0 then return end
    local w = open[ZombRand(#open) + 1]
    r.lxWish = { id = w.id, at = hours(), from = w.start and w.start(npc) or nil, tried = {} }
    LXNN.log("Amy quiere: " .. w.id)
    LLMNPC_Packs.tell("Something has been on your mind: you want " .. w.want .. "; " .. w.why .. ". It is your own wish, nobody asked. When it fits, let it slip once, in passing, your way. Don't beg, don't explain it all", false)
end

local function comeTrue(npc, w)
    local r = record()
    r.lxWished[w.id] = true
    r.lxWish, r.lxWishNext = nil, hours() + REST_HOURS[1] + ZombRand(REST_HOURS[2] - REST_HOURS[1] + 1)
    LXNN.log("Amy cumplio: " .. w.id)
    if LLMNPC_Affinity then LLMNPC_Affinity.add(TRUST, "a wish of hers came true", nil) end
    pcall(function()
        local stats = npc:getStats()
        stats:set(CharacterStat.UNHAPPINESS, math.max(0, stats:get(CharacterStat.UNHAPPINESS) - 20))
    end)
    for _, p in ipairs(LXNN.people()) do p:setHaloNote(getText("UI_LXNN_wish_done", LLMNPC_Link.name(), getText("UI_LXNN_w_" .. w.id)), 242, 195, 139, 400) end
    LLMNPC_Packs.tell(w.after or ("What you had been wanting just happened: " .. w.want .. ". You had not expected it to matter this much. React your way, one or two short lines; if they helped, let them know it counts"), true)
end

-- Algo que otro archivo ve pasar: la comida servida, el trabajo con animales, la musica.
function LXNN.wishHappened(id)
    local wish, npc = current(), LLMNPC_Link.npc()
    if wish and wish.id == id and npc then comeTrue(npc, BY_ID[id]) end
end

-- =====================================================================
-- Por su cuenta
-- =====================================================================

local CALM = { following = true, halted = true, arrived = true, none = true, [""] = true }

local function quiet(npc)
    if npc:isAsleep() or npc:inFight() or npc:fleeingNow() or npc:downPhase() ~= "up" or npc:getVehicle() or not CALM[npc:result()] then return false end
    if LLMNPC_Choice and LLMNPC_Choice.isOpen() or record().lxRescue or LLMNPC_Packs.holding then return false end
    local p = LXNN.nearest(npc)
    if not p or p:getVehicle() or math.floor(p:getZ()) ~= math.floor(npc:getZ()) or npc:DistTo(p) > 15 then return false end
    local list = getCell():getZombieList()
    for i = 0, list:size() - 1 do
        local z = list:get(i)
        if not z:isDead() and math.abs(z:getX() - npc:getX()) < 20 and math.abs(z:getY() - npc:getY()) < 20 then return false end
    end
    return true
end

-- Una vez por edificio, en un rato tranquilo, se pone a buscar lo suyo.
local function lookAround(npc, wish, w)
    if not w.look or hours() < (wish.next or wish.at + 0.5) then return end
    local square = npc:getCurrentSquare()
    local building = square and square:getBuilding()
    local def = building and building:getDef()
    if not def then return end
    local place = def:getX() .. "," .. def:getY()
    wish.tried = wish.tried or {}
    if wish.tried[place] or not quiet(npc) then return end
    wish.tried[place], wish.next = true, hours() + LOOK_HOURS
    LLMNPC_Packs.tell("It is quiet, and there are things to search in here. You still want " .. w.want
        .. ". Go for it on your own account now: search one or two containers near you for it (" .. w.look .. "), then go back to them. Say in a few words that this one is for you", true)
end

LXNN.task("deseos", 5000, function()
    local npc, r = LLMNPC_Link.npc(), record()
    if not npc or npc:isDead() then return end
    local wish = current()
    if wish then
        local w = BY_ID[wish.id]
        if w.met and w.met(npc, wish) then return comeTrue(npc, w) end
        return lookAround(npc, wish, w)
    end
    r.lxWishNext = r.lxWishNext or hours() + FIRST_HOURS
    if hours() >= r.lxWishNext and quiet(npc) then choose(npc) end
end, function() return LLMNPC_Link ~= nil and LLMNPC_Link.npc() ~= nil and on() end)

-- =====================================================================
-- Lo que sabe siempre su cerebro
-- =====================================================================

local function factLine()
    local wish = current()
    local r, out = on() and record() or {}, {}
    if wish then
        local w = BY_ID[wish.id]
        out[1] = "Your own wish right now: you want " .. w.want .. "; " .. w.why .. ". It is yours, nobody asked you for it. Bring it up only when it fits, not every time."
            .. " Asked what you want or what you'd like to do, this is the answer. If they offer to help, take them up on it and say what would help. What they ask you to do still comes first."
    end
    local came = {}
    for _, w in ipairs(WISHES) do if r.lxWished and r.lxWished[w.id] then came[#came + 1] = w.want end end
    if #came > 0 then out[#out + 1] = "Wishes of yours that came true with them: " .. table.concat(came, "; ") .. "." end
    return out
end

if LLMNPC_Packs then
    local factsHex = LLMNPC_Packs.factsHex
    function LLMNPC_Packs.factsHex()
        local hex, ok, mine = factsHex(), pcall(factLine)
        if not ok or #mine == 0 then return hex end
        local text = (hex ~= "" and "\n- " or "- ") .. table.concat(mine, "\n- ")
        return hex .. (string.gsub(text, ".", function(c) return string.format("%02x", string.byte(c)) end))
    end

    local JOBS = { animals = "animals", herd = "animals", media = "music" }
    local call = LLMNPC_Packs.call
    function LLMNPC_Packs.call(hook, ...)
        if hook == "onJob" then
            local _, kind, phase = ...
            if phase == "done" and JOBS[kind] then pcall(LXNN.wishHappened, JOBS[kind]) end
        end
        return call(hook, ...)
    end
end
