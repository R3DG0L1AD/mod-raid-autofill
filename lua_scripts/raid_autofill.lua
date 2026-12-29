-- raid_autofill.lua: fill dungeon and raid groups with mod-playerbots rosters by role.
-- Requires: mod-ale (Eluna) + mod-playerbots.
--
-- Commands:
--   .raidfill on|off               toggle per-player auto-fill
--   .raidfill status               show current status
--   .raidfill now / .fill [size]   fill group to target size (5, 10, 20, 25, or 40)
--   .raidfill gear                 auto-gear bots in the current group
--   .raidfill clear                remove roster bots from the group
--   .raidfill setup horde|alliance (GM) one-time init=epic + spec + autogear bis
--
-- Configuration: set your bot account ID range and customize HORDE / ALLIANCE
-- character rosters below to match your realm's playerbot accounts.
local ROSTER_CONFIG = {
  ACCOUNT_MIN = 94,   -- lowest account ID used by your dedicated raidbot roster accounts
  ACCOUNT_MAX = 101,  -- highest account ID used by your dedicated raidbot roster accounts
}
-- UNDO: delete this file and run 'reload ale'. (2026-10-12 19:2x fix: copy 18_raid_autofill.lua.bak-20261012-1830 back + reload ale)
local HORDE = {
  {n="Erilis", r="T", c=2, s="prot pve"},
  {n="Lacho", r="T", c=1, s="prot pve"},
  {n="Sewdo", r="T", c=6, s="blood pve"},
  {n="Peralarin", r="T", c=2, s="prot pve"},
  {n="Aurorina", r="H", c=2, s="holy pve"},
  {n="Welhein", r="H", c=5, s="disc pve"},
  {n="Gohka", r="H", c=7, s="resto pve"},
  {n="Maumtu", r="H", c=11, s="resto pve"},
  {n="Aelerae", r="H", c=2, s="holy pve"},
  {n="Feron", r="H", c=5, s="disc pve"},
  {n="Vuhooce", r="H", c=7, s="resto pve"},
  {n="Sawa", r="H", c=11, s="resto pve"},
  {n="Zaranne", r="H", c=5, s="holy pve"},
  {n="Ceale", r="H", c=2, s="holy pve"},
  {n="Hekosut", r="D", c=7, s="ele pve"},
  {n="Zhaetunn", r="D", c=8, s="arcane pve"},
  {n="Qunsie", r="D", c=3, s="mm pve"},
  {n="Ibran", r="D", c=4, s="combat pve"},
  {n="Kellinan", r="D", c=9, s="affli pve"},
  {n="Derel", r="D", c=6, s="frost pve"},
  {n="Dahkan", r="D", c=11, s="balance pve"},
  {n="Vrathelon", r="D", c=5, s="shadow pve"},
  {n="Turo", r="D", c=1, s="fury pve"},
  {n="Brurger", r="D", c=7, s="enh pve"},
  {n="Besil", r="D", c=2, s="ret pve"},
  {n="Kwugihmul", r="D", c=11, s="cat pve"},
  {n="Gelandis", r="D", c=8, s="fire pve"},
  {n="Rini", r="D", c=9, s="destro pve"},
  {n="Saitsu", r="D", c=3, s="surv pve"},
  {n="Razo", r="D", c=4, s="combat pve"},
  {n="Caemas", r="D", c=6, s="unholy pve"},
  {n="Kano", r="D", c=1, s="fury pve"},
  {n="Shuwe", r="D", c=7, s="enh pve"},
  {n="Asdanis", r="D", c=5, s="shadow pve"},
  {n="Huze", r="D", c=11, s="balance pve"},
  {n="Kwokitee", r="D", c=7, s="ele pve"},
  {n="Paulah", r="D", c=8, s="fire pve"},
  {n="Mimerion", r="D", c=9, s="demo pve"},
  {n="Qocochnemih", r="D", c=3, s="bm pve"},
}
local ALLIANCE = {
  {n="Vurun", r="T", c=2, s="prot pve"},
  {n="Dinna", r="T", c=1, s="prot pve"},
  {n="Roland", r="T", c=6, s="blood pve"},
  {n="Adrahrdags", r="T", c=2, s="prot pve"},
  {n="Solis", r="H", c=2, s="holy pve"},
  {n="Kadrieth", r="H", c=5, s="disc pve"},
  {n="Remaraa", r="H", c=7, s="resto pve"},
  {n="Kelaar", r="H", c=11, s="resto pve"},
  {n="Erioa", r="H", c=2, s="holy pve"},
  {n="Cellietta", r="H", c=5, s="disc pve"},
  {n="Caeduun", r="H", c=7, s="resto pve"},
  {n="Theleae", r="H", c=11, s="resto pve"},
  {n="Jenura", r="H", c=5, s="holy pve"},
  {n="Andotua", r="H", c=2, s="holy pve"},
  {n="Ereri", r="D", c=7, s="ele pve"},
  {n="Sethuleyn", r="D", c=8, s="arcane pve"},
  {n="Sullun", r="D", c=3, s="mm pve"},
  {n="Fickiklizz", r="D", c=4, s="combat pve"},
  {n="Darku", r="D", c=9, s="affli pve"},
  {n="Tixock", r="D", c=6, s="frost pve"},
  {n="Yadrieth", r="D", c=11, s="balance pve"},
  {n="Vellya", r="D", c=5, s="shadow pve"},
  {n="Kaeros", r="D", c=1, s="fury pve"},
  {n="Umtia", r="D", c=7, s="enh pve"},
  {n="Bornel", r="D", c=2, s="ret pve"},
  {n="Elanrin", r="D", c=11, s="cat pve"},
  {n="Fankeck", r="D", c=8, s="fire pve"},
  {n="Nadarin", r="D", c=9, s="destro pve"},
  {n="Terenrolas", r="D", c=3, s="surv pve"},
  {n="Alianessia", r="D", c=4, s="combat pve"},
  {n="Solania", r="D", c=6, s="unholy pve"},
  {n="Drugol", r="D", c=1, s="fury pve"},
  {n="Behomis", r="D", c=7, s="enh pve"},
  {n="Kronadronn", r="D", c=5, s="shadow pve"},
  {n="Galilleath", r="D", c=11, s="balance pve"},
  {n="Iresall", r="D", c=7, s="ele pve"},
  {n="Lamos", r="D", c=8, s="fire pve"},
  {n="Basca", r="D", c=9, s="demo pve"},
  {n="Auqi", r="D", c=3, s="bm pve"},
}
local QUOTA = { [5]={t=1,h=1}, [10]={t=2,h=3}, [20]={t=3,h=5}, [25]={t=3,h=6}, [40]={t=4,h=10} }
local SIZE_BY_MAP = { [409]=40,[469]=40,[531]=40, [309]=20,[509]=20, [532]=10,[568]=10,
  [544]=25,[565]=25,[548]=25,[550]=25,[534]=25,[564]=25,[580]=25 }
