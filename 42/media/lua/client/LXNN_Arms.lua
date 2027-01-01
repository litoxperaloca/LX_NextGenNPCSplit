--[[
    LX_NextGenNPCSplit - la pistola de Amy.

    Recibe una vez por partida una pistola cargada, un cargador de repuesto y una caja de balas, y sabe usarla: punteria 3
    y recarga 3 (en el original, punteria 2 y recarga 0). La saca sola nada mas que en apuros, porque el ruido trae mas
    zombis, y al terminar vuelve a lo que tenia. Si alguien le elige el arma a mano, no se la cambia.
]]
require "LXNN_Core"

LXNN.gunMode = 1 -- 1: en apuros; 2: solo si se lo piden; 3: sin pistola
LXNN.skills = { Aiming = 3, Reloading = 3 }

local CROWD, CROWD_TILES, HURT, CALM_MS = 4, 7, 35, 6000
local GUN, CLIP, BOX = "Base.Pistol", "Base.9mmClip", "Base.Bullets9mmBox"

local function her()
    local npc = LLMNPC_Link and LLMNPC_Link.npc and LLMNPC_Link.npc() or nil
    return npc and not npc:isDead() and npc or nil
end

function LXNN.teachArms(npc)
    for perk, level in pairs(LXNN.skills) do
        if npc:getPerkLevel(Perks[perk]) < level then
            npc:getXp():setXPToLevel(Perks[perk], level)
            npc:setPerkLevelDebug(Perks[perk], level)
        end
    end
end

function LXNN.giveGun(npc)
    local things = npc:getInventory()
    local gun, clip = things:AddItem(GUN), things:AddItem(CLIP)
    things:AddItem(BOX)
    gun:setContainsClip(true)
    gun:setCurrentAmmoCount(gun:getMaxAmmo())
    gun:setRoundChambered(true)
    clip:setCurrentAmmoCount(clip:getMaxAmmo())
end

LXNN.task("pistola", 5000, function()
    local npc, record = her(), LLMNPC_Link and LLMNPC_Link.saved and LLMNPC_Link.saved() or nil
    if not npc or not record then return end
    LXNN.teachArms(npc)
    if LXNN.gunMode == 3 or record.lxArmed then return 30000 end
    record.lxArmed = true
    LXNN.giveGun(npc)
    LXNN.log("Amy lleva una pistola con dos cargadores y una caja de balas")
    return 30000
end)

local drawn, calmAt = false, 0

local function crowd(npc)
    local n, zombies = 0, getCell():getZombieList()
    local x, y, z = npc:getX(), npc:getY(), math.floor(npc:getZ())
    for i = 0, zombies:size() - 1 do
        local one = zombies:get(i)
        if math.abs(one:getX() - x) <= CROWD_TILES and math.abs(one:getY() - y) <= CROWD_TILES and math.floor(one:getZ()) == z
                and not one:isDead() and not LLMNPC_Others.is(one) then
            n = n + 1
            if n >= CROWD then return true end
        end
    end
    return false
end

function LXNN.pickWeapon(npc, now)
    if npc:inFight() then
        calmAt = now + CALM_MS
        if drawn or npc:weaponKind() == "gun" or not npc:carriesGun() then return end
        if string.find(tostring(npc:rules() or ""), "hold_fire", 1, true) then return end
        if not (crowd(npc) or LXAmy and LXAmy.health(npc) < HURT) then return end
        drawn = npc:holdWeaponKind("gun") == "gun"
    elseif drawn and now >= calmAt then
        drawn = false
        npc:holdWeaponKind("melee")
    end
end

-- Le eligieron el arma a mano: esa queda.
function LXNN.choseWeapon() drawn = false end

LXNN.task("arma", 700, function()
    local npc = her()
    if npc and npc:downPhase() == "up" then LXNN.pickWeapon(npc, getTimestampMs()) end
end, function() return LXNN.gunMode == 1 and (drawn or her() ~= nil and her():inFight()) end)