local COOLDOWN, ADD_GAP, TP_DELAY = 60, 1500, 6000
local optOut, lastFill, ready, busy = {}, {}, {}, {}
local AUTO_ON_ENTRY = false -- 2026-10-25 user: don't auto-add party bots on dungeon/raid entry (set true to restore)
local SHOW_ENTRY_TIP = true -- 2026-10-25: show the bot commands in chat on dungeon/raid entry (false = off)

local function say(p, m) p:SendBroadcastMessage("|cffffcc00[RaidFill]|r " .. m) end
local function isBot(p)
  local ok, b = pcall(function() return p:IsBot() end); if ok and b then return true end
  local ok2, acc = pcall(function() return p:GetAccountName() end)
  return ok2 and acc and (acc:upper():find("^RNDBOT") or acc:upper():find("^RAIDBOT")) ~= nil
end
local function refreshReady()
  ready = {}
  local q = CharDBQuery(string.format("SELECT name FROM characters WHERE account BETWEEN %d AND %d", ROSTER_CONFIG.ACCOUNT_MIN, ROSTER_CONFIG.ACCOUNT_MAX))
  if q then repeat ready[q:GetString(0)] = true until not q:NextRow() end
end
refreshReady()
local function rosterFor(p) if p:GetTeam() == 0 then return ALLIANCE, "Alliance" end return HORDE, "Horde" end
local function sizeFor(map)
  if map:IsBattleground() or map:IsArena() then return nil end
  if not map:IsDungeon() then return nil end
  if not map:IsRaid() then return 5 end
  local s = SIZE_BY_MAP[map:GetMapId()]; if s then return s end
  local d = map:GetDifficulty(); if d == 1 or d == 3 then return 25 end
  return 10
end

local function plan(leader, size)
  local roster = rosterFor(leader)
  local q = QUOTA[size] or QUOTA[5]
  local inGroup, have, members = {}, {T=0,H=0,D=0}, 1
  local g = leader:GetGroup()
  local byName = {}; for _, b in ipairs(roster) do byName[b.n] = b end
  if g then
    members = 0
    for _, m in ipairs(g:GetMembers()) do
      members = members + 1; local n = m:GetName(); inGroup[n] = true
      local b = byName[n]; if b then have[b.r] = have[b.r] + 1 else have.D = have.D + 1 end
    end
  else have.D = 1 end
  local free = size - members
  if free <= 0 then return {}, members end
  local want = { T = math.max(0, q.t - have.T), H = math.max(0, q.h - have.H) }
  local picks = {}
  local function take(role, n)
    for _, b in ipairs(roster) do
      if n <= 0 or #picks >= free then return end
      if b.r == role and not inGroup[b.n] and ready[b.n] and not GetPlayerByName(b.n) then
        table.insert(picks, b); inGroup[b.n] = true; n = n - 1
      end
    end
  end
  take("T", want.T); take("H", want.H); take("D", free)
  if #picks < free then take("H", free); take("T", free) end
  return picks, members
end

-- prep: bots below 80 can't pass instance level checks (e.g. ICC min_level 80) -> init=epic (sets master level, gear),
-- talents spec, autogear bis, then teleport to the leader once level is OK and the bot is in the leader's group.
local prepping = {}
local reTanks -- forward decl (set after applyTanks)
local function prepBot(lg, b, delay)
  if prepping[b.n] then return end
  prepping[b.n] = true
  local function step(t, fn) CreateLuaEvent(function() local L, bot = GetPlayerByGUID(lg), GetPlayerByName(b.n); if L and bot then pcall(fn, L, bot) end end, delay + t, 1) end
  local tries = 0
  local function waitGroup()
    local L, bot = GetPlayerByGUID(lg), GetPlayerByName(b.n)
    if not L or not bot then prepping[b.n] = nil; return end
    local g = L:GetGroup()
    if not (g and g:IsMember(bot:GetGUID())) then
      tries = tries + 1
      if tries > 15 then prepping[b.n] = nil; return end
      CreateLuaEvent(waitGroup, 1000, 1); return
    end
    local need = bot:GetLevel() < L:GetLevel() or bot:GetLevel() < 80
    local t = 0
    if need then
      -- init=epic is addclass-only for alt/guild bots: level server-side, then bot chat commands (allowed for alt bots)
      local tgt = math.max(80, L:GetLevel())
      if bot:GetLevel() < tgt then bot:SetLevel(tgt) end
      local function w(ms, text) CreateLuaEvent(function() local L2, b2 = GetPlayerByGUID(lg), GetPlayerByName(b.n); if L2 and b2 then L2:Whisper(text, 0, b2) end end, ms, 1) end
      w(2000, "talents spec " .. b.s)
      w(4500, "maintenance")
      w(8000, "autogear bis")
      t = 11000    end
    CreateLuaEvent(function()
      prepping[b.n] = nil
      local L2, b2 = GetPlayerByGUID(lg), GetPlayerByName(b.n)
      if L2 and b2 and (b2:GetMapId() ~= L2:GetMapId() or b2:GetInstanceId() ~= L2:GetInstanceId()) then
        b2:Teleport(L2:GetMapId(), L2:GetX(), L2:GetY(), L2:GetZ(), L2:GetO())
      end
      if L2 and reTanks then reTanks(lg, {5000}) end
    end, t + 1000, 1)
  end
  CreateLuaEvent(waitGroup, delay, 1)
end
local function prepGroup(leader)
  local g = leader:GetGroup(); if not g then return 0 end
  local roster = rosterFor(leader); local byName = {}; for _, b in ipairs(roster) do byName[b.n] = b end
  local n, i = 0, 0
  for _, m in ipairs(g:GetMembers()) do
    local b = byName[m:GetName()]
    if b and (m:GetLevel() < 80 or m:GetMapId() ~= leader:GetMapId() or m:GetInstanceId() ~= leader:GetInstanceId()) then
      prepBot(leader:GetGUID(), b, 500 + 1200 * i); i = i + 1; n = n + 1
    end
  end
  return n
end

local function addBots(leader, picks, label, size)
  local lg = leader:GetGUID()
  busy[lg] = true
  for i, b in ipairs(picks) do
    CreateLuaEvent(function()
      local L = GetPlayerByGUID(lg); if not L then return end
      local g = L:GetGroup()
      if (size or 5) > 5 and g and not g:IsRaidGroup() and g:GetMembersCount() >= 4 then g:ConvertToRaid() end
      L:RunCommand("playerbots bot add " .. b.n)
      prepBot(lg, b, 2500)
      if i == #picks then CreateLuaEvent(function() busy[lg] = nil end, 5000, 1) end
    end, ADD_GAP * (i - 1) + 100, 1)
  end
  say(leader, ("Adding %d %s bot(s): %s"):format(#picks, label, table.concat((function() local t={} for _,b in ipairs(picks) do t[#t+1]=b.n.."("..b.r..")" end return t end)(), ", ")))
end

-- trim: remove excess ROSTER bots only (DPS from the end of the priority list first, then healers, then tanks above quota)
local function groupInfo(leader)
  local roster = rosterFor(leader); local byName, order = {}, {}
  for i, b in ipairs(roster) do byName[b.n] = b; order[b.n] = i end
  local g = leader:GetGroup(); local mem = {T={},H={},D={}}; local count = 1
  if g then count = 0
    for _, m in ipairs(g:GetMembers()) do count = count + 1
      local b = byName[m:GetName()]; if b then table.insert(mem[b.r], {b=b, p=m, o=order[b.n]}) end end
  end
  for _, r in pairs(mem) do table.sort(r, function(x, y) return x.o < y.o end) end
  return g, mem, count
end
local function trimGroup(leader, size)
  local g, mem, count = groupInfo(leader)
  local excess = count - size
  if not g or excess <= 0 then return 0 end
  local q = QUOTA[size] or QUOTA[5]
  local victims = {}
  local function cut(list, keep)
    for i = #list, keep + 1, -1 do if excess <= 0 then return end
      table.insert(victims, list[i].b.n); excess = excess - 1 end
  end
  cut(mem.D, 0); cut(mem.H, q.h); cut(mem.T, q.t); cut(mem.H, 0); cut(mem.T, 0)
  local lg = leader:GetGUID()
  for i, n in ipairs(victims) do
    CreateLuaEvent(function() local L = GetPlayerByGUID(lg); if L then L:RunCommand("playerbots bot remove " .. n) end end, 300 * i, 1)
  end
  if #victims > 0 then say(leader, ("Trimming to %d: removed %s"):format(size, table.concat(victims, ", "))) end
  return #victims
end
-- tanks: tank 1 = Star always; in raids also Main Tank flag (tank 1-2), Circle on tank 2, others Main Assist.
-- 5-man parties: flags are raid-only, so only the Star icon is set.
local MT_FLAG, MA_FLAG = 2, 4
local tankModeSent = {}
local function applyTanks(leader, quiet)
  local g, mem = groupInfo(leader)
  if not g then if not quiet then say(leader, "Not in a group.") end return end
  local raid = g:IsRaidGroup()
  local icons = raid and {0, 1} or {0} -- Star, Circle (Skull/Cross left free for kill targets)
  for i, t in ipairs(mem.T) do
    local guid = t.p:GetGUID()
    if raid then
      local ok, err = pcall(function() g:SetMemberFlag(guid, i <= 2, MT_FLAG); g:SetMemberFlag(guid, i > 2, MA_FLAG) end)
      if not ok then print("[RaidFill] flag err " .. tostring(err)) end
    end
    if icons[i] then
      local ok, err = pcall(function() g:SetTargetIcon(icons[i], guid, leader:GetGUID()) end)
      if not ok then print("[RaidFill] icon err " .. tostring(err)) end
    end    -- tankmode 20261013: make playerbots treat roster tanks as tanks (MultiBot "@tank" Tank Attack)
    if not tankModeSent[t.b.n] or os.time() - tankModeSent[t.b.n] > 60 then
      tankModeSent[t.b.n] = os.time()
      pcall(function() leader:Whisper("co +tank", 0, t.p) end)
      pcall(function() leader:Whisper("nc +tank", 0, t.p) end)
    end
  end
  if not quiet then local t = {} for i, x in ipairs(mem.T) do
      t[#t+1] = x.b.n .. (i == 1 and (raid and " (MT, Star)" or " (Star)") or (raid and i == 2) and " (MT2, Circle)" or raid and " (MA)" or "") end
    say(leader, #t > 0 and ("Tanks: " .. table.concat(t, ", ")) or "No roster tanks in group.") end
end
reTanks = function(lg, delays)
  for _, d in ipairs(delays) do
    CreateLuaEvent(function() local L = GetPlayerByGUID(lg); if L then pcall(applyTanks, L, true) end end, d, 1)
  end
end

local function tryFill(p, manual, want)
  if isBot(p) then return end
  if not manual and (not AUTO_ON_ENTRY or optOut[p:GetGUIDLow()]) then return end
  local g = p:GetGroup()
  if g and not g:IsLeader(p:GetGUID()) then if manual then say(p, "Only the group leader can fill the group.") end return end
  local map = p:GetMap(); if not map then return end
  if map:IsBattleground() or map:IsArena() then if manual then say(p, "Not in battlegrounds or arenas.") end return end
  local size = sizeFor(map)
  if want then
    if size and want > size then say(p, ("This instance holds %d; filling to %d."):format(size, size)); want = size end
    size = want
  end
  if not size then if manual then say(p, "Not in a dungeon or raid. Use .fill 5, .fill 10, .fill 25 or .fill 40.") end return end
  local key = p:GetGUIDLow() .. ":" .. map:GetInstanceId()
  if not manual and lastFill[key] and os.time() - lastFill[key] < COOLDOWN then return end
  if busy[p:GetGUID()] then return end
  lastFill[key] = os.time()
  local lgT = p:GetGUID()
  if trimGroup(p, size) > 0 then CreateLuaEvent(function() local L = GetPlayerByGUID(lgT); if L then applyTanks(L, true) end end, 8000, 1); return end
  local fixed = prepGroup(p)
  if fixed > 0 then say(p, fixed .. " roster bot(s) below 80 or outside: leveling/gearing and summoning.") end
  local picks, members = plan(p, size)
  local _, label = rosterFor(p)
  if #picks == 0 then
    applyTanks(p, true)
    if manual then say(p, ("Group %d/%d - nothing to add (or %s roster not ready yet)."):format(members, size, label)) end
    return
  end
  if size > 5 and g and not g:IsRaidGroup() then g:ConvertToRaid() end
  addBots(p, picks, label, size)
  local lastAdd = ADD_GAP * (#picks - 1) + 100
  reTanks(lgT, {lastAdd + 15000, lastAdd + 25000, lastAdd + 40000})
  -- top-up: if still under target 30 s after the last add, add the missing bots
  CreateLuaEvent(function()
    local L = GetPlayerByGUID(lgT); if not L then return end
    local m = L:GetMap(); if not m then return end; local ms = sizeFor(m); if want then if ms and ms < size then return end elseif ms ~= size then return end
    local more = plan(L, size)
    if #more > 0 and not busy[lgT] then
      say(L, "Top-up: group still under " .. size .. ".")
      addBots(L, more, label, size)
      reTanks(lgT, {ADD_GAP * #more + 15000, ADD_GAP * #more + 40000})
    end
  end, lastAdd + 30000, 1)
end

-- entry tip: once per instance entry (key map:instance per player; cleared only when the player is outside any
-- dungeon/raid, so zoning or reconnecting inside the same instance doesn't repeat it). Not in BGs/arenas.
local tipShown = {}
local TIP = {
  "|cffffcc00[Party bots]|r |cff00ccff.fill|r fills your group for this dungeon/raid (group leader only).",
  "|cff00ccff.fill 5/10/20/25/40|r picks a size  |cff00ccff.raidfill gear|r re-gears bots  |cff00ccff.raidfill clear|r removes them",
  "|cff00ccff.botraid assemble 5/10/25/40|r brings bots near your level  |cff00ccff.botraid dismiss|r sends them away",
}
local function entryTip(p)
  if not SHOW_ENTRY_TIP or isBot(p) then return end
  local map = p:GetMap(); if not map then return end
  local gl = p:GetGUIDLow()
  if not sizeFor(map) then tipShown[gl] = nil; return end
  local key = map:GetMapId() .. ":" .. map:GetInstanceId()
  if tipShown[gl] == key then return end
  tipShown[gl] = key
  for _, line in ipairs(TIP) do p:SendBroadcastMessage(line) end
end

RegisterPlayerEvent(28, function(e, p)  -- ON_MAP_CHANGE (auto-fill does nothing while AUTO_ON_ENTRY=false)
  if type(p) ~= "userdata" or isBot(p) then return end  -- crash hardening 2026-11-12: no per-bot one-shot timers
  local guid = p:GetGUID()
  if SHOW_ENTRY_TIP then
    CreateLuaEvent(function() local pl = GetPlayerByGUID(guid); if pl then pcall(entryTip, pl) end end, 2000, 1)
  end
  if not AUTO_ON_ENTRY then return end
  CreateLuaEvent(function() local pl = GetPlayerByGUID(guid); if pl then tryFill(pl, false) end end, 3000, 1)
end)

local function setup(gm, which)
  local roster = (which == "alliance") and ALLIANCE or HORDE
  local gl = gm:GetGUID()
  say(gm, "Setup " .. which .. ": adding " .. #roster .. " bots, then init=epic, talents spec, autogear bis. Takes ~2 min.")
  for i, b in ipairs(roster) do
    local t0 = 2000 * (i - 1) + 100
    CreateLuaEvent(function() local G = GetPlayerByGUID(gl); if G then
      local g = G:GetGroup(); if g and not g:IsRaidGroup() and g:GetMembersCount() >= 4 then g:ConvertToRaid() end
      G:RunCommand("playerbots bot add " .. b.n) end end, t0, 1)
    CreateLuaEvent(function() local G = GetPlayerByGUID(gl); if G and GetPlayerByName(b.n) then
      local bb = GetPlayerByName(b.n); if bb and bb:GetLevel() < 80 then bb:SetLevel(80) end; G:Whisper("maintenance", 0, bb) end end, t0 + 8000, 1)
    CreateLuaEvent(function() local G, bot = GetPlayerByGUID(gl), GetPlayerByName(b.n); if G and bot then
      G:Whisper("talents spec " .. b.s, 0, bot) end end, t0 + 12000, 1)
    CreateLuaEvent(function() local G, bot = GetPlayerByGUID(gl), GetPlayerByName(b.n); if G and bot then
      G:Whisper("autogear bis", 0, bot) end end, t0 + 16000, 1)
  end
end

local function gearGroup(p)
  local _, mem = groupInfo(p); local n, lg = 0, p:GetGUID()
  for _, role in ipairs({"T","H","D"}) do for _, x in ipairs(mem[role]) do
    local name, spec, d = x.b.n, x.b.s, 1500 * n; n = n + 1
    local function w(ms, text) CreateLuaEvent(function() local L, b = GetPlayerByGUID(lg), GetPlayerByName(name); if L and b then L:Whisper(text, 0, b) end end, d + ms, 1) end
    CreateLuaEvent(function() local b = GetPlayerByName(name); if b and b:GetLevel() < 80 then b:SetLevel(80) end end, d + 100, 1)
    w(1000, "talents spec " .. spec); w(3500, "maintenance"); w(7000, "autogear bis")
  end end
  return n
end
local function clearGroup(p)
  local _, mem = groupInfo(p); local n, lg = 0, p:GetGUID()
  for _, role in ipairs({"D","H","T"}) do for _, x in ipairs(mem[role]) do
    n = n + 1; local name = x.b.n
    CreateLuaEvent(function() local L = GetPlayerByGUID(lg); if L then L:RunCommand("playerbots bot remove " .. name) end end, 400 * n, 1)
  end end
  return n
end
local SIZES = { ["5"]=5, ["10"]=10, ["20"]=20, ["25"]=25, ["40"]=40 }

RegisterPlayerEvent(42, function(e, p, command)
  local c = (command or ""):lower()
  local cmd, arg, arg2 = c:match("^%s*%.?(%S+)%s*(%S*)%s*(%S*)")
  if cmd == "fill" then arg2 = ""; if arg == "" then arg = "now" end
  elseif cmd ~= "raidfill" then return end
  if not p then if cmd == "fill" then return end refreshReady(); local n = 0; for _ in pairs(ready) do n = n + 1 end; print(('[RaidFill] status: %d/78 roster bots on RAIDBOT accounts'):format(n)); return false end
  if isBot(p) then return false end
  if arg == "off" or arg == "on" then
    if arg == "off" then optOut[p:GetGUIDLow()] = true else optOut[p:GetGUIDLow()] = nil end
    say(p, AUTO_ON_ENTRY and ("Auto-fill " .. arg:upper() .. " for you.") or "Auto-fill on entry is turned off for everyone. Use .fill (or .fill 5/10/25/40) when you want bots.")
  elseif arg == "now" then tryFill(p, true)
  elseif SIZES[arg] then tryFill(p, true, SIZES[arg])
  elseif arg == "gear" then local n = gearGroup(p); say(p, n > 0 and (n .. " roster bot(s): re-speccing, repairing/restocking and gearing (autogear bis).") or "No roster bots in your group.")
  elseif arg == "clear" or arg == "dismiss" then local n = clearGroup(p); say(p, n > 0 and ("Removing " .. n .. " roster bot(s) from your group.") or "No roster bots in your group.")
  elseif arg == "tanks" then applyTanks(p, false)
  elseif arg == "size" then local m = p:GetMap(); local s = m and sizeFor(m); local _, _, cnt = groupInfo(p); say(p, s and ("Target size %d, group has %d."):format(s, cnt) or ("Not in a dungeon/raid; group has %d."):format(cnt))
  elseif arg == "prep" then say(p, prepGroup(p) .. " roster bot(s) queued for level/gear/summon.")
  elseif arg == "setup" and p:GetGMRank() >= 2 then refreshReady(); setup(p, arg2 == "alliance" and "alliance" or "horde")
  else
    refreshReady(); local n = 0; for _ in pairs(ready) do n = n + 1 end
    say(p, ("Auto-fill on entry: %s. Roster bots: %d/78. Usage: .fill (fill for this dungeon/raid) | .fill 5|10|20|25|40 (anywhere) | .raidfill gear|clear|prep|tanks|size%s")
      :format(AUTO_ON_ENTRY and (optOut[p:GetGUIDLow()] and "OFF for you" or "ON") or "OFF", n, p:GetGMRank() >= 2 and "|setup horde|setup alliance" or ""))
  end
  return false
end)
local _n=0; for _ in pairs(ready) do _n=_n+1 end
print(('[RaidFill] loaded: Horde %d / Alliance %d roster, %d on RAIDBOT accounts, auto-on-entry=%s'):format(#HORDE, #ALLIANCE, _n, tostring(AUTO_ON_ENTRY)))
